;;; nst-bl-CustomerUserActivity.lisp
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


(defmethod ProcessCreateRequest ((adapter CustomerUserActivityAdapter) (requestmodel CustomerUserActivityRequestModel))
  :description  "Adapter Service method to call the BusinessService Create method. Returns the created Warehouse object."
    ;; set the business service
  (setf (slot-value adapter 'businessservice) (find-class 'CustomerUserActivityService))
  ;; call the parent ProcessCreate
  (call-next-method))


(defmethod init ((dbas CustomerUserActivityDBService) (bo CustomerUserActivity))
  :description "Set the DB object and domain object"
  (let* ((DBObj  (make-instance 'database-table-object-name-here)))
    ;; Set specific fields of the DB object if you need to. 
    ;; End set specific fields of the DB object. 
    (setf (dbobject dbas) DBObj)
    ;; Set the company context for the UPI payments DB service 
    (setcompany dbas (slot-value bo 'company))
    (call-next-method)))



(defmethod doCreate ((service CustomerUserActivityService) (requestmodel CustomerUserActivityRequestModel))
  (let* ((CustomerUserActivitydbservice (make-instance 'CustomerUserActivityDBService))
	 (vendor (vendor requestmodel))
	 (company (company requestmodel))
	 (customer (customer requestmodel))
	 (user-id (user-id requestmodel))
	 (customer-id (customer-id requestmodel))
	 (activity-type (activity-type requestmodel))
	 (activity-description (activity-description requestmodel))
	 (reference-id (reference-id requestmodel))
	 (ip-address (ip-address requestmodel))
	 (user-agent (user-agent requestmodel))
	 (created-at (created-at requestmodel))
	 (tenant-id (tenant-id requestmodel))
	 (%9% (%9% requestmodel))
	 (%10% (%10% requestmodel))
	 (%11% (%11% requestmodel))
	 (%12% (%12% requestmodel))
	 (%13% (%13% requestmodel))
	 (%14% (%14% requestmodel))
	 (%15% (%15% requestmodel))
	 (%16% (%16% requestmodel))
	 (%17% (%17% requestmodel))
	 (%18% (%18% requestmodel))
	 (%19% (%19% requestmodel))
	 (%20% (%20% requestmodel))
	 (%21% (%21% requestmodel))
	 (%22% (%22% requestmodel))
	 (%23% (%23% requestmodel))
	 (%24% (%24% requestmodel))
	 (%25% (%25% requestmodel))
	 (%26% (%26% requestmodel))
	 (%27% (%27% requestmodel))
	 (%28% (%28% requestmodel))
	 (%29% (%29% requestmodel))
	 (%30% (%30% requestmodel))
	 (%31% (%31% requestmodel))
	 (%32% (%32% requestmodel))
	 (%33% (%33% requestmodel))
	 (%34% (%34% requestmodel))
	 (%35% (%35% requestmodel))
	 (%36% (%36% requestmodel))
	 (%37% (%37% requestmodel))
	 (domainobj (createCustomerUserActivityobject user-id customer-id activity-type activity-description reference-id ip-address user-agent created-at tenant-id %9% %10% %11% %12% %13% %14% %15% %16% %17% %18% %19% %20% %21% %22% %23% %24% %25% %26% %27% %28% %29% %30% %31% %32% %33% %34% %35% %36% %37%)))
         ;; Initialize the DB Service
    (init CustomerUserActivitydbservice domainobj)
    (copy-businessobject-to-dbobject CustomerUserActivitydbservice)
    (db-save CustomerUserActivitydbservice)
    ;; Return the newly created warehouse domain object
    domainobj))


(defun createCustomerUserActivityobject (user-id customer-id activity-type activity-description reference-id ip-address user-agent created-at tenant-id %9% %10% %11% %12% %13% %14% %15% %16% %17% %18% %19% %20% %21% %22% %23% %24% %25% %26% %27% %28% %29% %30% %31% %32% %33% %34% %35% %36% %37% vendor customer company)
  (let* ((domainobj  (make-instance 'CustomerUserActivity 
				       :user-id user-id
				       :customer-id customer-id
				       :activity-type activity-type
				       :activity-description activity-description
				       :reference-id reference-id
				       :ip-address ip-address
				       :user-agent user-agent
				       :created-at created-at
				       :tenant-id tenant-id
				       :%9% %9%
				       :%10% %10% 
				       :%11% %11%
				       :%12% %12%
				       :%13% %13%
				       :%14% %14%
				       :%15% %15%
				       :%16% %16%
				       :%17% %17%
				       :%18% %18%
				       :%19% %19%
				       :%20% %20%
				       :%21% %21%
				       :%22% %22%
				       :%23% %23%
				       :%24% %24%
				       :%25% %25%
				       :%26% %26%
				       :%27% %27%
				       :%28% %28%
				       :%29% %29%
				       :%30% %30%
				       :%31% %31%
				       :%32% %32%
				       :%33% %33%
				       :%34% %34%
				       :%35% %35%
				       :%36% %36%
				       :%37% %37%
				       :deleted-state "N"
				       :active-flag "Y"
				       :vendor vendor
				       :customer customer
				       :company company)))
    domainobj))

(defmethod Copy-BusinessObject-To-DBObject ((dbas CustomerUserActivityDBService))
  :description "Syncs the dbobject and the domainobject"
  (let ((dbobj (slot-value dbas 'dbobject))
	(domainobj (slot-value dbas 'businessobject)))
    (setf (slot-value dbas 'dbobject) (copyCustomerUserActivity-domaintodb domainobj dbobj))))

;; source = domain destination = db
(defun copyCustomerUserActivity-domaintodb (source destination) 
  (let ((vendor (slot-value source 'vendor))
	(customer (slot-value source 'customer))
	(company (slot-value source 'company)))
    (with-slots (user-id customer-id activity-type activity-description reference-id ip-address user-agent created-at tenant-id %9% %10% %11% %12% %13% %14% %15% %16% %17% %18% %19% %20% %21% %22% %23% %24% %25% %26% %27% %28% %29% %30% %31% %32% %33% %34% %35% %36% %37% customer-id vendor-id tenant-id) destination
      (setf vendor-id (slot-value vendor 'row-id))
      (setf tenant-id (slot-value company 'row-id))
      (setf customer-id (slot-value customer 'row-id))
      (setf user-id (slot-value source 'user-id))
      (setf customer-id (slot-value source 'customer-id))
      (setf activity-type (slot-value source 'activity-type))
      (setf activity-description (slot-value source 'activity-description))
      (setf reference-id (slot-value source 'reference-id))
      (setf ip-address (slot-value source 'ip-address))
      (setf user-agent (slot-value source 'user-agent))
      (setf created-at (slot-value source 'created-at))
      (setf tenant-id (slot-value source 'tenant-id))
      (setf %9% (slot-value source '%9%))
      (setf %10% (slot-value source '%10%))
      (setf %11% (slot-value source '%11%))
      (setf %12% (slot-value source '%12%))
      (setf %13% (slot-value source '%13%))
      (setf %14% (slot-value source '%14%))
      (setf %15% (slot-value source '%15%))
      (setf %16% (slot-value source '%16%))
      (setf %17% (slot-value source '%17%))
      (setf %18% (slot-value source '%18%))
      (setf %19% (slot-value source '%19%))
      (setf %20% (slot-value source '%20%))
      (setf %21% (slot-value source '%21%))
      (setf %22% (slot-value source '%22%))
      (setf %23% (slot-value source '%23%))
      (setf %24% (slot-value source '%24%))
      (setf %25% (slot-value source '%25%))
      (setf %26% (slot-value source '%26%))
      (setf %27% (slot-value source '%27%))
      (setf %28% (slot-value source '%28%))
      (setf %29% (slot-value source '%29%))
      (setf %30% (slot-value source '%30%))
      (setf %31% (slot-value source '%31%))
      (setf %32% (slot-value source '%32%))
      (setf %33% (slot-value source '%33%))
      (setf %34% (slot-value source '%34%))
      (setf %35% (slot-value source '%35%))
      (setf %36% (slot-value source '%36%))
      (setf %37% (slot-value source '%37%))
      destination)))


;; PROCESS UPDATE REQUEST  
(defmethod ProcessUpdateRequest ((adapter CustomerUserActivityAdapter) (requestmodel CustomerUserActivityRequestModel))
  :description "Adapter service method to call the BusinessService Update method"
  (setf (slot-value adapter 'businessservice) (find-class 'CustomerUserActivityService))
  ;; call the parent ProcessUpdate
  (call-next-method))

;; PROCESS READ ALL REQUEST.
(defmethod ProcessReadAllRequest ((adapter CustomerUserActivityAdapter) (requestmodel CustomerUserActivityRequestModel))
  :description "Adapter service method to read UPI Payments"
  (setf (slot-value adapter 'businessservice) (find-class 'CustomerUserActivityService))
  (call-next-method))

(defmethod doreadall ((service CustomerUserActivityService) (requestmodel CustomerUserActivityRequestModel))
  (let* ((vend (vendor requestmodel))
	 (comp (company requestmodel))
	 (cust (customer requestmodel))
	 (domainobjlst (select-multiple-objects-func cust  vend comp)))
    ;; return back a list of domain objects 
    (mapcar (lambda (object)
	      (let ((domainobject (make-instance 'CustomerUserActivity)))
		(copyCustomerUserActivity-dbtodomain object domainobject))) domainobjlst)))



(defmethod CreateViewModel ((presenter CustomerUserActivityPresenter) (responsemodel CustomerUserActivityResponseModel))
  (let ((viewmodel (make-instance 'CustomerUserActivityViewModel)))
    (with-slots (user-id customer-id activity-type activity-description reference-id ip-address user-agent created-at tenant-id %9% %10% %11% %12% %13% %14% %15% %16% %17% %18% %19% %20% %21% %22% %23% %24% %25% %26% %27% %28% %29% %30% %31% %32% %33% %34% %35% %36% %37% vendor customer company created) responsemodel
      (setf (slot-value viewmodel 'vendor) vendor)
      (setf (slot-value viewmodel 'customer) customer)
      (setf (slot-value viewmodel 'user-id) user-id)
      (setf (slot-value viewmodel 'customer-id) customer-id)
      (setf (slot-value viewmodel 'activity-type) activity-type)
      (setf (slot-value viewmodel 'activity-description) activity-description)
      (setf (slot-value viewmodel 'reference-id) reference-id)
      (setf (slot-value viewmodel 'ip-address) ip-address)
      (setf (slot-value viewmodel 'user-agent) user-agent)
      (setf (slot-value viewmodel 'created-at) created-at)
      (setf (slot-value viewmodel 'tenant-id) tenant-id)
      (setf (slot-value viewmodel '%9%) %9%)
      (setf (slot-value viewmodel '%10%) %10%)
      (setf (slot-value viewmodel '%11%) %11%)
      (setf (slot-value viewmodel '%12%) %12%)
      (setf (slot-value viewmodel '%13%) %13%)
      (setf (slot-value viewmodel '%14%) %14%)
      (setf (slot-value viewmodel '%15%) %15%)
      (setf (slot-value viewmodel '%16%) %16%)
      (setf (slot-value viewmodel '%17%) %17%)
      (setf (slot-value viewmodel '%18%) %18%)
      (setf (slot-value viewmodel '%19%) %19%)
      (setf (slot-value viewmodel '%20%) %20%)
      (setf (slot-value viewmodel '%21%) %21%)
      (setf (slot-value viewmodel '%22%) %22%)
      (setf (slot-value viewmodel '%23%) %23%)
      (setf (slot-value viewmodel '%24%) %24%)
      (setf (slot-value viewmodel '%25%) %25%)
      (setf (slot-value viewmodel '%26%) %26%)
      (setf (slot-value viewmodel '%27%) %27%)
      (setf (slot-value viewmodel '%28%) %28%)
      (setf (slot-value viewmodel '%29%) %29%)
      (setf (slot-value viewmodel '%30%) %30%)
      (setf (slot-value viewmodel '%31%) %31%)
      (setf (slot-value viewmodel '%32%) %32%)
      (setf (slot-value viewmodel '%33%) %33%)
      (setf (slot-value viewmodel '%34%) %34%)
      (setf (slot-value viewmodel '%35%) %35%)
      (setf (slot-value viewmodel '%36%) %36%)
      (setf (slot-value viewmodel '%37%) %37%)
      (setf (slot-value viewmodel 'company) company)
      (setf (slot-value viewmodel 'created) created)
      viewmodel))))
  

(defmethod ProcessResponse ((adapter CustomerUserActivityAdapter) (busobj CustomerUserActivity))
  (let ((responsemodel (make-instance 'CustomerUserActivityResponseModel)))
    (createresponsemodel adapter busobj responsemodel)))

(defmethod ProcessResponseList ((adapter CustomerUserActivityAdapter) CustomerUserActivitylist)
  (mapcar (lambda (domainobj)
	    (let ((responsemodel (make-instance 'CustomerUserActivityResponseModel)))
	      (createresponsemodel adapter domainobj responsemodel))) CustomerUserActivitylist))

(defmethod CreateAllViewModel ((presenter CustomerUserActivityPresenter) responsemodellist)
  (mapcar (lambda (responsemodel)
	    (createviewmodel presenter responsemodel)) responsemodellist))


(defmethod CreateResponseModel ((adapter CustomerUserActivityAdapter) (source CustomerUserActivity) (destination CustomerUserActivityResponseModel))
  :description "source = CustomerUserActivity destination = CustomerUserActivityResponseModel"
  (with-slots (user-id customer-id activity-type activity-description reference-id ip-address user-agent created-at tenant-id %9% %10% %11% %12% %13% %14% %15% %16% %17% %18% %19% %20% %21% %22% %23% %24% %25% %26% %27% %28% %29% %30% %31% %32% %33% %34% %35% %36% %37% vendor customer company created) destination  
    (setf user-id (slot-value source 'user-id))
    (setf customer-id (slot-value source 'customer-id))
    (setf activity-type (slot-value source 'activity-type))
    (setf activity-description (slot-value source 'activity-description))
    (setf reference-id (slot-value source 'reference-id))
    (setf ip-address (slot-value source 'ip-address))
    (setf user-agent (slot-value source 'user-agent))
    (setf created-at (slot-value source 'created-at))
    (setf tenant-id (slot-value source 'tenant-id))
    (setf %9% (slot-value source '%9%))
    (setf %10% (slot-value source '%10%))
    (setf %11% (slot-value source '%11%))
    (setf %12% (slot-value source '%12%))
    (setf %13% (slot-value source '%13%))
    (setf %14% (slot-value source '%14%))
    (setf %15% (slot-value source '%15%))
    (setf %16% (slot-value source '%16%))
    (setf %17% (slot-value source '%17%))
    (setf %18% (slot-value source '%18%))
    (setf %19% (slot-value source '%19%))
    (setf %20% (slot-value source '%20%))
    (setf %21% (slot-value source '%21%))
    (setf %22% (slot-value source '%22%))
    (setf %23% (slot-value source '%23%))
    (setf %24% (slot-value source '%24%))
    (setf %25% (slot-value source '%25%))
    (setf %26% (slot-value source '%26%))
    (setf %27% (slot-value source '%27%))
    (setf %28% (slot-value source '%28%))
    (setf %29% (slot-value source '%29%))
    (setf %30% (slot-value source '%30%))
    (setf %31% (slot-value source '%31%))
    (setf %32% (slot-value source '%32%))
    (setf %33% (slot-value source '%33%))
    (setf %34% (slot-value source '%34%))
    (setf %35% (slot-value source '%35%))
    (setf %36% (slot-value source '%36%))
    (setf %37% (slot-value source '%37%))
    (setf (slot-value viewmodel 'vendor) vendor)
    (setf (slot-value viewmodel 'customer) customer)
    (setf company (slot-value source 'company))
    (setf (slot-value viewmodel 'created) created)
    destination))



(defmethod doupdate ((service CustomerUserActivityService) (requestmodel CustomerUserActivityRequestModel))
  (with-slots (user-id customer-id activity-type activity-description reference-id ip-address user-agent created-at tenant-id %9% %10% %11% %12% %13% %14% %15% %16% %17% %18% %19% %20% %21% %22% %23% %24% %25% %26% %27% %28% %29% %30% %31% %32% %33% %34% %35% %36% %37% vendor customer company) requestmodel
  (let* ((CustomerUserActivitydbservice (make-instance 'CustomerUserActivityDBService))
	 (CustomerUserActivitydbobj (select-dbobject-from-database cust vend comp))
	 (domainobj (make-instance 'CustomerUserActivity)))
    ;; FIELD UPDATE CODE STARTS HERE 
    (when CustomerUserActivitydbobj 
      (setf (slot-value CustomerUserActivitydbobj 'user-id) user-id)
      (setf (slot-value CustomerUserActivitydbobj 'customer-id) customer-id)
      (setf (slot-value CustomerUserActivitydbobj 'activity-type) activity-type)
      (setf (slot-value CustomerUserActivitydbobj 'activity-description) activity-description)
      (setf (slot-value CustomerUserActivitydbobj 'reference-id) reference-id)
      (setf (slot-value CustomerUserActivitydbobj 'ip-address) ip-address)
      (setf (slot-value CustomerUserActivitydbobj 'user-agent) user-agent)
      (setf (slot-value CustomerUserActivitydbobj 'created-at) created-at)
      (setf (slot-value CustomerUserActivitydbobj 'tenant-id) tenant-id)
      (setf (slot-value CustomerUserActivitydbobj '%9%) %9%)
      (setf (slot-value CustomerUserActivitydbobj '%10%) %10%)
      (setf (slot-value CustomerUserActivitydbobj '%11%) %11%)
      (setf (slot-value CustomerUserActivitydbobj '%12%) %12%)
      (setf (slot-value CustomerUserActivitydbobj '%13%) %13%)
      (setf (slot-value CustomerUserActivitydbobj '%14%) %14%)
      (setf (slot-value CustomerUserActivitydbobj '%15%) %15%)
      (setf (slot-value CustomerUserActivitydbobj '%16%) %16%)
      (setf (slot-value CustomerUserActivitydbobj '%17%) %17%)
      (setf (slot-value CustomerUserActivitydbobj '%18%) %18%)
      (setf (slot-value CustomerUserActivitydbobj '%19%) %19%)
      (setf (slot-value CustomerUserActivitydbobj '%20%) %20%)
      (setf (slot-value CustomerUserActivitydbobj '%21%) %21%)
      (setf (slot-value CustomerUserActivitydbobj '%22%) %22%)
      (setf (slot-value CustomerUserActivitydbobj '%23%) %23%)
      (setf (slot-value CustomerUserActivitydbobj '%24%) %24%)
      (setf (slot-value CustomerUserActivitydbobj '%25%) %25%)
      (setf (slot-value CustomerUserActivitydbobj '%26%) %26%)
      (setf (slot-value CustomerUserActivitydbobj '%27%) %27%)
      (setf (slot-value CustomerUserActivitydbobj '%28%) %28%)
      (setf (slot-value CustomerUserActivitydbobj '%29%) %29%)
      (setf (slot-value CustomerUserActivitydbobj '%30%) %30%)
      (setf (slot-value CustomerUserActivitydbobj '%31%) %31%)
      (setf (slot-value CustomerUserActivitydbobj '%32%) %32%)
      (setf (slot-value CustomerUserActivitydbobj '%33%) %33%)
      (setf (slot-value CustomerUserActivitydbobj '%34%) %34%)
      (setf (slot-value CustomerUserActivitydbobj '%35%) %35%)
      (setf (slot-value CustomerUserActivitydbobj '%36%) %36%)
      (setf (slot-value CustomerUserActivitydbobj '%37%) %37%))
    

    (unless somefield
           (setf (slot-value CustomerUserActivitydbobj 'user-id) user-id)
      (setf (slot-value CustomerUserActivitydbobj 'customer-id) customer-id)
      (setf (slot-value CustomerUserActivitydbobj 'activity-type) activity-type)
      (setf (slot-value CustomerUserActivitydbobj 'activity-description) activity-description)
      (setf (slot-value CustomerUserActivitydbobj 'reference-id) reference-id)
      (setf (slot-value CustomerUserActivitydbobj 'ip-address) ip-address)
      (setf (slot-value CustomerUserActivitydbobj 'user-agent) user-agent)
      (setf (slot-value CustomerUserActivitydbobj 'created-at) created-at)
      (setf (slot-value CustomerUserActivitydbobj 'tenant-id) tenant-id)
      (setf (slot-value CustomerUserActivitydbobj '%9%) %9%)
      (setf (slot-value CustomerUserActivitydbobj '%10%) %10%)
      (setf (slot-value CustomerUserActivitydbobj '%11%) %11%)
      (setf (slot-value CustomerUserActivitydbobj '%12%) %12%)
      (setf (slot-value CustomerUserActivitydbobj '%13%) %13%)
      (setf (slot-value CustomerUserActivitydbobj '%14%) %14%)
      (setf (slot-value CustomerUserActivitydbobj '%15%) %15%)
      (setf (slot-value CustomerUserActivitydbobj '%16%) %16%)
      (setf (slot-value CustomerUserActivitydbobj '%17%) %17%)
      (setf (slot-value CustomerUserActivitydbobj '%18%) %18%)
      (setf (slot-value CustomerUserActivitydbobj '%19%) %19%)
      (setf (slot-value CustomerUserActivitydbobj '%20%) %20%)
      (setf (slot-value CustomerUserActivitydbobj '%21%) %21%)
      (setf (slot-value CustomerUserActivitydbobj '%22%) %22%)
      (setf (slot-value CustomerUserActivitydbobj '%23%) %23%)
      (setf (slot-value CustomerUserActivitydbobj '%24%) %24%)
      (setf (slot-value CustomerUserActivitydbobj '%25%) %25%)
      (setf (slot-value CustomerUserActivitydbobj '%26%) %26%)
      (setf (slot-value CustomerUserActivitydbobj '%27%) %27%)
      (setf (slot-value CustomerUserActivitydbobj '%28%) %28%)
      (setf (slot-value CustomerUserActivitydbobj '%29%) %29%)
      (setf (slot-value CustomerUserActivitydbobj '%30%) %30%)
      (setf (slot-value CustomerUserActivitydbobj '%31%) %31%)
      (setf (slot-value CustomerUserActivitydbobj '%32%) %32%)
      (setf (slot-value CustomerUserActivitydbobj '%33%) %33%)
      (setf (slot-value CustomerUserActivitydbobj '%34%) %34%)
      (setf (slot-value CustomerUserActivitydbobj '%35%) %35%)
      (setf (slot-value CustomerUserActivitydbobj '%36%) %36%)
      (setf (slot-value CustomerUserActivitydbobj '%37%) %37%))
 
     ;;  FIELD UPDATE CODE ENDS HERE. 
    
    (setf (slot-value CustomerUserActivitydbservice 'dbobject) CustomerUserActivitydbobj)
    (setf (slot-value CustomerUserActivitydbservice 'businessobject) domainobj)
    
    (setcompany CustomerUserActivitydbservice company)
    (db-save CustomerUserActivitydbservice)
    ;; Return the newly created UPI domain object
    (copyCustomerUserActivity-dbtodomain CustomerUserActivitydbobj domainobj)))


;; PROCESS THE READ REQUEST
(defmethod ProcessReadRequest ((adapter CustomerUserActivityAdapter) (requestmodel CustomerUserActivityRequestModel))
  :description "Adapter service method to read a single CustomerUserActivity"
  (setf (slot-value adapter 'businessservice) (find-class 'CustomerUserActivityService))
  (call-next-method))
  
(defmethod doread ((service CustomerUserActivityService) (requestmodel CustomerUserActivityRequestModel))
  (let* ((comp (company requestmodel))
	 (cust (customer requestmodel))
	 (vend (vendor requestmodel))
	 (dbCustomerUserActivity-knowledge (with-db-call (select-CustomerUserActivity vend cust comp)))
	 (CustomerUserActivityobj (make-instance 'CustomerUserActivity)))
    ;; return back a Vpaymentmethod  response model
    (setf (slot-value CustomerUserActivityobj 'company) comp)
    (setf (bo-knowledge service) dbCustomerUserActivity-knowledge)
    (when (eq (bo-knowledge-truth dbCustomerUserActivity-knowledge) :T)
      (let ((dbCustomerUserActivityobj (bo-knowledge-payload dbCustomerUserActivity-knowledge)))
	(copyCustomerUserActivity-dbtodomain dbCustomerUserActivityobj CustomerUserActivityobj)))
    CustomerUserActivityobj))

(defun copyCustomerUserActivity-dbtodomain (source destination)
  (let* ((comp (select-company-by-id (slot-value source 'tenant-id)))
	 (vend (select-vendor-by-id (slot-value source 'vendor-id)))
	 (cust (select-customer-by-id (slot-value source 'cust-id) comp)))

    (with-slots (user-id customer-id activity-type activity-description reference-id ip-address user-agent created-at tenant-id %9% %10% %11% %12% %13% %14% %15% %16% %17% %18% %19% %20% %21% %22% %23% %24% %25% %26% %27% %28% %29% %30% %31% %32% %33% %34% %35% %36% %37% vendor customer company) destination
      (setf vendor vend)
      (setf customer cust)
      (setf company comp)
      (setf user-id (slot-value source 'user-id))
      (setf customer-id (slot-value source 'customer-id))
      (setf activity-type (slot-value source 'activity-type))
      (setf activity-description (slot-value source 'activity-description))
      (setf reference-id (slot-value source 'reference-id))
      (setf ip-address (slot-value source 'ip-address))
      (setf user-agent (slot-value source 'user-agent))
      (setf created-at (slot-value source 'created-at))
      (setf tenant-id (slot-value source 'tenant-id))
      (setf %9% (slot-value source '%9%))
      (setf %10% (slot-value source '%10%))
      (setf %11% (slot-value source '%11%))
      (setf %12% (slot-value source '%12%))
      (setf %13% (slot-value source '%13%))
      (setf %14% (slot-value source '%14%))
      (setf %15% (slot-value source '%15%))
      (setf %16% (slot-value source '%16%))
      (setf %17% (slot-value source '%17%))
      (setf %18% (slot-value source '%18%))
      (setf %19% (slot-value source '%19%))
      (setf %20% (slot-value source '%20%))
      (setf %21% (slot-value source '%21%))
      (setf %22% (slot-value source '%22%))
      (setf %23% (slot-value source '%23%))
      (setf %24% (slot-value source '%24%))
      (setf %25% (slot-value source '%25%))
      (setf %26% (slot-value source '%26%))
      (setf %27% (slot-value source '%27%))
      (setf %28% (slot-value source '%28%))
      (setf %29% (slot-value source '%29%))
      (setf %30% (slot-value source '%30%))
      (setf %31% (slot-value source '%31%))
      (setf %32% (slot-value source '%32%))
      (setf %33% (slot-value source '%33%))
      (setf %34% (slot-value source '%34%))
      (setf %35% (slot-value source '%35%))
      (setf %36% (slot-value source '%36%))
      (setf %37% (slot-value source '%37%))
       destination)))

