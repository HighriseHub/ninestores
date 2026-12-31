;;; nst-ui-CustomerUser.lisp
;;;
;;; Copyright (c) 2027 Nine Stores. All rights reserved.
;;;
;;; Distributed under the MIT License. See LICENSE file in the project root.

;; -*- mode: common-lisp; coding: utf-8 -*
(in-package :nstores)

(defun CustomerUser-search-html ()
  :description "This will create a html search box widget"
  (cl-who:with-html-output (*standard-output* nil)
    (:div :class "row"
	  (:div :id "custom-search-input"
		(:div :class "input-group col-xs-12 col-sm-6 col-md-6 col-lg-6"
		      (with-html-search-form "idsyssearchCustomerUser" "syssearchCustomerUser" "idCustomerUserlivesearch" "CustomerUserlivesearch" "searchCustomerUseraction" "onkeyupsearchform1event();" "Search for an CustomerUser"
			(submitsearchform1event-js "#idCustomerUserlivesearch" "#CustomerUserlivesearchresult")))))))

(defun com-hhub-transaction-show-CustomerUser-page ()
  :description "This is a show list page for all the CustomerUser entities"
  (with-cust-session-check ;; delete if not needed. 
  (with-vend-session-check ;; delete if not needed. 
  (with-cad-session-check ;; delete if not needed. 
  (with-opr-session-check ;; delete if not needed. 
    (with-mvc-ui-page "CustomerUser" #'create-model-for-showCustomerUser #'create-widgets-for-showCustomerUser :role :superadmin :customer :vendor :compadmin)))))) ;; keep only one role, delete reset. 

(defun create-model-for-showCustomerUser ()
  :description "This is a model function which will create a model to show CustomerUser entities"
  (let* ((company (get-login-company))
	 (username (get-login-user-name))
	 (presenterobj (make-instance 'CustomerUserPresenter))
	 (requestmodelobj (make-instance 'CustomerUserRequestModel
					 :company company))
	 (adapterobj (make-instance 'CustomerUserAdapter))
	 (objlst (processreadallrequest adapterobj requestmodelobj))
	 (responsemodellist (processresponselist adapterobj objlst))
	 (viewallmodel (CreateAllViewModel presenterobj responsemodellist))
	 (htmlview (make-instance 'CustomerUserHTMLView))
	 (params nil))

    (setf params (acons "username" (get-login-user-name) params))
    (setf params (acons "rolename" (get-login-user-role-name) params))
    (setf params (acons "uri" (hunchentoot:request-uri*)  params))
    (with-hhub-transaction "com-hhub-transaction-CustomerUser-page" params 
      (function (lambda ()
	(values viewallmodel htmlview username))))))

(defun create-widgets-for-showCustomerUser (modelfunc)
 :description "This is the view/widget function for show CustomerUser entities" 
  (multiple-value-bind (viewallmodel htmlview) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil)
		       (CustomerUser-search-html)
			 (:hr)))))
	  (widget2 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil) 
		       (with-html-div-row
			 (:h4 "Showing records for CustomerUser."))
		       (:div :id "CustomerUserlivesearchresult" 
			     (:div :class "row"
				   (:div :class"col-xs-6"
					 (:a :href "/hhub/addCustomerUser" (:i :class "fa-solid fa-plus") "&nbsp;&nbsp;Create CustomerUser"))
				   (:div :class "col-xs-6" :align "right" 
					 (:span :class "badge" (cl-who:str (format nil "~A" (length viewallmodel))))))
			     (:hr)
			     (cl-who:str (RenderListViewHTML htmlview viewallmodel)))))))
	  (widget3 (function (lambda ()
		     (submitformevent-js "#CustomerUserlivesearchresult")))))
      (list widget1 widget2 widget3))))

(defun create-widgets-for-updateCustomerUser (modelfunc)
:description "This is a widgets function for update CustomerUser entity"      
  (funcall #'create-widgets-for-genericredirect modelfunc))






(defmethod RenderListViewHTML ((htmlview CustomerUserHTMLView) viewmodellist)
  :description "This is a HTML View rendering function for CustomerUser entities, which will display each CustomerUser entity in a row"
  (when viewmodellist
    (display-as-table (list "customer-id" "username" "password" "salt" "full-name" "email" "phone" "designation" "department" "user-role" "can-create-order" "can-create-bom" "can-create-pr" "can-approve-pr" "can-approve-order" "can-manage-wallet" "can-view-invoices" "can-download-reports" "can-manage-users" "can-manage-company-profile" "order-approval-limit" "pr-approval-limit" "daily-order-limit" "monthly-order-limit" "allowed-vendors" "restricted-vendors" "allowed-categories" "is-active" "is-primary-user" "email-verified" "phone-verified" "password-reset-token" "password-reset-expiry" "last-password-change" "force-password-change" "last-login-at" "last-login-ip" "failed-login-attempts") viewmodellist 'display-CustomerUser-row)))

(defun create-model-for-searchCustomerUser ()
  :description "This is a model function for search CustomerUser entities/entity" 
  (let* ((search-clause (hunchentoot:parameter "CustomerUserlivesearch"))
	 (company (get-login-company))
	 (presenterobj (make-instance 'CustomerUserPresenter))
	 (requestmodelobj (make-instance 'CustomerUserSearchRequestModel
						 :field1 search-clause
						 :company company))
	 (adapterobj (make-instance 'CustomerUserAdapter))
	 (domainobjlst (processreadallrequest adapterobj requestmodelobj))
	 (responsemodellist (processresponselist adapterobj domainobjlst))
	 (viewallmodel (CreateAllViewModel presenterobj responsemodellist))
	 (htmlview (make-instance 'CustomerUserHTMLView))
	 (params nil))

    (setf params (acons "username" (get-login-user-name) params))
    (setf params (acons "rolename" (get-login-user-role-name) params))
    (setf params (acons "uri" (hunchentoot:request-uri*)  params))
    (with-hhub-transaction "com-hhub-transaction-search-CustomerUser-action" params 
      (function (lambda ()
	(values viewallmodel htmlview))))))



(defun com-hhub-transaction-search-CustomerUser-action ()
  :description "This is a MVC function to search action for CustomerUser entities/entity" 
  (let* ((modelfunc (funcall #'create-model-for-searchCustomerUser))
	 (widgets (funcall #'create-widgets-for-searchCustomerUser modelfunc)))
    (cl-who:with-html-output-to-string (*standard-output* nil :prologue t :indent t)
      (loop for widget in widgets do
	(cl-who:str (funcall widget))))))

(defun create-model-for-updateCustomerUser ()
  :description "This is a model function for update CustomerUser entity"
  (let* ((customer-id (hunchentoot:parameter "customer-id"))
	 (username (hunchentoot:parameter "username"))
	 (password (hunchentoot:parameter "password"))
	 (salt (hunchentoot:parameter "salt"))
	 (full-name (hunchentoot:parameter "full-name"))
	 (email (hunchentoot:parameter "email"))
	 (phone (hunchentoot:parameter "phone"))
	 (designation (hunchentoot:parameter "designation"))
	 (department (hunchentoot:parameter "department"))
	 (user-role (hunchentoot:parameter "user-role"))
	 (can-create-order (hunchentoot:parameter "can-create-order"))
	 (can-create-bom (hunchentoot:parameter "can-create-bom"))
	 (can-create-pr (hunchentoot:parameter "can-create-pr"))
	 (can-approve-pr (hunchentoot:parameter "can-approve-pr"))
	 (can-approve-order (hunchentoot:parameter "can-approve-order"))
	 (can-manage-wallet (hunchentoot:parameter "can-manage-wallet"))
	 (can-view-invoices (hunchentoot:parameter "can-view-invoices"))
	 (can-download-reports (hunchentoot:parameter "can-download-reports"))
	 (can-manage-users (hunchentoot:parameter "can-manage-users"))
	 (can-manage-company-profile (hunchentoot:parameter "can-manage-company-profile"))
	 (order-approval-limit (hunchentoot:parameter "order-approval-limit"))
	 (pr-approval-limit (hunchentoot:parameter "pr-approval-limit"))
	 (daily-order-limit (hunchentoot:parameter "daily-order-limit"))
	 (monthly-order-limit (hunchentoot:parameter "monthly-order-limit"))
	 (allowed-vendors (hunchentoot:parameter "allowed-vendors"))
	 (restricted-vendors (hunchentoot:parameter "restricted-vendors"))
	 (allowed-categories (hunchentoot:parameter "allowed-categories"))
	 (is-active (hunchentoot:parameter "is-active"))
	 (is-primary-user (hunchentoot:parameter "is-primary-user"))
	 (email-verified (hunchentoot:parameter "email-verified"))
	 (phone-verified (hunchentoot:parameter "phone-verified"))
	 (password-reset-token (hunchentoot:parameter "password-reset-token"))
	 (password-reset-expiry (hunchentoot:parameter "password-reset-expiry"))
	 (last-password-change (hunchentoot:parameter "last-password-change"))
	 (force-password-change (hunchentoot:parameter "force-password-change"))
	 (last-login-at (hunchentoot:parameter "last-login-at"))
	 (last-login-ip (hunchentoot:parameter "last-login-ip"))
	 (failed-login-attempts (hunchentoot:parameter "failed-login-attempts"))
	 (floatfield1 (float (with-input-from-string (in (hunchentoot:parameter "floatfield1"))
		   (read in))))
	 (company (get-login-company)) ;; or get ABAC subject specific login company function. 
	 (requestmodel (make-instance 'CustomerUserRequestModel
					 :customer-id customer-id
					 :username username
					 :password password
					 :salt salt
					 :full-name full-name
					 :email email
					 :phone phone
					 :designation designation
					 :department department
					 :user-role user-role
					 :can-create-order can-create-order
					 :can-create-bom can-create-bom
					 :can-create-pr can-create-pr
					 :can-approve-pr can-approve-pr
					 :can-approve-order can-approve-order
					 :can-manage-wallet can-manage-wallet
					 :can-view-invoices can-view-invoices
					 :can-download-reports can-download-reports
					 :can-manage-users can-manage-users
					 :can-manage-company-profile can-manage-company-profile
					 :order-approval-limit order-approval-limit
					 :pr-approval-limit pr-approval-limit
					 :daily-order-limit daily-order-limit
					 :monthly-order-limit monthly-order-limit
					 :allowed-vendors allowed-vendors
					 :restricted-vendors restricted-vendors
					 :allowed-categories allowed-categories
					 :is-active is-active
					 :is-primary-user is-primary-user
					 :email-verified email-verified
					 :phone-verified phone-verified
					 :password-reset-token password-reset-token
					 :password-reset-expiry password-reset-expiry
					 :last-password-change last-password-change
					 :force-password-change force-password-change
					 :last-login-at last-login-at
					 :last-login-ip last-login-ip
					 :failed-login-attempts failed-login-attempts
					 :company company))
	 (adapterobj (make-instance 'CustomerUserAdapter))
	 (redirectlocation  "/hhub/CustomerUser")
	 (params nil))
    (setf params (acons "username" (get-login-user-name) params))
    (setf params (acons "rolename" (get-login-user-role-name) params))
    (setf params (acons "uri" (hunchentoot:request-uri*)  params))
    (with-hhub-transaction "com-hhub-transaction-update-CustomerUser-action" params 
      (handler-case 
	  (let ((domainobj (ProcessUpdateRequest adapterobj requestmodel)))
	    (function (lambda ()
	      (values redirectlocation domainobj))))
	(error (c)
	  (error 'hhub-business-function-error :errstring (format t "got an exception ~A" c)))))))


(defun create-model-for-createCustomerUser ()
  :description "This is a create model function for creating a CustomerUser entity"
  (let* ((customer-id (hunchentoot:parameter "customer-id"))
	 (username (hunchentoot:parameter "username"))
	 (password (hunchentoot:parameter "password"))
	 (salt (hunchentoot:parameter "salt"))
	 (full-name (hunchentoot:parameter "full-name"))
	 (email (hunchentoot:parameter "email"))
	 (phone (hunchentoot:parameter "phone"))
	 (designation (hunchentoot:parameter "designation"))
	 (department (hunchentoot:parameter "department"))
	 (user-role (hunchentoot:parameter "user-role"))
	 (can-create-order (hunchentoot:parameter "can-create-order"))
	 (can-create-bom (hunchentoot:parameter "can-create-bom"))
	 (can-create-pr (hunchentoot:parameter "can-create-pr"))
	 (can-approve-pr (hunchentoot:parameter "can-approve-pr"))
	 (can-approve-order (hunchentoot:parameter "can-approve-order"))
	 (can-manage-wallet (hunchentoot:parameter "can-manage-wallet"))
	 (can-view-invoices (hunchentoot:parameter "can-view-invoices"))
	 (can-download-reports (hunchentoot:parameter "can-download-reports"))
	 (can-manage-users (hunchentoot:parameter "can-manage-users"))
	 (can-manage-company-profile (hunchentoot:parameter "can-manage-company-profile"))
	 (order-approval-limit (hunchentoot:parameter "order-approval-limit"))
	 (pr-approval-limit (hunchentoot:parameter "pr-approval-limit"))
	 (daily-order-limit (hunchentoot:parameter "daily-order-limit"))
	 (monthly-order-limit (hunchentoot:parameter "monthly-order-limit"))
	 (allowed-vendors (hunchentoot:parameter "allowed-vendors"))
	 (restricted-vendors (hunchentoot:parameter "restricted-vendors"))
	 (allowed-categories (hunchentoot:parameter "allowed-categories"))
	 (is-active (hunchentoot:parameter "is-active"))
	 (is-primary-user (hunchentoot:parameter "is-primary-user"))
	 (email-verified (hunchentoot:parameter "email-verified"))
	 (phone-verified (hunchentoot:parameter "phone-verified"))
	 (password-reset-token (hunchentoot:parameter "password-reset-token"))
	 (password-reset-expiry (hunchentoot:parameter "password-reset-expiry"))
	 (last-password-change (hunchentoot:parameter "last-password-change"))
	 (force-password-change (hunchentoot:parameter "force-password-change"))
	 (last-login-at (hunchentoot:parameter "last-login-at"))
	 (last-login-ip (hunchentoot:parameter "last-login-ip"))
	 (failed-login-attempts (hunchentoot:parameter "failed-login-attempts"))
	 (floatfield1 (float (with-input-from-string (in (hunchentoot:parameter "floatfield1"))
		   (read in))))
	 (company (get-login-company)) ;; or get ABAC subject specific login company function. 
	 (requestmodel (make-instance 'CustomerUserRequestModel
					 :customer-id customer-id
					 :username username
					 :password password
					 :salt salt
					 :full-name full-name
					 :email email
					 :phone phone
					 :designation designation
					 :department department
					 :user-role user-role
					 :can-create-order can-create-order
					 :can-create-bom can-create-bom
					 :can-create-pr can-create-pr
					 :can-approve-pr can-approve-pr
					 :can-approve-order can-approve-order
					 :can-manage-wallet can-manage-wallet
					 :can-view-invoices can-view-invoices
					 :can-download-reports can-download-reports
					 :can-manage-users can-manage-users
					 :can-manage-company-profile can-manage-company-profile
					 :order-approval-limit order-approval-limit
					 :pr-approval-limit pr-approval-limit
					 :daily-order-limit daily-order-limit
					 :monthly-order-limit monthly-order-limit
					 :allowed-vendors allowed-vendors
					 :restricted-vendors restricted-vendors
					 :allowed-categories allowed-categories
					 :is-active is-active
					 :is-primary-user is-primary-user
					 :email-verified email-verified
					 :phone-verified phone-verified
					 :password-reset-token password-reset-token
					 :password-reset-expiry password-reset-expiry
					 :last-password-change last-password-change
					 :force-password-change force-password-change
					 :last-login-at last-login-at
					 :last-login-ip last-login-ip
					 :failed-login-attempts failed-login-attempts
					 :company company))
	 (adapterobj (make-instance 'CustomerUserAdapter))
	 (redirectlocation  "/hhub/CustomerUser")
	 (params nil))
    (setf params (acons "username" (get-login-user-name) params))
    (setf params (acons "rolename" (get-login-user-role-name) params))
    (setf params (acons "uri" (hunchentoot:request-uri*)  params))
    (with-hhub-transaction "com-hhub-transaction-create-CustomerUser-action" params 
      (handler-case 
	  (let ((domainobj (ProcessCreateRequest adapterobj requestmodel)))
	    ;; Create the GST HSN Code object if not present. 
	    (function (lambda ()
	      (values redirectlocation domainobj))))
	(error (c)
	  (error 'hhub-business-function-error :errstring (format t "got an exception ~A" c)))))))

(defun com-hhub-transaction-create-CustomerUser-dialog (&optional domainobj)
  :description "This function creates a dialog to create CustomerUser entity"
  (let* ((customer-id  (if domainobj (slot-value domainobj 'customer-id)))
	 (username  (if domainobj (slot-value domainobj 'username)))
	 (password  (if domainobj (slot-value domainobj 'password)))
	 (salt  (if domainobj (slot-value domainobj 'salt)))
	 (full-name  (if domainobj (slot-value domainobj 'full-name)))
	 (email  (if domainobj (slot-value domainobj 'email)))
	 (phone  (if domainobj (slot-value domainobj 'phone)))
	 (designation  (if domainobj (slot-value domainobj 'designation)))
	 (department  (if domainobj (slot-value domainobj 'department)))
	 (user-role  (if domainobj (slot-value domainobj 'user-role)))
	 (can-create-order  (if domainobj (slot-value domainobj 'can-create-order)))
	 (can-create-bom  (if domainobj (slot-value domainobj 'can-create-bom)))
	 (can-create-pr  (if domainobj (slot-value domainobj 'can-create-pr)))
	 (can-approve-pr  (if domainobj (slot-value domainobj 'can-approve-pr)))
	 (can-approve-order  (if domainobj (slot-value domainobj 'can-approve-order)))
	 (can-manage-wallet  (if domainobj (slot-value domainobj 'can-manage-wallet)))
	 (can-view-invoices  (if domainobj (slot-value domainobj 'can-view-invoices)))
	 (can-download-reports  (if domainobj (slot-value domainobj 'can-download-reports)))
	 (can-manage-users  (if domainobj (slot-value domainobj 'can-manage-users)))
	 (can-manage-company-profile  (if domainobj (slot-value domainobj 'can-manage-company-profile)))
	 (order-approval-limit  (if domainobj (slot-value domainobj 'order-approval-limit)))
	 (pr-approval-limit  (if domainobj (slot-value domainobj 'pr-approval-limit)))
	 (daily-order-limit  (if domainobj (slot-value domainobj 'daily-order-limit)))
	 (monthly-order-limit  (if domainobj (slot-value domainobj 'monthly-order-limit)))
	 (allowed-vendors  (if domainobj (slot-value domainobj 'allowed-vendors)))
	 (restricted-vendors  (if domainobj (slot-value domainobj 'restricted-vendors)))
	 (allowed-categories  (if domainobj (slot-value domainobj 'allowed-categories)))
	 (is-active  (if domainobj (slot-value domainobj 'is-active)))
	 (is-primary-user  (if domainobj (slot-value domainobj 'is-primary-user)))
	 (email-verified  (if domainobj (slot-value domainobj 'email-verified)))
	 (phone-verified  (if domainobj (slot-value domainobj 'phone-verified)))
	 (password-reset-token  (if domainobj (slot-value domainobj 'password-reset-token)))
	 (password-reset-expiry  (if domainobj (slot-value domainobj 'password-reset-expiry)))
	 (last-password-change  (if domainobj (slot-value domainobj 'last-password-change)))
	 (force-password-change  (if domainobj (slot-value domainobj 'force-password-change)))
	 (last-login-at  (if domainobj (slot-value domainobj 'last-login-at)))
	 (last-login-ip  (if domainobj (slot-value domainobj 'last-login-ip)))
	 (failed-login-attempts  (if domainobj (slot-value domainobj 'failed-login-attempts))))
    (cl-who:with-html-output (*standard-output* nil)
      (:div :class "row" 
	    (:div :class "col-xs-12 col-sm-12 col-md-12 col-lg-12"
		  (with-html-form (format nil "form-addCustomerUser~A" customer-id)  (if domainobj "updateCustomerUseraction" "createCustomerUseraction")
		    (:img :class "profile-img" :src "/img/logo.png" :alt "")
		    (:div :class "form-group"
			  (:input :class "form-control" :name "customer-id" :maxlength "20"  :value  customer-id :placeholder "CustomerUser (max 20 characters) " :type "text" ))
		    (:div :class "form-group"
			  (:label :for "description")
			  (:textarea :class "form-control" :name "description"  :placeholder "Description ( max 500 characters) "  :rows "5" :onkeyup "countChar(this, 500)" (cl-who:str description)))
		    (:div :class "form-group" :id "charcount")
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value username :placeholder "username"  :name "username" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value password :placeholder "password"  :name "password" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value salt :placeholder "salt"  :name "salt" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value full-name :placeholder "full-name"  :name "full-name" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value email :placeholder "email"  :name "email" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value phone :placeholder "phone"  :name "phone" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value designation :placeholder "designation"  :name "designation" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value department :placeholder "department"  :name "department" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value user-role :placeholder "user-role"  :name "user-role" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value can-create-order :placeholder "can-create-order"  :name "can-create-order" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value can-create-bom :placeholder "can-create-bom"  :name "can-create-bom" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value can-create-pr :placeholder "can-create-pr"  :name "can-create-pr" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value can-approve-pr :placeholder "can-approve-pr"  :name "can-approve-pr" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value can-approve-order :placeholder "can-approve-order"  :name "can-approve-order" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value can-manage-wallet :placeholder "can-manage-wallet"  :name "can-manage-wallet" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value can-view-invoices :placeholder "can-view-invoices"  :name "can-view-invoices" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value can-download-reports :placeholder "can-download-reports"  :name "can-download-reports" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value can-manage-users :placeholder "can-manage-users"  :name "can-manage-users" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value can-manage-users :placeholder "can-manage-users"  :name "can-manage-users" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value can-manage-company-profile :placeholder "can-manage-company-profile"  :name "can-manage-company-profile" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value order-approval-limit :placeholder "order-approval-limit"  :name "order-approval-limit" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value pr-approval-limit :placeholder "pr-approval-limit"  :name "pr-approval-limit" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value daily-order-limit :placeholder "daily-order-limit"  :name "daily-order-limit" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value monthly-order-limit :placeholder "monthly-order-limit"  :name "monthly-order-limit" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value allowed-vendors :placeholder "allowed-vendors"  :name "allowed-vendors" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value restricted-vendors :placeholder "restricted-vendors"  :name "restricted-vendors" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value allowed-categories :placeholder "allowed-categories"  :name "allowed-categories" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value is-active :placeholder "is-active"  :name "is-active" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value is-primary-user :placeholder "is-primary-user"  :name "is-primary-user" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value email-verified :placeholder "email-verified"  :name "email-verified" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value phone-verified :placeholder "phone-verified"  :name "phone-verified" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value password-reset-token :placeholder "password-reset-token"  :name "password-reset-token" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value password-reset-expiry :placeholder "password-reset-expiry"  :name "password-reset-expiry" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value password-reset-token :placeholder "last-password-change"  :name "last-password-change" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value force-password-change :placeholder "force-password-change"  :name "force-password-change" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value last-login-at :placeholder "last-login-at"  :name "last-login-at" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value last-login-ip :placeholder "last-login-ip"  :name "last-login-ip" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value failed-login-attempts :placeholder "failed-login-attempts"  :name "failed-login-attempts" ))
		    
		    (:div :class "form-group"
			  (:button :class "btn btn-lg btn-primary btn-block" :type "submit" "Submit"))))))))





(defun create-widgets-for-createCustomerUser (modelfunc)
  :description "This is a create widget function for CustomerUser entity"
  (funcall #'create-widgets-for-genericredirect modelfunc))




(defun create-widgets-for-searchCustomerUser (modelfunc)
  :description "This is a widget function for search CustomerUser entities"
  (multiple-value-bind (viewallmodel htmlview) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil) 
		       (:div :class "row"
			     (:div :class"col-xs-6"
				   (:button :type "button" :class "btn btn-primary" :data-toggle "modal" :data-target "#editCustomerUser-modal" "Add CustomerUser")
				   (modal-dialog "editCustomerUser-modal" "Add/Edit CustomerUser" (com-hhub-transaction-create-CustomerUser-dialog)))
			     (:div :class "col-xs-6" :align "right" 
				   (:span :class "badge" (cl-who:str (format nil "~A" (length viewallmodel))))))
		       (:hr)
		       (RenderListViewHTML htmlview viewallmodel))))))
      (list widget1))))



 
(defun display-CustomerUser-row (CustomerUser)
  :description "This function has HTML row code for CustomerUser entity row"
  (with-slots (customer-id username password salt full-name email phone designation department user-role can-create-order can-create-bom can-create-pr can-approve-pr can-approve-order can-manage-wallet can-view-invoices can-download-reports can-manage-users can-manage-company-profile order-approval-limit pr-approval-limit daily-order-limit monthly-order-limit allowed-vendors restricted-vendors allowed-categories is-active is-primary-user email-verified phone-verified password-reset-token password-reset-expiry last-password-change force-password-change last-login-at last-login-ip failed-login-attempts) CustomerUser 
    (cl-who:with-html-output (*standard-output* nil)
      (:td  :height "10px" (cl-who:str customer-id))
      (:td  :height "10px" (cl-who:str username))
      (:td  :height "10px" (cl-who:str password))
      (:td  :height "10px" (cl-who:str salt))
      (:td  :height "10px" (cl-who:str full-name))
      (:td  :height "10px" (cl-who:str email))
      (:td  :height "10px" (cl-who:str phone))
      (:td  :height "10px" (cl-who:str designation))
      (:td  :height "10px" (cl-who:str department))
      (:td  :height "10px" (cl-who:str user-role))
      (:td  :height "10px" (cl-who:str can-create-order))
      (:td  :height "10px" (cl-who:str can-create-bom))
      (:td  :height "10px" (cl-who:str can-create-pr))
      (:td  :height "10px" (cl-who:str can-approve-pr))
      (:td  :height "10px" (cl-who:str can-approve-order))
      (:td  :height "10px" (cl-who:str can-manage-wallet))
      (:td  :height "10px" (cl-who:str can-view-invoices))
      (:td  :height "10px" (cl-who:str can-download-reports))
      (:td  :height "10px" (cl-who:str can-manage-users))
      (:td  :height "10px" (cl-who:str can-manage-company-profile))
      (:td  :height "10px" (cl-who:str order-approval-limit))
      (:td  :height "10px" (cl-who:str pr-approval-limit))
      (:td  :height "10px" (cl-who:str daily-order-limit))
      (:td  :height "10px" (cl-who:str monthly-order-limit))
      (:td  :height "10px" (cl-who:str allowed-vendors))
      (:td  :height "10px" (cl-who:str restricted-vendors))
      (:td  :height "10px" (cl-who:str allowed-categories))
      (:td  :height "10px" (cl-who:str is-active))
      (:td  :height "10px" (cl-who:str is-primary-user))
      (:td  :height "10px" (cl-who:str email-verified))
      (:td  :height "10px" (cl-who:str phone-verified))
      (:td  :height "10px" (cl-who:str password-reset-token))
      (:td  :height "10px" (cl-who:str password-reset-expiry))
      (:td  :height "10px" (cl-who:str last-password-change))
      (:td  :height "10px" (cl-who:str force-password-change))
      (:td  :height "10px" (cl-who:str last-login-at))
      (:td  :height "10px" (cl-who:str last-login-ip))
      (:td  :height "10px" (cl-who:str failed-login-attempts))
      (:td  :height "10px" 
	    (:button :type "button" :class "btn btn-primary" :data-toggle "modal" :data-target (format nil "#editCustomerUser-modal~A" customer-id) (:i :class "fa-solid fa-pencil"))
	    (modal-dialog-v2 (format nil "editCustomerUser-modal~A" customer-id) (cl-who:str (format nil "Add/Edit CustomerUser " )) (com-hhub-transaction-create-CustomerUser-dialog CustomerUser))
	    (modal-dialog (format nil "editCustomerUser-modal~A" customer-id) "Add/Edit CustomerUser" (com-hhub-transaction-create-CustomerUser-dialog CustomerUser))))))


(defun com-hhub-transaction-update-CustomerUser-action ()
  :description "This is the MVC function to update action for CustomerUser entity"
  (with-cust-session-check ;; delete if not needed. 
  (with-vend-session-check ;; delete if not needed. 
  (with-cad-session-check ;; delete if not needed. 
  (with-opr-session-check ;; delete if not needed. 
    (let ((url (with-mvc-redirect-ui  #'create-model-for-updateCustomerUser #'create-widgets-for-updateCustomerUser)))
      (format nil "~A" url)))))))


(defun com-hhub-transaction-create-CustomerUser-action ()
  :description "This is a MVC function for create CustomerUser entity"
  (with-cust-session-check ;; delete if not needed. 
  (with-vend-session-check ;; delete if not needed. 
  (with-cad-session-check ;; delete if not needed. 
  (with-opr-session-check ;; delete if not needed. 
    (let ((url (with-mvc-redirect-ui  #'create-model-for-createCustomerUser #'create-widgets-for-createCustomerUser)))
      (format nil "~A" url)))))))









