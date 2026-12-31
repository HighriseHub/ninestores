;;; pricing-example2.lisp
;;;
;;; Copyright (c) 2027 Nine Stores. All rights reserved.
;;;
;;; Distributed under the MIT License. See LICENSE file in the project root.

;; -*- mode: common-lisp; coding: utf-8 -*-
(in-package :nstores)

;;;; plane-poc.lisp
;;;; Proof of Concept: 2D Complex Plane Execution Model in Common Lisp

;;; ------------------------------------------------------------
;;; 1. Define Plane
;;; ------------------------------------------------------------

(defparameter *plane-size* 10) ;; 10x10 grid for demo

(defparameter *plane*
  (make-array (list *plane-size* *plane-size*)
              :initial-element nil))

(defun place-function (fn x y)
  "Place function FN at coordinates (x,y) on the plane."
  (setf (aref *plane* x y) fn))

(defun fetch-function (x y)
  "Fetch function at (x,y)."
  (aref *plane* x y))

;;; ------------------------------------------------------------
;;; 2. Traversals
;;; ------------------------------------------------------------

(defun spiral-traversal (center-x center-y steps)
  "Generate spiral traversal coordinates starting from (center-x,center-y)."
  (let ((coords '())
        (dx 0)
        (dy -1)
        (x center-x)
        (y center-y))
    (dotimes (i (* steps steps))
      (when (and (>= x 0) (< x *plane-size*)
                 (>= y 0) (< y *plane-size*))
        (push (list x y) coords))
      (when (or (= x y)
                (and (< x 0) (= (- x) y))
                (and (> x 0) (= x (- y))))
        (rotatef dx dy)
        (setf dx (- dx)))
      (incf x dx)
      (incf y dy))
    (reverse coords)))

(defun radial-traversal (x y radius)
  "Return coordinates in a circle/shell around (x,y)."
  (loop for angle from 0 below (* 2 pi) by (/ pi 4)
        collect (list (+ x (round (* radius (cos angle))))
                      (+ y (round (* radius (sin angle)))))))

;;; ------------------------------------------------------------
;;; 3. Execution Engine
;;; ------------------------------------------------------------

(defun execute-traversal (coords context)
  "Executes functions at COORDS in order, passing CONTEXT along."
  (dolist (c coords context)
    (destructuring-bind (x y) c
      (let ((fn (fetch-function x y)))
        (when fn
          (setf context (funcall fn context)))))))

;;; ------------------------------------------------------------
;;; 4. Domain Functions (Pricing Example)
;;; ------------------------------------------------------------

(defun apply-bogo (ctx)
  (let ((items (getf ctx :items)))
    (when (>= (length items) 2)
      (push (car items) items)) ;; free item
    (setf (getf ctx :items) items)
    ctx))

(defun apply-gst (ctx)
  (let* ((subtotal (getf ctx :subtotal))
         (gst (* subtotal 0.18)))
    (setf (getf ctx :tax) gst)
    (incf (getf ctx :total) gst)
    ctx))

(defun apply-shipping (ctx)
  (let ((shipping 50))
    (incf (getf ctx :total) shipping)
    (setf (getf ctx :shipping) shipping)
    ctx))

;;; ------------------------------------------------------------
;;; 5. Example Setup and Run
;;; ------------------------------------------------------------

;; Place functions on the plane (center at (5,5))
(place-function #'apply-bogo     5 5)  ;; BOGO at center
(place-function #'apply-gst      6 5)  ;; GST on x+1
(place-function #'apply-shipping 7 5)  ;; Shipping further out

(defun run-example ()
  "Run the BOGO + GST + Shipping example via spiral traversal."
  (let* ((ctx (list :items '(butter butter)
                    :subtotal 200
                    :total 200))
         (path (spiral-traversal 5 5 3)))
    (execute-traversal path ctx)))

;;; ------------------------------------------------------------
;;; End of File
