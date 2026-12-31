;;; spiral-traversal.lisp
;;;
;;; Copyright (c) 2027 Nine Stores. All rights reserved.
;;;
;;; Distributed under the MIT License. See LICENSE file in the project root.

;; -*- mode: common-lisp; coding: utf-8 -*-
(in-package :nstores)

;;; spiral-plane.lisp
;;; Prototype for 2D function placement + spiral traversal execution

(defparameter *grid-size* 100)  ; 100 x 100 = 10,000 cells
(defparameter *plane* (make-array (list *grid-size* *grid-size*)))
;;; ------------------------------------------------------------
;;; 2. Golden Spiral Generator
;;; ------------------------------------------------------------

(defparameter +phi+ (/ (+ 1 (sqrt 5)) 2.0)) ;; golden ratio ≈ 1.618


(defun make-plane (n)
  "Create an NxN plane initialized with NIL."
  (make-array (list n n) :initial-element nil))

(defun place-function (plane fn row col)
  "Place FN into PLANE at coordinates (row,col)."
  (when (and (>= row 0) (< row (array-dimension plane 0))
             (>= col 0) (< col (array-dimension plane 1)))
    (setf (aref plane row col) fn)))


(defun make-dummy-function (id)
  "Return a closure that represents a dummy function."
  (lambda ()
    ;; Simulate some lightweight work
    (let ((x 0))
      (dotimes (i 1000 x)
        (setf x (+ x i))))
    id))

(defun populate-plane ()
  "Fill the 2D plane with dummy functions."
  (let ((id 0))
    (dotimes (row *grid-size*)
      (dotimes (col *grid-size*)
        (setf (aref *plane* row col) (make-dummy-function id))
        (incf id)))))

(defun golden-spiral-indices (n num-points)
  "Return an array of coordinates (row col) along a golden spiral
   inside an NxN grid, with NUM-POINTS total samples."
  (let* ((coords (make-array num-points))
         (center (/ n 2))
         (a 1.0))
    (dotimes (k num-points)
      (let* ((theta (* k 0.1)) ;; step size
             (r (* a (expt +phi+ (/ theta pi))))
             (x (round (+ center (* r (cos theta)))))
             (y (round (+ center (* r (sin theta))))))
        (setf (aref coords k) (list x y))))
    coords))

(defun run-spiral (plane coords)
  "Traverse PLANE following spiral coordinates COORDS.
   Executes functions and returns a list of results."
  (let ((results '()))
    (dotimes (i (length coords))
      (destructuring-bind (row col) (aref coords i)
        (when (and (>= row 0) (< row (array-dimension plane 0))
                   (>= col 0) (< col (array-dimension plane 1)))
          (let ((fn (aref plane row col)))
            (when fn
              (push (funcall fn) results))))))
    (nreverse results)))
;;; ------------------------------------------------------------
;;; 4. Auto-generated Functions
;;; ------------------------------------------------------------

(defun make-functions (count)
  "Generate COUNT functions that return their ID string."
  (let ((fns (make-array count)))
    (dotimes (i count)
      (setf (aref fns i)
            (let ((id i))
              (lambda () (format nil "FN-~5,'0D" id)))))
    fns))

;;; ------------------------------------------------------------
;;; 5. Main Demo
;;; ------------------------------------------------------------

(defun main ()
  "Demo run: build a 200x200 plane, place 10K functions on golden spiral, and traverse."
  (let* ((n 200) ;; size of the plane
         (num-fns 10000)
         (plane (make-plane n))
         (coords (golden-spiral-indices n num-fns))
         (fns (make-functions num-fns)))
    ;; place functions along spiral
    (dotimes (i num-fns)
      (destructuring-bind (row col) (aref coords i)
        (place-function plane (aref fns i) row col)))
    ;; run traversal
    (let ((results (run-spiral plane coords)))
      ;; show only first 20 results for sanity
      (format t "First 20 results: ~A~%" (subseq results 0 20))
      (format t "Total executed: ~A~%" (length results)))))


;;; Run main if file is loaded directly
(main)


