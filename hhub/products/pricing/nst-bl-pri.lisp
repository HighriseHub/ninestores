;;; nst-bl-pri.lisp
;;;
;;; Copyright (c) 2027 Nine Stores. All rights reserved.
;;;
;;; Distributed under the MIT License. See LICENSE file in the project root.

;;;; spiral-framework.lisp
;;;; A self-contained framework for the spiral-based pricing engine POC.
;; -*- mode: common-lisp; coding: utf-8 -*-
(in-package :nstores)

;; --- 1. Data Structures ---

(defclass spiral ()
  ((id :initform (gensym) :reader spiral-id)
   (name :initarg :name :accessor spiral-name)
   (nodes :initarg :nodes :accessor spiral-nodes)
   (parent-node :initarg :parent-node :accessor spiral-parent-node)
   (geometric-params :initarg :geometric-params :accessor spiral-geometric-params)
   (creation-timestamp :initform (get-universal-time) :reader spiral-creation-timestamp)))

(defstruct spiral-node
  (complex-point (complex 0.0 0.0) :type complex)
  (lisp-function (lambda (x) x) :type function)
  (children '() :type list)
  (branching-condition nil :type (or function null))
  (parent-spiral nil :type (or spiral null)))

(defstruct order-state
  (total-amount 0.0 :type single-float)
  (discounts '() :type list)
  (taxes '() :type list)
  (customer-id nil :type (or integer null))
  (is-vip-customer nil :type boolean)
  (seller-region nil :type (or keyword null))
  (ip-address nil :type (or string null))
  (is-festival-day nil :type boolean))

;; --- 2. Geometric Functions ---

(defun golden-spiral-points (start-angle end-angle num-points &key (a 1.0) (b 0.306349))
  "Generates a list of complex points along a golden spiral."
  (let* ((step (/ (- end-angle start-angle) (max 1 (- num-points 1)))))
    (loop for i from 0 below num-points
          collect (let* ((angle (+ start-angle (* i step)))
                         (r (* a (exp (* b angle)))))
                    (complex (* r (cos angle)) (* r (sin angle)))))))

;; --- 3. Core Engine Functions ---

(defun make-spiral (&key name (parent-node nil) (a 1.0) (b 0.306349) (start-angle 0.0) (end-angle (* 2 pi)) (num-points 10))
  "Creates and returns a new SPIRAL instance, populating it with nodes."
  (let* ((new-spiral (make-instance 'spiral
                                    :name name
                                    :parent-node parent-node
                                    :geometric-params (list :a a :b b :start-angle start-angle :end-angle end-angle :num-points num-points)))
         (points (golden-spiral-points start-angle end-angle num-points :a a :b b))
         (nodes (loop for point in points
                      collect (make-spiral-node :complex-point point :parent-spiral new-spiral))))
    (setf (spiral-nodes new-spiral) nodes)
    new-spiral))

(defun traverse-spiral (spiral order-state)
  "Executes the functions of each node in the spiral, passing the order-state."
  (let ((current-state order-state))
    (loop for node in (spiral-nodes spiral)
          do (setf current-state (funcall (spiral-node-lisp-function node) current-state))
          when (and (spiral-node-branching-condition node)
                    (funcall (spiral-node-branching-condition node) current-state)
                    (spiral-node-children node))
          do (loop for child-spiral in (spiral-node-children node)
                   do (setf current-state (traverse-spiral child-spiral current-state))))
    current-state))

(defun run-engine (root-spiral order-state)
  "The main entry point for the pricing engine. Starts the traversal from the root spiral."
  (traverse-spiral root-spiral order-state))

(defun add-branch (parent-node &rest spiral-args)
  "Creates a new spiral and adds it as a child to a specific parent-node."
  (let ((new-spiral (apply #'make-spiral :parent-node parent-node spiral-args)))
    (push new-spiral (spiral-node-children parent-node))))

(defun prune-spiral-at-node (spiral cut-node)
  "Removes all nodes from the cut-node to the end of the spiral. Destructive."
  (let ((nodes (spiral-nodes spiral)))
    (loop for node in nodes
          do (when (eq node cut-node)
               (setf (spiral-nodes spiral) (subseq nodes 0 (position node nodes)))
               (return)))))

(defun cut-leaf (parent-node)
  "Cuts the last leaf from a parent node's list of children. Destructive."
  (setf (spiral-node-children parent-node)
        (nbutlast (spiral-node-children parent-node))))

(defun shed-leaves-by-age (root-spiral max-age-in-seconds)
  "Traverses the spiral tree and removes 'old' children (leaves)."
  (labels ((traverse-and-shed (node)
             (setf (spiral-node-children node)
                   (delete-if (lambda (child-spiral)
                                (< (spiral-creation-timestamp child-spiral)
                                   (- (get-universal-time) max-age-in-seconds)))
                              (spiral-node-children node)))
             (mapc #'traverse-and-shed (spiral-node-children node))))
    (mapc #'traverse-and-shed (spiral-nodes root-spiral))))
