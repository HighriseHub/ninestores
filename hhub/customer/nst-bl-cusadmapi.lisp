;;; nst-bl-cusadmapi.lisp — company-admin customer approval: action routes + API bindings.
;;; Panini: transport only. The state law lives in approve-customer / reject-customer.

;; -*- mode: common-lisp; coding: utf-8 -*-
(in-package :nstores)

(defun nst-cusadm-require-compadmin ()
  :documentation "Fail-closed role gate for the admin customer endpoints. The conflodis2
transaction seam does not run ABAC yet, so the action verb is the last place that can refuse."
  (let ((role (handler-case (com-hhub-attribute-role-name) (condition () nil))))
    (unless (and role (string-equal role "COMPADMIN"))
      (error 'api-forbidden :message "company administrator role required"))))

;;; ── action verbs (Tier 2), uniform signature (request ctx) ────────────────

(defun route-cusadm-pending (request ctx)
  "कर्म = the pending customer collection. Hydrated to nst-customer because
   domain->response has no method for a raw dod-cust-profile row."
  (declare (ignore request))
  (nst-cusadm-require-compadmin)
  (let ((tenant-id (slot-value (domain-ctx-tenant ctx) 'row-id)))
    (mapcar (lambda (dbobj)
	      (let ((entity (make-instance 'nst-customer :tenant-id tenant-id)))
		(setf (company entity) (domain-ctx-tenant ctx))
		(nst-copy-customer-dbtodomain dbobj entity)
		entity))
	    (select-pending-customers-for-tenant tenant-id))))

(defun route-cusadm-approve (request ctx)
  "Approve one pending customer, addressed by :row-id."
  (nst-cusadm-require-compadmin)
  (approve-customer (getf (params request) :row-id) ctx))

(defun route-cusadm-reject (request ctx)
  "Reject one pending customer with a mandatory :reason — a rejection mail must
   be able to say why, so an empty reason is a client error, not a default."
  (nst-cusadm-require-compadmin)
  (let ((reason (string-trim " " (or (getf (params request) :reason) ""))))
    (when (zerop (length reason))
      (api-client-error "reject requires a non-empty reason"))
    (reject-customer (getf (params request) :row-id) ctx reason)))

;;; ── action routes ─────────────────────────────────────────────────────────

(register-action-route 'route-cusadm-pending
		       :request-class 'nst-request-model
		       :output-type :json
		       :description "List the session tenant's customers awaiting approval."
		       :required-roles '(compadmin)
		       :audit-level :read
		       :tags '(admin customer api v1))

(register-action-route 'route-cusadm-approve
		       :request-class 'nst-request-model
		       :output-type :json
		       :description "Approve a pending customer of the session tenant."
		       :required-roles '(compadmin)
		       :audit-level :full
		       :tags '(admin customer api v1))

(register-action-route 'route-cusadm-reject
		       :request-class 'nst-request-model
		       :output-type :json
		       :description "Reject a pending customer with a reason."
		       :required-roles '(compadmin)
		       :audit-level :full
		       :tags '(admin customer api v1))

;;; ── API bindings ──────────────────────────────────────────────────────────

(register-api-route 'route-cusadm-pending
		    :method :get
		    :path "/hhub/api/v1/admin/customers/pending"
		    :success-status 200
		    :auth-scope :session
		    :description "List pending B2B customers for the authenticated tenant. Empty list is 200 [].")

(register-api-route 'route-cusadm-approve
		    :method :put
		    :path "/hhub/api/v1/admin/customers/{id}/approve"
		    :path-params '(("id" . :row-id))
		    :success-status 200
		    :auth-scope :session
		    :description "Approve a pending customer: sets approved-flag/status and the approving administrator. 404 outside the tenant, 409 unless N/PENDING.")

(register-api-route 'route-cusadm-reject
		    :method :put
		    :path "/hhub/api/v1/admin/customers/{id}/reject"
		    :path-params '(("id" . :row-id))
		    :success-status 200
		    :auth-scope :session
		    :description "Reject a pending customer. Body: {\"reason\": \"...\"} — required. 400 when blank, 404 outside the tenant, 409 unless N/PENDING.")
