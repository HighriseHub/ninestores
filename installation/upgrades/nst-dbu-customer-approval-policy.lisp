;;; nst-dbu-customer-approval-policy.lisp — ABAC for the customer approval queue, 2026-10.
;;; COMPADMIN-only, and a suspended tenant cannot decide.

;; -*- mode: common-lisp; coding: utf-8 -*-
(in-package :nstores)
(clsql:file-enable-sql-reader-syntax)

(defun migrate-2026Oct-customer-approval-policy ()
  "Idempotent: the page plus the two decision actions, all COMPADMIN-only."
  (let ((tenant-id 1))
    (insert-bus-transaction
     "com.hhub.transaction.customer.approval.page"
     "/hhub/hhubcustomerapprovalpage"
     "READ"
     :policy-name "com.hhub.policy.customer.approval.page"
     :policy-description "Only a company admin can see the customer approval queue."
     :policy-func "com-hhub-policy-customer-approval-page"
     :trans-func "com-hhub-transaction-customer-approval-page"
     :tenant-id tenant-id)
    (insert-bus-transaction
     "com.hhub.transaction.customer.approve.action"
     "/hhub/hhubcustomerapproveaction"
     "UPDATE"
     :policy-name "com.hhub.policy.customer.approve.action"
     :policy-description "Only a company admin can approve a customer."
     :policy-func "com-hhub-policy-customer-approve-action"
     :trans-func "com-hhub-transaction-customer-approve-action"
     :tenant-id tenant-id)
    (insert-bus-transaction
     "com.hhub.transaction.customer.reject.action"
     "/hhub/hhubcustomerrejectaction"
     "UPDATE"
     :policy-name "com.hhub.policy.customer.reject.action"
     :policy-description "Only a company admin can reject a customer."
     :policy-func "com-hhub-policy-customer-reject-action"
     :trans-func "com-hhub-transaction-customer-reject-action"
     :tenant-id tenant-id)))
