;;; nst-bl-custwallets.lisp
;;;
;;; Copyright (c) 2027 Nine Stores. All rights reserved.
;;;
;;; Distributed under the MIT License. See LICENSE file in the project root.

;;;; ============================================================================
;;;; B2B Vendor Wallet Management System - Common Lisp Implementation
;;;; ============================================================================
;; -*- mode: common-lisp; coding: utf-8 -*-
(in-package :nstores)

;;;; ----------------------------------------------------------------------------
;;;; 1. WALLET CREATION & INITIALIZATION
;;;; ----------------------------------------------------------------------------

(defun create-vendor-wallet (cust-id vendor-id &key 
                                      (created-by nil)
                                      (initial-balance 0)
                                      (auto-reload-enabled nil)
                                      (low-balance-threshold 5000)
                                      (tenant-id *current-tenant-id*))
  "Create a new vendor wallet for a customer. Returns wallet instance."
  (let ((existing-wallet (find-wallet cust-id vendor-id tenant-id)))
    (when existing-wallet
      (error "Wallet already exists for customer ~A and vendor ~A" 
             cust-id vendor-id))
    
    (clsql:with-transaction ()
      (let ((wallet (make-instance 'dod-cust-wallet
                      :cust-id cust-id
                      :vendor-id vendor-id
                      :balance initial-balance
                      :wallet-status "ACTIVE"
                      :auto-reload-enabled auto-reload-enabled
                      :low-balance-threshold low-balance-threshold
                      :transaction-count 0
                      :created-by created-by
                      :tenant-id tenant-id)))
        (clsql:update-records-from-instance wallet)
        
        ;; If initial balance > 0, create load transaction
        (when (> initial-balance 0)
          (create-wallet-transaction wallet "LOAD" initial-balance
                                   :description "Initial wallet balance"
                                   :created-by created-by))
        wallet))))

(defun find-wallet (cust-id vendor-id tenant-id)
  "Find wallet by customer, vendor, and tenant."
  (car (clsql:select 'dod-cust-wallet
         :where [and [= [cust-id] cust-id]
                     [= [vendor-id] vendor-id]
                     [= [tenant-id] tenant-id]
                     [= [deleted-state] "N"]]
         :flatp t)))

(defun get-or-create-wallet (cust-id vendor-id tenant-id &key created-by)
  "Get existing wallet or create new one if doesn't exist."
  (or (find-wallet cust-id vendor-id tenant-id)
      (create-vendor-wallet cust-id vendor-id 
                           :created-by created-by 
                           :tenant-id tenant-id)))

;;;; ----------------------------------------------------------------------------
;;;; 2. BALANCE OPERATIONS
;;;; ----------------------------------------------------------------------------

(defun get-wallet-balance (wallet-id)
  "Get current balance of a wallet."
  (let ((wallet (clsql:select 'dod-cust-wallet
                  :where [and [= [row-id] wallet-id]
                              [= [deleted-state] "N"]]
                  :flatp t)))
    (if wallet
        (slot-value (car wallet) 'balance)
        (error "Wallet ~A not found" wallet-id))))

(defun check-sufficient-balance (wallet amount)
  "Check if wallet has sufficient balance for transaction."
  (>= (slot-value wallet 'balance) amount))

(defun load-wallet (wallet amount payment-id &key 
                           (description "Wallet reload")
                           (created-by nil))
  "Load money into wallet. Returns transaction record."
  (unless (> amount 0)
    (error "Load amount must be positive"))
  
  (when (not (member (slot-value wallet 'wallet-status) 
                     '("ACTIVE" "INACTIVE") :test #'string=))
    (error "Cannot load wallet with status: ~A" 
           (slot-value wallet 'wallet-status)))
  
  (clsql:with-transaction ()
    (let* ((balance-before (slot-value wallet 'balance))
           (balance-after (+ balance-before amount))
           (txn (create-wallet-transaction 
                 wallet "LOAD" amount
                 :balance-before balance-before
                 :balance-after balance-after
                 :payment-id payment-id
                 :description description
                 :created-by created-by)))
      
      ;; Update wallet
      (setf (slot-value wallet 'balance) balance-after)
      (incf (slot-value wallet 'lifetime-loaded) amount)
      (setf (slot-value wallet 'last-loaded-at) (get-universal-time))
      (setf (slot-value wallet 'last-loaded-amount) amount)
      (incf (slot-value wallet 'transaction-count))
      
      ;; Set first transaction time if not set
      (unless (slot-value wallet 'first-transaction-at)
        (setf (slot-value wallet 'first-transaction-at) (get-universal-time)))
      
      (clsql:update-records-from-instance wallet)
      
      txn)))

(defun deduct-from-wallet (wallet amount order-id &key 
                                   (description "Purchase")
                                   (created-by nil))
  "Deduct amount from wallet for a purchase. Returns transaction record."
  (unless (> amount 0)
    (error "Deduction amount must be positive"))
  
  (unless (string= (slot-value wallet 'wallet-status) "ACTIVE")
    (error "Wallet is not active. Status: ~A" 
           (slot-value wallet 'wallet-status)))
  
  (unless (check-sufficient-balance wallet amount)
    (error "Insufficient balance. Available: ~A, Required: ~A"
           (slot-value wallet 'balance) amount))
  
  ;; Check daily limit
  (when (slot-value wallet 'daily-spend-limit)
    (check-daily-limit wallet amount))
  
  ;; Check single transaction limit
  (when (slot-value wallet 'single-txn-limit)
    (when (> amount (slot-value wallet 'single-txn-limit))
      (error "Amount exceeds single transaction limit: ~A"
             (slot-value wallet 'single-txn-limit))))
  
  (clsql:with-transaction ()
    (let* ((balance-before (slot-value wallet 'balance))
           (balance-after (- balance-before amount))
           (txn (create-wallet-transaction 
                 wallet "PURCHASE" amount
                 :balance-before balance-before
                 :balance-after balance-after
                 :order-id order-id
                 :description description
                 :created-by created-by)))
      
      ;; Update wallet
      (setf (slot-value wallet 'balance) balance-after)
      (incf (slot-value wallet 'lifetime-spent) amount)
      (setf (slot-value wallet 'last-transaction-at) (get-universal-time))
      (setf (slot-value wallet 'last-transaction-amount) amount)
      (incf (slot-value wallet 'transaction-count))
      
      ;; Update monthly and daily spend
      (update-spending-tracking wallet amount)
      
      (clsql:update-records-from-instance wallet)
      
      ;; Check if auto-reload needed
      (when (and (slot-value wallet 'auto-reload-enabled)
                 (< balance-after (slot-value wallet 'auto-reload-threshold)))
        (trigger-auto-reload wallet))
      
      ;; Check alerts
      (check-and-send-alerts wallet)
      
      txn)))

(defun refund-to-wallet (wallet amount order-id &key 
                                 (description "Refund")
                                 (created-by nil))
  "Refund amount back to wallet. Returns transaction record."
  (unless (> amount 0)
    (error "Refund amount must be positive"))
  
  (clsql:with-transaction ()
    (let* ((balance-before (slot-value wallet 'balance))
           (balance-after (+ balance-before amount))
           (txn (create-wallet-transaction 
                 wallet "REFUND" amount
                 :balance-before balance-before
                 :balance-after balance-after
                 :order-id order-id
                 :description description
                 :created-by created-by)))
      
      ;; Update wallet
      (setf (slot-value wallet 'balance) balance-after)
      (incf (slot-value wallet 'lifetime-refunded) amount)
      (incf (slot-value wallet 'transaction-count))
      
      ;; Adjust monthly spend
      (when (> (slot-value wallet 'current-month-spent) 0)
        (decf (slot-value wallet 'current-month-spent) 
              (min amount (slot-value wallet 'current-month-spent))))
      
      (clsql:update-records-from-instance wallet)
      
      txn)))

(defun add-cashback (wallet amount &key 
                            (description "Cashback")
                            (reference-number nil)
                            (created-by nil))
  "Add cashback to wallet. Returns transaction record."
  (unless (> amount 0)
    (error "Cashback amount must be positive"))
  
  (clsql:with-transaction ()
    (let* ((balance-before (slot-value wallet 'balance))
           (balance-after (+ balance-before amount))
           (txn (create-wallet-transaction 
                 wallet "CASHBACK" amount
                 :balance-before balance-before
                 :balance-after balance-after
                 :description description
                 :reference-number reference-number
                 :created-by created-by)))
      
      ;; Update wallet
      (setf (slot-value wallet 'balance) balance-after)
      (incf (slot-value wallet 'lifetime-cashback) amount)
      (incf (slot-value wallet 'transaction-count))
      
      (clsql:update-records-from-instance wallet)
      
      txn)))

(defun adjust-wallet-balance (wallet amount reason &key 
                                      (created-by nil)
                                      (requires-approval nil))
  "Manual adjustment to wallet balance (can be positive or negative)."
  (when (zerop amount)
    (error "Adjustment amount cannot be zero"))
  
  (clsql:with-transaction ()
    (let* ((balance-before (slot-value wallet 'balance))
           (balance-after (+ balance-before amount))
           (txn (create-wallet-transaction 
                 wallet "ADJUSTMENT" amount
                 :balance-before balance-before
                 :balance-after balance-after
                 :description reason
                 :created-by created-by
                 :requires-approval requires-approval)))
      
      ;; Only update if approved or no approval required
      (unless requires-approval
        (setf (slot-value wallet 'balance) balance-after)
        (clsql:update-records-from-instance wallet))
      
      txn)))

;;;; ----------------------------------------------------------------------------
;;;; 3. AUTO-RELOAD FUNCTIONALITY
;;;; ----------------------------------------------------------------------------

(defun enable-auto-reload (wallet threshold amount &key 
                                  (payment-method nil)
                                  (updated-by nil))
  "Enable auto-reload for a wallet."
  (unless (and (> threshold 0) (> amount 0))
    (error "Threshold and amount must be positive"))
  
  (setf (slot-value wallet 'auto-reload-enabled) t)
  (setf (slot-value wallet 'auto-reload-threshold) threshold)
  (setf (slot-value wallet 'auto-reload-amount) amount)
  (when payment-method
    (setf (slot-value wallet 'preferred-payment-method) payment-method))
  (setf (slot-value wallet 'updated-by) updated-by)
  
  (clsql:update-records-from-instance wallet)
  wallet)

(defun disable-auto-reload (wallet &key (updated-by nil))
  "Disable auto-reload for a wallet."
  (setf (slot-value wallet 'auto-reload-enabled) nil)
  (setf (slot-value wallet 'updated-by) updated-by)
  
  (clsql:update-records-from-instance wallet)
  wallet)

(defun trigger-auto-reload (wallet)
  "Trigger auto-reload for a wallet. Returns payment initiation request."
  (unless (slot-value wallet 'auto-reload-enabled)
    (error "Auto-reload not enabled for wallet ~A" 
           (slot-value wallet 'row-id)))
  
  (let* ((reload-amount (slot-value wallet 'auto-reload-amount))
         (payment-request (initiate-payment-for-reload 
                          wallet reload-amount
                          :is-auto-reload t)))
    
    ;; Update auto-reload tracking
    (setf (slot-value wallet 'last-auto-reload-at) (get-universal-time))
    (incf (slot-value wallet 'auto-reload-count))
    (clsql:update-records-from-instance wallet)
    
    payment-request))

(defun get-auto-reload-history (wallet &key (limit 10))
  "Get auto-reload transaction history."
  (clsql:select 'dod-cust-wallet-transactions
    :where [and [= [wallet-id] (slot-value wallet 'row-id)]
                [= [txn-type] "AUTO_RELOAD"]
                [= [deleted-state] "N"]]
    :order-by '(([created] :desc))
    :limit limit
    :flatp t))

;;;; ----------------------------------------------------------------------------
;;;; 4. BUDGET MANAGEMENT
;;;; ----------------------------------------------------------------------------

(defun set-monthly-budget (wallet limit &key 
                                  (alert-threshold 80.0)
                                  (updated-by nil))
  "Set monthly spending limit for a wallet."
  (unless (> limit 0)
    (error "Budget limit must be positive"))
  
  (setf (slot-value wallet 'monthly-budget-limit) limit)
  (setf (slot-value wallet 'budget-alert-threshold) alert-threshold)
  (setf (slot-value wallet 'budget-alert-enabled) t)
  (setf (slot-value wallet 'updated-by) updated-by)
  
  ;; Initialize budget period if not set
  (unless (slot-value wallet 'budget-period-start)
    (setf (slot-value wallet 'budget-period-start) 
          (get-current-month-start)))
  
  (clsql:update-records-from-instance wallet)
  wallet)

(defun get-budget-utilization (wallet)
  "Get current budget utilization percentage."
  (let ((limit (slot-value wallet 'monthly-budget-limit))
        (spent (slot-value wallet 'current-month-spent)))
    (if (and limit (> limit 0))
        (* 100 (/ spent limit))
        0)))

(defun check-budget-available (wallet amount)
  "Check if amount is within monthly budget."
  (let ((limit (slot-value wallet 'monthly-budget-limit)))
    (if limit
        (let ((available (- limit (slot-value wallet 'current-month-spent))))
          (<= amount available))
        t))) ;; No limit set

(defun reset-monthly-budget-tracking (wallet)
  "Reset monthly spending counter (called at month start)."
  (setf (slot-value wallet 'current-month-spent) 0)
  (setf (slot-value wallet 'current-month-txn-count) 0)
  (setf (slot-value wallet 'budget-period-start) (get-current-month-start))
  (clsql:update-records-from-instance wallet)
  wallet)

(defun update-spending-tracking (wallet amount)
  "Update monthly and daily spending tracking."
  ;; Check if we need to reset monthly counter
  (when (month-changed-p (slot-value wallet 'budget-period-start))
    (reset-monthly-budget-tracking wallet))
  
  ;; Check if we need to reset daily counter
  (when (day-changed-p (slot-value wallet 'last-limit-reset-date))
    (setf (slot-value wallet 'current-day-spent) 0)
    (setf (slot-value wallet 'last-limit-reset-date) (get-current-date)))
  
  ;; Update counters
  (incf (slot-value wallet 'current-month-spent) amount)
  (incf (slot-value wallet 'current-month-txn-count))
  (incf (slot-value wallet 'current-day-spent) amount))

(defun check-daily-limit (wallet amount)
  "Check if transaction exceeds daily limit."
  (let ((limit (slot-value wallet 'daily-spend-limit)))
    (when limit
      (let ((available (- limit (slot-value wallet 'current-day-spent))))
        (unless (<= amount available)
          (error "Amount exceeds daily limit. Available today: ~A" 
                 available))))))

;;;; ----------------------------------------------------------------------------
;;;; 5. WALLET STATUS MANAGEMENT
;;;; ----------------------------------------------------------------------------

(defun suspend-wallet (wallet reason &key 
                              (suspended-by nil)
                              (expires-at nil))
  "Suspend a wallet temporarily."
  (when (string= (slot-value wallet 'wallet-status) "CLOSED")
    (error "Cannot suspend a closed wallet"))
  
  (setf (slot-value wallet 'wallet-status) "SUSPENDED")
  (setf (slot-value wallet 'suspended-at) (get-universal-time))
  (setf (slot-value wallet 'suspended-by) suspended-by)
  (setf (slot-value wallet 'suspension-reason) reason)
  (setf (slot-value wallet 'suspension-expires-at) expires-at)
  (setf (slot-value wallet 'status-reason) reason)
  
  (clsql:update-records-from-instance wallet)
  
  ;; Send notification
  (send-wallet-notification wallet "SUSPENDED" reason)
  
  wallet)

(defun reactivate-wallet (wallet &key (updated-by nil))
  "Reactivate a suspended wallet."
  (unless (string= (slot-value wallet 'wallet-status) "SUSPENDED")
    (error "Wallet is not suspended. Current status: ~A"
           (slot-value wallet 'wallet-status)))
  
  (setf (slot-value wallet 'wallet-status) "ACTIVE")
  (setf (slot-value wallet 'suspended-at) nil)
  (setf (slot-value wallet 'suspended-by) nil)
  (setf (slot-value wallet 'suspension-reason) nil)
  (setf (slot-value wallet 'suspension-expires-at) nil)
  (setf (slot-value wallet 'status-reason) nil)
  (setf (slot-value wallet 'updated-by) updated-by)
  
  (clsql:update-records-from-instance wallet)
  
  ;; Send notification
  (send-wallet-notification wallet "REACTIVATED" "Wallet has been reactivated")
  
  wallet)

(defun freeze-wallet (wallet reason &key (frozen-by nil))
  "Freeze wallet (like suspend but preserves balance snapshot)."
  (when (string= (slot-value wallet 'wallet-status) "CLOSED")
    (error "Cannot freeze a closed wallet"))
  
  (setf (slot-value wallet 'wallet-status) "FROZEN")
  (setf (slot-value wallet 'frozen-at) (get-universal-time))
  (setf (slot-value wallet 'frozen-by) frozen-by)
  (setf (slot-value wallet 'freeze-reason) reason)
  (setf (slot-value wallet 'frozen-balance) (slot-value wallet 'balance))
  (setf (slot-value wallet 'status-reason) reason)
  
  (clsql:update-records-from-instance wallet)
  wallet)

(defun unfreeze-wallet (wallet &key (updated-by nil))
  "Unfreeze a frozen wallet."
  (unless (string= (slot-value wallet 'wallet-status) "FROZEN")
    (error "Wallet is not frozen"))
  
  (setf (slot-value wallet 'wallet-status) "ACTIVE")
  (setf (slot-value wallet 'frozen-at) nil)
  (setf (slot-value wallet 'frozen-by) nil)
  (setf (slot-value wallet 'freeze-reason) nil)
  (setf (slot-value wallet 'status-reason) nil)
  (setf (slot-value wallet 'updated-by) updated-by)
  
  (clsql:update-records-from-instance wallet)
  wallet)

(defun close-wallet (wallet reason &key 
                            (closed-by nil)
                            (refund-balance t))
  "Permanently close a wallet."
  (when (string= (slot-value wallet 'wallet-status) "CLOSED")
    (error "Wallet is already closed"))
  
  (clsql:with-transaction ()
    (let ((final-balance (slot-value wallet 'balance)))
      
      ;; Handle remaining balance
      (when (and refund-balance (> final-balance 0))
        (initiate-balance-refund wallet final-balance))
      
      ;; Close wallet
      (setf (slot-value wallet 'wallet-status) "CLOSED")
      (setf (slot-value wallet 'closed-at) (get-universal-time))
      (setf (slot-value wallet 'closed-by) closed-by)
      (setf (slot-value wallet 'closure-reason) reason)
      (setf (slot-value wallet 'final-balance) final-balance)
      (setf (slot-value wallet 'status-reason) reason)
      
      (clsql:update-records-from-instance wallet)
      
      ;; Send notification
      (send-wallet-notification wallet "CLOSED" reason)
      
      wallet)))

;;;; ----------------------------------------------------------------------------
;;;; 6. TRANSACTION HISTORY & QUERIES
;;;; ----------------------------------------------------------------------------

(defun get-wallet-transactions (wallet &key 
                                       (txn-type nil)
                                       (from-date nil)
                                       (to-date nil)
                                       (limit 50)
                                       (offset 0))
  "Get transaction history for a wallet with filters."
  (let ((conditions [and [= [wallet-id] (slot-value wallet 'row-id)]
                         [= [deleted-state] "N"]]))
    
    (when txn-type
      (setf conditions [and conditions [= [txn-type] txn-type]]))
    
    (when from-date
      (setf conditions [and conditions [>= [created] from-date]]))
    
    (when to-date
      (setf conditions [and conditions [<= [created] to-date]]))
    
    (clsql:select 'dod-cust-wallet-transactions
      :where conditions
      :order-by '(([created] :desc))
      :limit limit
      :offset offset
      :flatp t)))

(defun get-transaction-summary (wallet &key 
                                       (from-date nil)
                                       (to-date nil))
  "Get summary of transactions by type."
  (let ((conditions [and [= [wallet-id] (slot-value wallet 'row-id)]
                         [= [deleted-state] "N"]]))
    
    (when from-date
      (setf conditions [and conditions [>= [created] from-date]]))
    
    (when to-date
      (setf conditions [and conditions [<= [created] to-date]]))
    
    (clsql:query 
     (format nil "SELECT txn_type, 
                         COUNT(*) as txn_count,
                         SUM(txn_amount) as total_amount,
                         AVG(txn_amount) as avg_amount,
                         MIN(txn_amount) as min_amount,
                         MAX(txn_amount) as max_amount
                  FROM dod_cust_wallet_transactions
                  WHERE ~A
                  GROUP BY txn_type"
             (clsql:sql-expression :string conditions)))))

(defun export-wallet-statement (wallet from-date to-date &key 
                                       (format :csv)
                                       (email-to nil))
  "Export wallet statement for a period."
  (let ((transactions (get-wallet-transactions wallet
                                              :from-date from-date
                                              :to-date to-date
                                              :limit nil)))
    
    (case format
      (:csv (generate-csv-statement wallet transactions from-date to-date))
      (:pdf (generate-pdf-statement wallet transactions from-date to-date))
      (:excel (generate-excel-statement wallet transactions from-date to-date))
      (t (error "Unsupported format: ~A" format)))
    
    ;; Send email if requested
    (when email-to
      (send-statement-email wallet email-to from-date to-date format))))

;;;; ----------------------------------------------------------------------------
;;;; 7. ALERT & NOTIFICATION MANAGEMENT
;;;; ----------------------------------------------------------------------------

(defun configure-alerts (wallet &key
                                (low-balance-enabled nil)
                                (low-balance-threshold nil)
                                (budget-alert-enabled nil)
                                (budget-alert-threshold nil)
                                (large-txn-enabled nil)
                                (large-txn-threshold nil)
                                (alert-email nil)
                                (alert-mobile nil)
                                (updated-by nil))
  "Configure alert preferences for a wallet."
  (when low-balance-enabled
    (setf (slot-value wallet 'low-balance-alert-enabled) 
          low-balance-enabled))
  
  (when low-balance-threshold
    (setf (slot-value wallet 'low-balance-threshold) 
          low-balance-threshold))
  
  (when budget-alert-enabled
    (setf (slot-value wallet 'budget-alert-enabled) 
          budget-alert-enabled))
  
  (when budget-alert-threshold
    (setf (slot-value wallet 'budget-alert-threshold) 
          budget-alert-threshold))
  
  (when large-txn-enabled
    (setf (slot-value wallet 'large-txn-alert-enabled) 
          large-txn-enabled))
  
  (when large-txn-threshold
    (setf (slot-value wallet 'large-txn-threshold) 
          large-txn-threshold))
  
  (when alert-email
    (setf (slot-value wallet 'alert-email) alert-email))
  
  (when alert-mobile
    (setf (slot-value wallet 'alert-mobile) alert-mobile))
  
  (setf (slot-value wallet 'updated-by) updated-by)
  
  (clsql:update-records-from-instance wallet)
  wallet)

(defun check-and-send-alerts (wallet)
  "Check all alert conditions and send notifications."
  (let ((alerts-to-send '()))
    
    ;; Low balance alert
    (when (and (slot-value wallet 'low-balance-alert-enabled)
               (< (slot-value wallet 'balance)
                  (slot-value wallet 'low-balance-threshold)))
      (push (list :type "LOW_BALANCE"
                  :message (format nil "Wallet balance low: ~A"
                                 (slot-value wallet 'balance)))
            alerts-to-send))
    
    ;; Budget alert
    (when (and (slot-value wallet 'budget-alert-enabled)
               (slot-value wallet 'monthly-budget-limit))
      (let ((utilization (get-budget-utilization wallet)))
        (when (>= utilization (slot-value wallet 'budget-alert-threshold))
          (push (list :type "BUDGET_ALERT"
                      :message (format nil "Budget ~A% utilized"
                                     utilization))
                alerts-to-send))))
    
    ;; Send all alerts
    (dolist (alert alerts-to-send)
      (send-wallet-alert wallet alert))))

(defun send-wallet-alert (wallet alert)
  "Send an alert notification."
  ;; Implementation depends on notification system
  ;; Could be email, SMS, push notification, etc.
  (format t "ALERT for wallet ~A: ~A~%" 
          (slot-value wallet 'row-id)
          (getf alert :message)))

;;;; ----------------------------------------------------------------------------
;;;; 8. REPORTING & ANALYTICS
;;;; ----------------------------------------------------------------------------

(defun get-wallet-analytics (wallet &key (period :month))
  "Get analytics for a wallet over a period."
  (let* ((start-date (get-period-start period))
         (transactions (get-wallet-transactions wallet
                                               :from-date start-date))
         (summary (get-transaction-summary wallet
                                          :from-date start-date)))
    
    (list :period period
          :start-date start-date
          :current-balance (slot-value wallet 'balance)
          :transaction-count (length transactions)
          :total-loaded (calculate-total transactions "LOAD")
          :total-spent (calculate-total transactions "PURCHASE")
          :total-refunded (calculate-total transactions "REFUND")
          :average-transaction (calculate-average transactions)
          :largest-transaction (find-largest-transaction transactions)
          :summary-by-type summary)))

(defun get-spending-trends (wallet months)
  "Get month-over-month spending trends."
  (let ((trends '()))
    (dotimes (i months)
      (let* ((month-start (get-month-start i))
             (month-end (get-month-end i))
             (month-txns (get-wallet-transactions wallet
                                                 :txn-type "PURCHASE"
                                                 :from-date month-start
                                                 :to-date month-end)))
        (push (list :month (format-month month-start)
                    :count (length month-txns)
                    :total (reduce #'+ month-txns 
                                  :key (lambda (t) 
                                        (slot-value t 'txn-amount))
                                  :initial-value 0))
              trends)))
    (nreverse trends)))

(defun compare-vendor-spending (cust-id tenant-id &key (period :month))
  "Compare spending across all vendor wallets for a customer."
  (let* ((wallets (clsql:select 'dod-cust-wallet
                    :where [and [= [cust-id] cust-id]
                                [= [tenant-id] tenant-id]
                                [= [deleted-state] "N"]]
                    :flatp t))
         (start-date (get-period-start period))
         (comparison '()))
    
    (dolist (wallet wallets)
      (let ((vendor-name (get-vendor-name 
                         (slot-value wallet 'vendor-id)))
            (spent (slot-value wallet 'current-month-spent)))
        (push (list :vendor-id (slot-value wallet 'vendor-id)
                    :vendor-name vendor-name
                    :balance (slot-value wallet 'balance)
                    :spent-this-period spent
                    :transaction-count (slot-value wallet 
                                                   'current-month-txn-count))
              comparison)))
    
    (sort comparison #'> :key (lambda (x) (getf x :spent-this-period)))))

(defun get-consolidated-balance (cust-id tenant-id)
  "Get total balance across all vendor wallets."
  (let ((result (clsql:query 
                 (format nil "SELECT COUNT(*) as wallet_count,
                                    SUM(balance) as total_balance,
                                    SUM(lifetime_loaded) as total_loaded,
                                    SUM(lifetime_spent) as total_spent
                             FROM dod_cust_wallet
                             WHERE cust_id = ~A 
                               AND tenant_id = ~A
                               AND deleted_state = 'N'
                               AND wallet_status IN ('ACTIVE', 'INACTIVE')"
                         cust-id tenant-id))))
    (when result
      (list :wallet-count (first (first result))
            :total-balance (second (first result))
            :total-loaded (third (first result))
            :total-spent (fourth (first result))))))

;;;; ----------------------------------------------------------------------------
;;;; 9. HELPER FUNCTIONS
;;;; ----------------------------------------------------------------------------

(defun create-wallet-transaction (wallet txn-type amount &key
                                         (balance-before nil)
                                         (balance-after nil)
                                         (order-id nil)
                                         (payment-id nil)
                                         (description nil)
                                         (reference-number nil)
                                         (created-by nil)
                                         (requires-approval nil))
  "Create a wallet transaction record."
  (let ((txn (make-instance 'dod-cust-wallet-transactions
               :wallet-id (slot-value wallet 'row-id)
               :txn-type txn-type
               :txn-amount amount
               :balance-before (or balance-before 
                                  (slot-value wallet 'balance))
               :balance-after (or balance-after 
                                 (+ (slot-value wallet 'balance) amount))
               :order-id order-id
               :payment-id payment-id
               :description description
               :reference-number reference-number
               :txn-status "SUCCESS"
               :processed-at (get-universal-time)
               :created-by created-by
               :requires-approval requires-approval
               :tenant-id (slot-value wallet 'tenant-id))))
    
    (clsql:update-records-from-instance txn)
    txn))

(defun month-changed-p (last-reset)
  "Check if month has changed since last reset."
  (when last-reset
    (multiple-value-bind (sec min hour day month year)
        (decode-universal-time (get-universal-time))
      (multiple-value-bind (l-sec l-min l-hour l-day l-month l-year)
          (decode-universal-time last-reset)
        (or (/= year l-year) (/= month l-month))))))

(defun day-changed-p (last-reset)
  "Check if day has changed since last reset."
  (when last-reset
    (multiple-value-bind (sec min hour day month year)
        (decode-universal-time (get-universal-time))
      (multiple-value-bind (l-sec l-min l-hour l-day l-month l-year)
          (decode-universal-time last-reset)
        (or (/= year l-year) (/= month l-month) (/= day l-day))))))

(defun get-current-month-start ()
  "Get timestamp for start of current month."
  (multiple-value-bind (sec min hour day month year)
      (decode-universal-time (get-universal-time))
    (encode-universal-time 0 0 0 1 month year)))

(defun get-current-date ()
  "Get current date."
  (multiple-value-bind (sec min hour day month year)
      (decode-universal-time (get-universal-time))
    (encode-universal-time 0 0 0 day month year)))

;;;; ----------------------------------------------------------------------------
;;;; 10. BULK OPERATIONS
;;;; ----------------------------------------------------------------------------

(defun bulk-configure-alerts (cust-id tenant-id alert-config)
  "Configure alerts for all wallets of a customer."
  (let ((wallets (clsql:select 'dod-cust-wallet
                   :where [and [= [cust-id] cust-id]
                               [= [tenant-id] tenant-id]
                               [= [deleted-state] "N"]]
                   :flatp t)))
    
    (dolist (wallet wallets)
      (apply #'configure-alerts wallet alert-config))
    
    (length wallets)))

(defun get-all-customer-wallets (cust-id tenant-id &key 
                                         (include-closed nil))
  "Get all wallets for a customer."
  (let ((conditions [and [= [cust-id] cust-id]
                         [= [tenant-id] tenant-id]
                         [= [deleted-state] "N"]]))
    
    (unless include-closed
      (setf conditions [and conditions 
                            [not [= [wallet-status] "CLOSED"]]]))
    
    (clsql:select 'dod-cust-wallet
      :where conditions
      :order-by '(([vendor-id] :asc))
      :flatp t)))

;;;; End of implementation
;;;; ============================================================================
