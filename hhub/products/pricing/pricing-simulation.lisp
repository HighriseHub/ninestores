;;; pricing-simulation.lisp
;;;
;;; Copyright (c) 2027 Nine Stores. All rights reserved.
;;;
;;; Distributed under the MIT License. See LICENSE file in the project root.

;;;; spiral-pricing-simulation.lisp
;;;; Demonstration of Amul BOGO + GST + Shipping + Surcharge
;;;; using the spiral-framework

;; -*- mode: common-lisp; coding: utf-8 -*-
(in-package :nstores)

;; --- BOGO: Buy Amul Butter 500g, Get Amul Curd 250ml Free ---
(defun bogo-amul-butter (order)
  (let ((butter-price 250.0)) ;; price of butter
    ;; Apply butter price to total
    (incf (order-state-total-amount order) butter-price)
    ;; Add free curd
    (push '("Free Amul Curd 250ml" 0.0) (order-state-discounts order)))
  order)

;; --- GST: 5% for same state (Maharashtra in this example) ---
(defun gst-same-state (order)
  (let* ((gst-rate 0.05)
         (tax (* gst-rate (order-state-total-amount order))))
    (push `("GST" ,tax) (order-state-taxes order))
    (incf (order-state-total-amount order) tax))
  order)

;; --- Shipping ---
(defun shipping-charge (order)
  (let ((weight-grams 500) ;; butter weight
        (base-shipping 20.0)
        (extra-charge-per-500g 10.0))
    (let ((extra-blocks (max 0 (floor (- weight-grams 500) 500))))
      (incf (order-state-total-amount order)
            (+ base-shipping (* extra-blocks extra-charge-per-500g)))))
  order)

;; --- Payment surcharge ---
(defun payment-surcharge (order)
  ;; Hardcode payment method for demo: credit card
  (let ((method :credit-card)
        (order-val (order-state-total-amount order)))
    (cond
      ((eq method :upi) nil) ;; free
      ((eq method :debit-card)
       (incf (order-state-total-amount order) 20.0))
      ((eq method :credit-card)
       (if (> order-val 5000)
           (incf (order-state-total-amount order) (* 0.01 order-val))
           (incf (order-state-total-amount order) 50.0)))))
  order)

;; --- Build Spiral ---
(defun build-amul-bogo-spiral ()
  (let* ((spiral (make-spiral :name "Amul BOGO Pricing" :num-points 4
                              :start-angle 0.0 :end-angle (* 2 pi)))
         (nodes (spiral-nodes spiral)))
    ;; Assign rules to spiral nodes in geometric sequence
    (setf (spiral-node-lisp-function (nth 0 nodes)) #'bogo-amul-butter)
    (setf (spiral-node-lisp-function (nth 1 nodes)) #'gst-same-state)
    (setf (spiral-node-lisp-function (nth 2 nodes)) #'shipping-charge)
    (setf (spiral-node-lisp-function (nth 3 nodes)) #'payment-surcharge)
    spiral))

;; --- Run Simulation ---
(defun simulate-amul-bogo ()
  (let ((order (make-order-state :total-amount 0.0
                                 :customer-id 101
                                 :seller-region :maharashtra
                                 :is-vip-customer nil
                                 :is-festival-day nil)))
    (run-engine (build-amul-bogo-spiral) order)))
