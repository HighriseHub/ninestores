;;; nst-bl-CustomerUser.lisp
;;;
;;; Copyright (c) 2027 Nine Stores. All rights reserved.
;;;
;;; Distributed under the MIT License. See LICENSE file in the project root.

;; -*- mode: common-lisp; coding: utf-8 -*-
(in-package :nstores)

;; METHODS FOR ENTITY CREATE 
;; This file contains template code which will be used to generate for class methods.
;; DO NOT COMPILE THIS FILE USING CTRL + C CTRL + K (OR CTRL + CK)
;; DO NOT ADD THIS FILE TO COMPILE.LISP FOR MASS COMPILATION. 


(defmethod ProcessCreateRequest ((adapter CustomerUserAdapter) (requestmodel CustomerUserRequestModel))
  :description  "Adapter Service method to call the BusinessService Create method. Returns the created Warehouse object."
    ;; set the business service
  (setf (slot-value adapter 'businessservice) (find-class 'CustomerUserService))
  ;; call the parent ProcessCreate
  (call-next-method))


(defmethod init ((dbas CustomerUserDBService) (bo CustomerUser))
  :description "Set the DB object and domain object"
  (let* ((DBObj  (make-instance 'database-table-object-name-here)))
    ;; Set specific fields of the DB object if you need to. 
    ;; End set specific fields of the DB object. 
    (setf (dbobject dbas) DBObj)
    ;; Set the company context for the UPI payments DB service 
    (setcompany dbas (slot-value bo 'company))
    (call-next-method)))



(defmethod doCreate ((service CustomerUserService) (requestmodel CustomerUserRequestModel))
  (let* ((CustomerUserdbservice (make-instance 'CustomerUserDBService))
	 (vendor (vendor requestmodel))
	 (company (company requestmodel))
	 (customer (customer requestmodel))
	 (customer-id (customer-id requestmodel))
	 (username (username requestmodel))
	 (password (password requestmodel))
	 (salt (salt requestmodel))
	 (full-name (full-name requestmodel))
	 (email (email requestmodel))
	 (phone (phone requestmodel))
	 (designation (designation requestmodel))
	 (department (department requestmodel))
	 (user-role (user-role requestmodel))
	 (can-create-order (can-create-order requestmodel))
	 (can-create-bom (can-create-bom requestmodel))
	 (can-create-pr (can-create-pr requestmodel))
	 (can-approve-pr (can-approve-pr requestmodel))
	 (can-approve-order (can-approve-order requestmodel))
	 (can-manage-wallet (can-manage-wallet requestmodel))
	 (can-view-invoices (can-view-invoices requestmodel))
	 (can-download-reports (can-download-reports requestmodel))
	 (can-manage-users (can-manage-users requestmodel))
	 (can-manage-company-profile (can-manage-company-profile requestmodel))
	 (order-approval-limit (order-approval-limit requestmodel))
	 (pr-approval-limit (pr-approval-limit requestmodel))
	 (daily-order-limit (daily-order-limit requestmodel))
	 (monthly-order-limit (monthly-order-limit requestmodel))
	 (allowed-vendors (allowed-vendors requestmodel))
	 (restricted-vendors (restricted-vendors requestmodel))
	 (allowed-categories (allowed-categories requestmodel))
	 (is-active (is-active requestmodel))
	 (is-primary-user (is-primary-user requestmodel))
	 (email-verified (email-verified requestmodel))
	 (phone-verified (phone-verified requestmodel))
	 (password-reset-token (password-reset-token requestmodel))
	 (password-reset-expiry (password-reset-expiry requestmodel))
	 (last-password-change (last-password-change requestmodel))
	 (force-password-change (force-password-change requestmodel))
	 (last-login-at (last-login-at requestmodel))
	 (last-login-ip (last-login-ip requestmodel))
	 (failed-login-attempts (failed-login-attempts requestmodel))
	 (domainobj (createCustomerUserobject customer-id username password salt full-name email phone designation department user-role can-create-order can-create-bom can-create-pr can-approve-pr can-approve-order can-manage-wallet can-view-invoices can-download-reports can-manage-users can-manage-company-profile order-approval-limit pr-approval-limit daily-order-limit monthly-order-limit allowed-vendors restricted-vendors allowed-categories is-active is-primary-user email-verified phone-verified password-reset-token password-reset-expiry last-password-change force-password-change last-login-at last-login-ip failed-login-attempts)))
         ;; Initialize the DB Service
    (init CustomerUserdbservice domainobj)
    (copy-businessobject-to-dbobject CustomerUserdbservice)
    (db-save CustomerUserdbservice)
    ;; Return the newly created warehouse domain object
    domainobj))


(defun createCustomerUserobject (customer-id username password salt full-name email phone designation department user-role can-create-order can-create-bom can-create-pr can-approve-pr can-approve-order can-manage-wallet can-view-invoices can-download-reports can-manage-users can-manage-company-profile order-approval-limit pr-approval-limit daily-order-limit monthly-order-limit allowed-vendors restricted-vendors allowed-categories is-active is-primary-user email-verified phone-verified password-reset-token password-reset-expiry last-password-change force-password-change last-login-at last-login-ip failed-login-attempts vendor customer company)
  (let* ((domainobj  (make-instance 'CustomerUser 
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
				       :deleted-state "N"
				       :active-flag "Y"
				       :vendor vendor
				       :customer customer
				       :company company)))
    domainobj))

(defmethod Copy-BusinessObject-To-DBObject ((dbas CustomerUserDBService))
  :description "Syncs the dbobject and the domainobject"
  (let ((dbobj (slot-value dbas 'dbobject))
	(domainobj (slot-value dbas 'businessobject)))
    (setf (slot-value dbas 'dbobject) (copyCustomerUser-domaintodb domainobj dbobj))))

;; source = domain destination = db
(defun copyCustomerUser-domaintodb (source destination) 
  (let ((vendor (slot-value source 'vendor))
	(customer (slot-value source 'customer))
	(company (slot-value source 'company)))
    (with-slots (customer-id username password salt full-name email phone designation department user-role can-create-order can-create-bom can-create-pr can-approve-pr can-approve-order can-manage-wallet can-view-invoices can-download-reports can-manage-users can-manage-company-profile order-approval-limit pr-approval-limit daily-order-limit monthly-order-limit allowed-vendors restricted-vendors allowed-categories is-active is-primary-user email-verified phone-verified password-reset-token password-reset-expiry last-password-change force-password-change last-login-at last-login-ip failed-login-attempts customer-id vendor-id tenant-id) destination
      (setf vendor-id (slot-value vendor 'row-id))
      (setf tenant-id (slot-value company 'row-id))
      (setf customer-id (slot-value customer 'row-id))
      (setf customer-id (slot-value source 'customer-id))
      (setf username (slot-value source 'username))
      (setf password (slot-value source 'password))
      (setf salt (slot-value source 'salt))
      (setf full-name (slot-value source 'full-name))
      (setf email (slot-value source 'email))
      (setf phone (slot-value source 'phone))
      (setf designation (slot-value source 'designation))
      (setf department (slot-value source 'department))
      (setf user-role (slot-value source 'user-role))
      (setf can-create-order (slot-value source 'can-create-order))
      (setf can-create-bom (slot-value source 'can-create-bom))
      (setf can-create-pr (slot-value source 'can-create-pr))
      (setf can-approve-pr (slot-value source 'can-approve-pr))
      (setf can-approve-order (slot-value source 'can-approve-order))
      (setf can-manage-wallet (slot-value source 'can-manage-wallet))
      (setf can-view-invoices (slot-value source 'can-view-invoices))
      (setf can-download-reports (slot-value source 'can-download-reports))
      (setf can-manage-users (slot-value source 'can-manage-users))
      (setf can-manage-company-profile (slot-value source 'can-manage-company-profile))
      (setf order-approval-limit (slot-value source 'order-approval-limit))
      (setf pr-approval-limit (slot-value source 'pr-approval-limit))
      (setf daily-order-limit (slot-value source 'daily-order-limit))
      (setf monthly-order-limit (slot-value source 'monthly-order-limit))
      (setf allowed-vendors (slot-value source 'allowed-vendors))
      (setf restricted-vendors (slot-value source 'restricted-vendors))
      (setf allowed-categories (slot-value source 'allowed-categories))
      (setf is-active (slot-value source 'is-active))
      (setf is-primary-user (slot-value source 'is-primary-user))
      (setf email-verified (slot-value source 'email-verified))
      (setf phone-verified (slot-value source 'phone-verified))
      (setf password-reset-token (slot-value source 'password-reset-token))
      (setf password-reset-expiry (slot-value source 'password-reset-expiry))
      (setf last-password-change (slot-value source 'last-password-change))
      (setf force-password-change (slot-value source 'force-password-change))
      (setf last-login-at (slot-value source 'last-login-at))
      (setf last-login-ip (slot-value source 'last-login-ip))
      (setf failed-login-attempts (slot-value source 'failed-login-attempts))
      destination)))


;; PROCESS UPDATE REQUEST  
(defmethod ProcessUpdateRequest ((adapter CustomerUserAdapter) (requestmodel CustomerUserRequestModel))
  :description "Adapter service method to call the BusinessService Update method"
  (setf (slot-value adapter 'businessservice) (find-class 'CustomerUserService))
  ;; call the parent ProcessUpdate
  (call-next-method))

;; PROCESS READ ALL REQUEST.
(defmethod ProcessReadAllRequest ((adapter CustomerUserAdapter) (requestmodel CustomerUserRequestModel))
  :description "Adapter service method to read UPI Payments"
  (setf (slot-value adapter 'businessservice) (find-class 'CustomerUserService))
  (call-next-method))

(defmethod doreadall ((service CustomerUserService) (requestmodel CustomerUserRequestModel))
  (let* ((vend (vendor requestmodel))
	 (comp (company requestmodel))
	 (cust (customer requestmodel))
	 (domainobjlst (select-multiple-objects-func cust  vend comp)))
    ;; return back a list of domain objects 
    (mapcar (lambda (object)
	      (let ((domainobject (make-instance 'CustomerUser)))
		(copyCustomerUser-dbtodomain object domainobject))) domainobjlst)))



(defmethod CreateViewModel ((presenter CustomerUserPresenter) (responsemodel CustomerUserResponseModel))
  (let ((viewmodel (make-instance 'CustomerUserViewModel)))
    (with-slots (customer-id username password salt full-name email phone designation department user-role can-create-order can-create-bom can-create-pr can-approve-pr can-approve-order can-manage-wallet can-view-invoices can-download-reports can-manage-users can-manage-company-profile order-approval-limit pr-approval-limit daily-order-limit monthly-order-limit allowed-vendors restricted-vendors allowed-categories is-active is-primary-user email-verified phone-verified password-reset-token password-reset-expiry last-password-change force-password-change last-login-at last-login-ip failed-login-attempts vendor customer company created) responsemodel
      (setf (slot-value viewmodel 'vendor) vendor)
      (setf (slot-value viewmodel 'customer) customer)
      (setf (slot-value viewmodel 'customer-id) customer-id)
      (setf (slot-value viewmodel 'username) username)
      (setf (slot-value viewmodel 'password) password)
      (setf (slot-value viewmodel 'salt) salt)
      (setf (slot-value viewmodel 'full-name) full-name)
      (setf (slot-value viewmodel 'email) email)
      (setf (slot-value viewmodel 'phone) phone)
      (setf (slot-value viewmodel 'designation) designation)
      (setf (slot-value viewmodel 'department) department)
      (setf (slot-value viewmodel 'user-role) user-role)
      (setf (slot-value viewmodel 'can-create-order) can-create-order)
      (setf (slot-value viewmodel 'can-create-bom) can-create-bom)
      (setf (slot-value viewmodel 'can-create-pr) can-create-pr)
      (setf (slot-value viewmodel 'can-approve-pr) can-approve-pr)
      (setf (slot-value viewmodel 'can-approve-order) can-approve-order)
      (setf (slot-value viewmodel 'can-manage-wallet) can-manage-wallet)
      (setf (slot-value viewmodel 'can-view-invoices) can-view-invoices)
      (setf (slot-value viewmodel 'can-download-reports) can-download-reports)
      (setf (slot-value viewmodel 'can-manage-users) can-manage-users)
      (setf (slot-value viewmodel 'can-manage-company-profile) can-manage-company-profile)
      (setf (slot-value viewmodel 'order-approval-limit) order-approval-limit)
      (setf (slot-value viewmodel 'pr-approval-limit) pr-approval-limit)
      (setf (slot-value viewmodel 'daily-order-limit) daily-order-limit)
      (setf (slot-value viewmodel 'monthly-order-limit) monthly-order-limit)
      (setf (slot-value viewmodel 'allowed-vendors) allowed-vendors)
      (setf (slot-value viewmodel 'restricted-vendors) restricted-vendors)
      (setf (slot-value viewmodel 'allowed-categories) allowed-categories)
      (setf (slot-value viewmodel 'is-active) is-active)
      (setf (slot-value viewmodel 'is-primary-user) is-primary-user)
      (setf (slot-value viewmodel 'email-verified) email-verified)
      (setf (slot-value viewmodel 'phone-verified) phone-verified)
      (setf (slot-value viewmodel 'password-reset-token) password-reset-token)
      (setf (slot-value viewmodel 'password-reset-expiry) password-reset-expiry)
      (setf (slot-value viewmodel 'last-password-change) last-password-change)
      (setf (slot-value viewmodel 'force-password-change) force-password-change)
      (setf (slot-value viewmodel 'last-login-at) last-login-at)
      (setf (slot-value viewmodel 'last-login-ip) last-login-ip)
      (setf (slot-value viewmodel 'failed-login-attempts) failed-login-attempts)
      (setf (slot-value viewmodel 'company) company)
      (setf (slot-value viewmodel 'created) created)
      viewmodel))))
  

(defmethod ProcessResponse ((adapter CustomerUserAdapter) (busobj CustomerUser))
  (let ((responsemodel (make-instance 'CustomerUserResponseModel)))
    (createresponsemodel adapter busobj responsemodel)))

(defmethod ProcessResponseList ((adapter CustomerUserAdapter) CustomerUserlist)
  (mapcar (lambda (domainobj)
	    (let ((responsemodel (make-instance 'CustomerUserResponseModel)))
	      (createresponsemodel adapter domainobj responsemodel))) CustomerUserlist))

(defmethod CreateAllViewModel ((presenter CustomerUserPresenter) responsemodellist)
  (mapcar (lambda (responsemodel)
	    (createviewmodel presenter responsemodel)) responsemodellist))


(defmethod CreateResponseModel ((adapter CustomerUserAdapter) (source CustomerUser) (destination CustomerUserResponseModel))
  :description "source = CustomerUser destination = CustomerUserResponseModel"
  (with-slots (customer-id username password salt full-name email phone designation department user-role can-create-order can-create-bom can-create-pr can-approve-pr can-approve-order can-manage-wallet can-view-invoices can-download-reports can-manage-users can-manage-company-profile order-approval-limit pr-approval-limit daily-order-limit monthly-order-limit allowed-vendors restricted-vendors allowed-categories is-active is-primary-user email-verified phone-verified password-reset-token password-reset-expiry last-password-change force-password-change last-login-at last-login-ip failed-login-attempts vendor customer company created) destination  
    (setf customer-id (slot-value source 'customer-id))
    (setf username (slot-value source 'username))
    (setf password (slot-value source 'password))
    (setf salt (slot-value source 'salt))
    (setf full-name (slot-value source 'full-name))
    (setf email (slot-value source 'email))
    (setf phone (slot-value source 'phone))
    (setf designation (slot-value source 'designation))
    (setf department (slot-value source 'department))
    (setf user-role (slot-value source 'user-role))
    (setf can-create-order (slot-value source 'can-create-order))
    (setf can-create-bom (slot-value source 'can-create-bom))
    (setf can-create-pr (slot-value source 'can-create-pr))
    (setf can-approve-pr (slot-value source 'can-approve-pr))
    (setf can-approve-order (slot-value source 'can-approve-order))
    (setf can-manage-wallet (slot-value source 'can-manage-wallet))
    (setf can-view-invoices (slot-value source 'can-view-invoices))
    (setf can-download-reports (slot-value source 'can-download-reports))
    (setf can-manage-users (slot-value source 'can-manage-users))
    (setf can-manage-company-profile (slot-value source 'can-manage-company-profile))
    (setf order-approval-limit (slot-value source 'order-approval-limit))
    (setf pr-approval-limit (slot-value source 'pr-approval-limit))
    (setf daily-order-limit (slot-value source 'daily-order-limit))
    (setf monthly-order-limit (slot-value source 'monthly-order-limit))
    (setf allowed-vendors (slot-value source 'allowed-vendors))
    (setf restricted-vendors (slot-value source 'restricted-vendors))
    (setf allowed-categories (slot-value source 'allowed-categories))
    (setf is-active (slot-value source 'is-active))
    (setf is-primary-user (slot-value source 'is-primary-user))
    (setf email-verified (slot-value source 'email-verified))
    (setf phone-verified (slot-value source 'phone-verified))
    (setf password-reset-token (slot-value source 'password-reset-token))
    (setf password-reset-expiry (slot-value source 'password-reset-expiry))
    (setf last-password-change (slot-value source 'last-password-change))
    (setf force-password-change (slot-value source 'force-password-change))
    (setf last-login-at (slot-value source 'last-login-at))
    (setf last-login-ip (slot-value source 'last-login-ip))
    (setf failed-login-attempts (slot-value source 'failed-login-attempts))
    (setf (slot-value viewmodel 'vendor) vendor)
    (setf (slot-value viewmodel 'customer) customer)
    (setf company (slot-value source 'company))
    (setf (slot-value viewmodel 'created) created)
    destination))



(defmethod doupdate ((service CustomerUserService) (requestmodel CustomerUserRequestModel))
  (with-slots (customer-id username password salt full-name email phone designation department user-role can-create-order can-create-bom can-create-pr can-approve-pr can-approve-order can-manage-wallet can-view-invoices can-download-reports can-manage-users can-manage-company-profile order-approval-limit pr-approval-limit daily-order-limit monthly-order-limit allowed-vendors restricted-vendors allowed-categories is-active is-primary-user email-verified phone-verified password-reset-token password-reset-expiry last-password-change force-password-change last-login-at last-login-ip failed-login-attempts vendor customer company) requestmodel
  (let* ((CustomerUserdbservice (make-instance 'CustomerUserDBService))
	 (CustomerUserdbobj (select-dbobject-from-database cust vend comp))
	 (domainobj (make-instance 'CustomerUser)))
    ;; FIELD UPDATE CODE STARTS HERE 
    (when CustomerUserdbobj 
      (setf (slot-value CustomerUserdbobj 'customer-id) customer-id)
      (setf (slot-value CustomerUserdbobj 'username) username)
      (setf (slot-value CustomerUserdbobj 'password) password)
      (setf (slot-value CustomerUserdbobj 'salt) salt)
      (setf (slot-value CustomerUserdbobj 'full-name) full-name)
      (setf (slot-value CustomerUserdbobj 'email) email)
      (setf (slot-value CustomerUserdbobj 'phone) phone)
      (setf (slot-value CustomerUserdbobj 'designation) designation)
      (setf (slot-value CustomerUserdbobj 'department) department)
      (setf (slot-value CustomerUserdbobj 'user-role) user-role)
      (setf (slot-value CustomerUserdbobj 'can-create-order) can-create-order)
      (setf (slot-value CustomerUserdbobj 'can-create-bom) can-create-bom)
      (setf (slot-value CustomerUserdbobj 'can-create-pr) can-create-pr)
      (setf (slot-value CustomerUserdbobj 'can-approve-pr) can-approve-pr)
      (setf (slot-value CustomerUserdbobj 'can-approve-order) can-approve-order)
      (setf (slot-value CustomerUserdbobj 'can-manage-wallet) can-manage-wallet)
      (setf (slot-value CustomerUserdbobj 'can-view-invoices) can-view-invoices)
      (setf (slot-value CustomerUserdbobj 'can-download-reports) can-download-reports)
      (setf (slot-value CustomerUserdbobj 'can-manage-users) can-manage-users)
      (setf (slot-value CustomerUserdbobj 'can-manage-company-profile) can-manage-company-profile)
      (setf (slot-value CustomerUserdbobj 'order-approval-limit) order-approval-limit)
      (setf (slot-value CustomerUserdbobj 'pr-approval-limit) pr-approval-limit)
      (setf (slot-value CustomerUserdbobj 'daily-order-limit) daily-order-limit)
      (setf (slot-value CustomerUserdbobj 'monthly-order-limit) monthly-order-limit)
      (setf (slot-value CustomerUserdbobj 'allowed-vendors) allowed-vendors)
      (setf (slot-value CustomerUserdbobj 'restricted-vendors) restricted-vendors)
      (setf (slot-value CustomerUserdbobj 'allowed-categories) allowed-categories)
      (setf (slot-value CustomerUserdbobj 'is-active) is-active)
      (setf (slot-value CustomerUserdbobj 'is-primary-user) is-primary-user)
      (setf (slot-value CustomerUserdbobj 'email-verified) email-verified)
      (setf (slot-value CustomerUserdbobj 'phone-verified) phone-verified)
      (setf (slot-value CustomerUserdbobj 'password-reset-token) password-reset-token)
      (setf (slot-value CustomerUserdbobj 'password-reset-expiry) password-reset-expiry)
      (setf (slot-value CustomerUserdbobj 'last-password-change) last-password-change)
      (setf (slot-value CustomerUserdbobj 'force-password-change) force-password-change)
      (setf (slot-value CustomerUserdbobj 'last-login-at) last-login-at)
      (setf (slot-value CustomerUserdbobj 'last-login-ip) last-login-ip)
      (setf (slot-value CustomerUserdbobj 'failed-login-attempts) failed-login-attempts))
    

    (unless somefield
           (setf (slot-value CustomerUserdbobj 'customer-id) customer-id)
      (setf (slot-value CustomerUserdbobj 'username) username)
      (setf (slot-value CustomerUserdbobj 'password) password)
      (setf (slot-value CustomerUserdbobj 'salt) salt)
      (setf (slot-value CustomerUserdbobj 'full-name) full-name)
      (setf (slot-value CustomerUserdbobj 'email) email)
      (setf (slot-value CustomerUserdbobj 'phone) phone)
      (setf (slot-value CustomerUserdbobj 'designation) designation)
      (setf (slot-value CustomerUserdbobj 'department) department)
      (setf (slot-value CustomerUserdbobj 'user-role) user-role)
      (setf (slot-value CustomerUserdbobj 'can-create-order) can-create-order)
      (setf (slot-value CustomerUserdbobj 'can-create-bom) can-create-bom)
      (setf (slot-value CustomerUserdbobj 'can-create-pr) can-create-pr)
      (setf (slot-value CustomerUserdbobj 'can-approve-pr) can-approve-pr)
      (setf (slot-value CustomerUserdbobj 'can-approve-order) can-approve-order)
      (setf (slot-value CustomerUserdbobj 'can-manage-wallet) can-manage-wallet)
      (setf (slot-value CustomerUserdbobj 'can-view-invoices) can-view-invoices)
      (setf (slot-value CustomerUserdbobj 'can-download-reports) can-download-reports)
      (setf (slot-value CustomerUserdbobj 'can-manage-users) can-manage-users)
      (setf (slot-value CustomerUserdbobj 'can-manage-company-profile) can-manage-company-profile)
      (setf (slot-value CustomerUserdbobj 'order-approval-limit) order-approval-limit)
      (setf (slot-value CustomerUserdbobj 'pr-approval-limit) pr-approval-limit)
      (setf (slot-value CustomerUserdbobj 'daily-order-limit) daily-order-limit)
      (setf (slot-value CustomerUserdbobj 'monthly-order-limit) monthly-order-limit)
      (setf (slot-value CustomerUserdbobj 'allowed-vendors) allowed-vendors)
      (setf (slot-value CustomerUserdbobj 'restricted-vendors) restricted-vendors)
      (setf (slot-value CustomerUserdbobj 'allowed-categories) allowed-categories)
      (setf (slot-value CustomerUserdbobj 'is-active) is-active)
      (setf (slot-value CustomerUserdbobj 'is-primary-user) is-primary-user)
      (setf (slot-value CustomerUserdbobj 'email-verified) email-verified)
      (setf (slot-value CustomerUserdbobj 'phone-verified) phone-verified)
      (setf (slot-value CustomerUserdbobj 'password-reset-token) password-reset-token)
      (setf (slot-value CustomerUserdbobj 'password-reset-expiry) password-reset-expiry)
      (setf (slot-value CustomerUserdbobj 'last-password-change) last-password-change)
      (setf (slot-value CustomerUserdbobj 'force-password-change) force-password-change)
      (setf (slot-value CustomerUserdbobj 'last-login-at) last-login-at)
      (setf (slot-value CustomerUserdbobj 'last-login-ip) last-login-ip)
      (setf (slot-value CustomerUserdbobj 'failed-login-attempts) failed-login-attempts))
 
     ;;  FIELD UPDATE CODE ENDS HERE. 
    
    (setf (slot-value CustomerUserdbservice 'dbobject) CustomerUserdbobj)
    (setf (slot-value CustomerUserdbservice 'businessobject) domainobj)
    
    (setcompany CustomerUserdbservice company)
    (db-save CustomerUserdbservice)
    ;; Return the newly created UPI domain object
    (copyCustomerUser-dbtodomain CustomerUserdbobj domainobj)))


;; PROCESS THE READ REQUEST
(defmethod ProcessReadRequest ((adapter CustomerUserAdapter) (requestmodel CustomerUserRequestModel))
  :description "Adapter service method to read a single CustomerUser"
  (setf (slot-value adapter 'businessservice) (find-class 'CustomerUserService))
  (call-next-method))
  
(defmethod doread ((service CustomerUserService) (requestmodel CustomerUserRequestModel))
  (let* ((comp (company requestmodel))
	 (cust (customer requestmodel))
	 (vend (vendor requestmodel))
	 (dbCustomerUser-knowledge (with-db-call (select-CustomerUser vend cust comp)))
	 (CustomerUserobj (make-instance 'CustomerUser)))
    ;; return back a Vpaymentmethod  response model
    (setf (slot-value CustomerUserobj 'company) comp)
    (setf (bo-knowledge service) dbCustomerUser-knowledge)
    (when (eq (bo-knowledge-truth dbCustomerUser-knowledge) :T)
      (let ((dbCustomerUserobj (bo-knowledge-payload dbCustomerUser-knowledge)))
	(copyCustomerUser-dbtodomain dbCustomerUserobj CustomerUserobj)))
    CustomerUserobj))

(defun copyCustomerUser-dbtodomain (source destination)
  (let* ((comp (select-company-by-id (slot-value source 'tenant-id)))
	 (vend (select-vendor-by-id (slot-value source 'vendor-id)))
	 (cust (select-customer-by-id (slot-value source 'cust-id) comp)))

    (with-slots (customer-id username password salt full-name email phone designation department user-role can-create-order can-create-bom can-create-pr can-approve-pr can-approve-order can-manage-wallet can-view-invoices can-download-reports can-manage-users can-manage-company-profile order-approval-limit pr-approval-limit daily-order-limit monthly-order-limit allowed-vendors restricted-vendors allowed-categories is-active is-primary-user email-verified phone-verified password-reset-token password-reset-expiry last-password-change force-password-change last-login-at last-login-ip failed-login-attempts vendor customer company) destination
      (setf vendor vend)
      (setf customer cust)
      (setf company comp)
      (setf customer-id (slot-value source 'customer-id))
      (setf username (slot-value source 'username))
      (setf password (slot-value source 'password))
      (setf salt (slot-value source 'salt))
      (setf full-name (slot-value source 'full-name))
      (setf email (slot-value source 'email))
      (setf phone (slot-value source 'phone))
      (setf designation (slot-value source 'designation))
      (setf department (slot-value source 'department))
      (setf user-role (slot-value source 'user-role))
      (setf can-create-order (slot-value source 'can-create-order))
      (setf can-create-bom (slot-value source 'can-create-bom))
      (setf can-create-pr (slot-value source 'can-create-pr))
      (setf can-approve-pr (slot-value source 'can-approve-pr))
      (setf can-approve-order (slot-value source 'can-approve-order))
      (setf can-manage-wallet (slot-value source 'can-manage-wallet))
      (setf can-view-invoices (slot-value source 'can-view-invoices))
      (setf can-download-reports (slot-value source 'can-download-reports))
      (setf can-manage-users (slot-value source 'can-manage-users))
      (setf can-manage-company-profile (slot-value source 'can-manage-company-profile))
      (setf order-approval-limit (slot-value source 'order-approval-limit))
      (setf pr-approval-limit (slot-value source 'pr-approval-limit))
      (setf daily-order-limit (slot-value source 'daily-order-limit))
      (setf monthly-order-limit (slot-value source 'monthly-order-limit))
      (setf allowed-vendors (slot-value source 'allowed-vendors))
      (setf restricted-vendors (slot-value source 'restricted-vendors))
      (setf allowed-categories (slot-value source 'allowed-categories))
      (setf is-active (slot-value source 'is-active))
      (setf is-primary-user (slot-value source 'is-primary-user))
      (setf email-verified (slot-value source 'email-verified))
      (setf phone-verified (slot-value source 'phone-verified))
      (setf password-reset-token (slot-value source 'password-reset-token))
      (setf password-reset-expiry (slot-value source 'password-reset-expiry))
      (setf last-password-change (slot-value source 'last-password-change))
      (setf force-password-change (slot-value source 'force-password-change))
      (setf last-login-at (slot-value source 'last-login-at))
      (setf last-login-ip (slot-value source 'last-login-ip))
      (setf failed-login-attempts (slot-value source 'failed-login-attempts))
       destination)))

