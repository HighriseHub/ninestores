;;; nst-ui-CustomerUserActivity.lisp
;;;
;;; Copyright (c) 2027 Nine Stores. All rights reserved.
;;;
;;; Distributed under the MIT License. See LICENSE file in the project root.

;; -*- mode: common-lisp; coding: utf-8 -*
(in-package :nstores)

(defun CustomerUserActivity-search-html ()
  :description "This will create a html search box widget"
  (cl-who:with-html-output (*standard-output* nil)
    (:div :class "row"
	  (:div :id "custom-search-input"
		(:div :class "input-group col-xs-12 col-sm-6 col-md-6 col-lg-6"
		      (with-html-search-form "idsyssearchCustomerUserActivity" "syssearchCustomerUserActivity" "idCustomerUserActivitylivesearch" "CustomerUserActivitylivesearch" "searchCustomerUserActivityaction" "onkeyupsearchform1event();" "Search for an CustomerUserActivity"
			(submitsearchform1event-js "#idCustomerUserActivitylivesearch" "#CustomerUserActivitylivesearchresult")))))))

(defun com-hhub-transaction-show-CustomerUserActivity-page ()
  :description "This is a show list page for all the CustomerUserActivity entities"
  (with-cust-session-check ;; delete if not needed. 
  (with-vend-session-check ;; delete if not needed. 
  (with-cad-session-check ;; delete if not needed. 
  (with-opr-session-check ;; delete if not needed. 
    (with-mvc-ui-page "CustomerUserActivity" #'create-model-for-showCustomerUserActivity #'create-widgets-for-showCustomerUserActivity :role :superadmin :customer :vendor :compadmin)))))) ;; keep only one role, delete reset. 

(defun create-model-for-showCustomerUserActivity ()
  :description "This is a model function which will create a model to show CustomerUserActivity entities"
  (let* ((company (get-login-company))
	 (username (get-login-user-name))
	 (presenterobj (make-instance 'CustomerUserActivityPresenter))
	 (requestmodelobj (make-instance 'CustomerUserActivityRequestModel
					 :company company))
	 (adapterobj (make-instance 'CustomerUserActivityAdapter))
	 (objlst (processreadallrequest adapterobj requestmodelobj))
	 (responsemodellist (processresponselist adapterobj objlst))
	 (viewallmodel (CreateAllViewModel presenterobj responsemodellist))
	 (htmlview (make-instance 'CustomerUserActivityHTMLView))
	 (params nil))

    (setf params (acons "username" (get-login-user-name) params))
    (setf params (acons "rolename" (get-login-user-role-name) params))
    (setf params (acons "uri" (hunchentoot:request-uri*)  params))
    (with-hhub-transaction "com-hhub-transaction-CustomerUserActivity-page" params 
      (function (lambda ()
	(values viewallmodel htmlview username))))))

(defun create-widgets-for-showCustomerUserActivity (modelfunc)
 :description "This is the view/widget function for show CustomerUserActivity entities" 
  (multiple-value-bind (viewallmodel htmlview) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil)
		       (CustomerUserActivity-search-html)
			 (:hr)))))
	  (widget2 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil) 
		       (with-html-div-row
			 (:h4 "Showing records for CustomerUserActivity."))
		       (:div :id "CustomerUserActivitylivesearchresult" 
			     (:div :class "row"
				   (:div :class"col-xs-6"
					 (:a :href "/hhub/addCustomerUserActivity" (:i :class "fa-solid fa-plus") "&nbsp;&nbsp;Create CustomerUserActivity"))
				   (:div :class "col-xs-6" :align "right" 
					 (:span :class "badge" (cl-who:str (format nil "~A" (length viewallmodel))))))
			     (:hr)
			     (cl-who:str (RenderListViewHTML htmlview viewallmodel)))))))
	  (widget3 (function (lambda ()
		     (submitformevent-js "#CustomerUserActivitylivesearchresult")))))
      (list widget1 widget2 widget3))))

(defun create-widgets-for-updateCustomerUserActivity (modelfunc)
:description "This is a widgets function for update CustomerUserActivity entity"      
  (funcall #'create-widgets-for-genericredirect modelfunc))






(defmethod RenderListViewHTML ((htmlview CustomerUserActivityHTMLView) viewmodellist)
  :description "This is a HTML View rendering function for CustomerUserActivity entities, which will display each CustomerUserActivity entity in a row"
  (when viewmodellist
    (display-as-table (list "user-id" "customer-id" "activity-type" "activity-description" "reference-id" "ip-address" "user-agent" "created-at" "tenant-id" "%9%" "%10%" "%11%" "%12%" "%13%" "%14%" "%15%" "%16%" "%17%" "%18%" "%19%" "%20%" "%21%" "%22%" "%23%" "%24%" "%25%" "%26%" "%27%" "%28%" "%29%" "%30%" "%31%" "%32%" "%33%" "%34%" "%35%" "%36%" "%37%") viewmodellist 'display-CustomerUserActivity-row)))

(defun create-model-for-searchCustomerUserActivity ()
  :description "This is a model function for search CustomerUserActivity entities/entity" 
  (let* ((search-clause (hunchentoot:parameter "CustomerUserActivitylivesearch"))
	 (company (get-login-company))
	 (presenterobj (make-instance 'CustomerUserActivityPresenter))
	 (requestmodelobj (make-instance 'CustomerUserActivitySearchRequestModel
						 :field1 search-clause
						 :company company))
	 (adapterobj (make-instance 'CustomerUserActivityAdapter))
	 (domainobjlst (processreadallrequest adapterobj requestmodelobj))
	 (responsemodellist (processresponselist adapterobj domainobjlst))
	 (viewallmodel (CreateAllViewModel presenterobj responsemodellist))
	 (htmlview (make-instance 'CustomerUserActivityHTMLView))
	 (params nil))

    (setf params (acons "username" (get-login-user-name) params))
    (setf params (acons "rolename" (get-login-user-role-name) params))
    (setf params (acons "uri" (hunchentoot:request-uri*)  params))
    (with-hhub-transaction "com-hhub-transaction-search-CustomerUserActivity-action" params 
      (function (lambda ()
	(values viewallmodel htmlview))))))



(defun com-hhub-transaction-search-CustomerUserActivity-action ()
  :description "This is a MVC function to search action for CustomerUserActivity entities/entity" 
  (let* ((modelfunc (funcall #'create-model-for-searchCustomerUserActivity))
	 (widgets (funcall #'create-widgets-for-searchCustomerUserActivity modelfunc)))
    (cl-who:with-html-output-to-string (*standard-output* nil :prologue t :indent t)
      (loop for widget in widgets do
	(cl-who:str (funcall widget))))))

(defun create-model-for-updateCustomerUserActivity ()
  :description "This is a model function for update CustomerUserActivity entity"
  (let* ((user-id (hunchentoot:parameter "user-id"))
	 (customer-id (hunchentoot:parameter "customer-id"))
	 (activity-type (hunchentoot:parameter "activity-type"))
	 (activity-description (hunchentoot:parameter "activity-description"))
	 (reference-id (hunchentoot:parameter "reference-id"))
	 (ip-address (hunchentoot:parameter "ip-address"))
	 (user-agent (hunchentoot:parameter "user-agent"))
	 (created-at (hunchentoot:parameter "created-at"))
	 (tenant-id (hunchentoot:parameter "tenant-id"))
	 (%9% (hunchentoot:parameter "%9%"))
	 (%10% (hunchentoot:parameter "%10%"))
	 (%11% (hunchentoot:parameter "%11%"))
	 (%12% (hunchentoot:parameter "%12%"))
	 (%13% (hunchentoot:parameter "%13%"))
	 (%14% (hunchentoot:parameter "%14%"))
	 (%15% (hunchentoot:parameter "%15%"))
	 (%16% (hunchentoot:parameter "%16%"))
	 (%17% (hunchentoot:parameter "%17%"))
	 (%18% (hunchentoot:parameter "%18%"))
	 (%19% (hunchentoot:parameter "%19%"))
	 (%20% (hunchentoot:parameter "%20%"))
	 (%21% (hunchentoot:parameter "%21%"))
	 (%22% (hunchentoot:parameter "%22%"))
	 (%23% (hunchentoot:parameter "%23%"))
	 (%24% (hunchentoot:parameter "%24%"))
	 (%25% (hunchentoot:parameter "%25%"))
	 (%26% (hunchentoot:parameter "%26%"))
	 (%27% (hunchentoot:parameter "%27%"))
	 (%28% (hunchentoot:parameter "%28%"))
	 (%29% (hunchentoot:parameter "%29%"))
	 (%30% (hunchentoot:parameter "%30%"))
	 (%31% (hunchentoot:parameter "%31%"))
	 (%32% (hunchentoot:parameter "%32%"))
	 (%33% (hunchentoot:parameter "%33%"))
	 (%34% (hunchentoot:parameter "%34%"))
	 (%35% (hunchentoot:parameter "%35%"))
	 (%36% (hunchentoot:parameter "%36%"))
	 (%37% (hunchentoot:parameter "%37%"))
	 (floatfield1 (float (with-input-from-string (in (hunchentoot:parameter "floatfield1"))
		   (read in))))
	 (company (get-login-company)) ;; or get ABAC subject specific login company function. 
	 (requestmodel (make-instance 'CustomerUserActivityRequestModel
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
					 :company company))
	 (adapterobj (make-instance 'CustomerUserActivityAdapter))
	 (redirectlocation  "/hhub/CustomerUserActivity")
	 (params nil))
    (setf params (acons "username" (get-login-user-name) params))
    (setf params (acons "rolename" (get-login-user-role-name) params))
    (setf params (acons "uri" (hunchentoot:request-uri*)  params))
    (with-hhub-transaction "com-hhub-transaction-update-CustomerUserActivity-action" params 
      (handler-case 
	  (let ((domainobj (ProcessUpdateRequest adapterobj requestmodel)))
	    (function (lambda ()
	      (values redirectlocation domainobj))))
	(error (c)
	  (error 'hhub-business-function-error :errstring (format t "got an exception ~A" c)))))))


(defun create-model-for-createCustomerUserActivity ()
  :description "This is a create model function for creating a CustomerUserActivity entity"
  (let* ((user-id (hunchentoot:parameter "user-id"))
	 (customer-id (hunchentoot:parameter "customer-id"))
	 (activity-type (hunchentoot:parameter "activity-type"))
	 (activity-description (hunchentoot:parameter "activity-description"))
	 (reference-id (hunchentoot:parameter "reference-id"))
	 (ip-address (hunchentoot:parameter "ip-address"))
	 (user-agent (hunchentoot:parameter "user-agent"))
	 (created-at (hunchentoot:parameter "created-at"))
	 (tenant-id (hunchentoot:parameter "tenant-id"))
	 (%9% (hunchentoot:parameter "%9%"))
	 (%10% (hunchentoot:parameter "%10%"))
	 (%11% (hunchentoot:parameter "%11%"))
	 (%12% (hunchentoot:parameter "%12%"))
	 (%13% (hunchentoot:parameter "%13%"))
	 (%14% (hunchentoot:parameter "%14%"))
	 (%15% (hunchentoot:parameter "%15%"))
	 (%16% (hunchentoot:parameter "%16%"))
	 (%17% (hunchentoot:parameter "%17%"))
	 (%18% (hunchentoot:parameter "%18%"))
	 (%19% (hunchentoot:parameter "%19%"))
	 (%20% (hunchentoot:parameter "%20%"))
	 (%21% (hunchentoot:parameter "%21%"))
	 (%22% (hunchentoot:parameter "%22%"))
	 (%23% (hunchentoot:parameter "%23%"))
	 (%24% (hunchentoot:parameter "%24%"))
	 (%25% (hunchentoot:parameter "%25%"))
	 (%26% (hunchentoot:parameter "%26%"))
	 (%27% (hunchentoot:parameter "%27%"))
	 (%28% (hunchentoot:parameter "%28%"))
	 (%29% (hunchentoot:parameter "%29%"))
	 (%30% (hunchentoot:parameter "%30%"))
	 (%31% (hunchentoot:parameter "%31%"))
	 (%32% (hunchentoot:parameter "%32%"))
	 (%33% (hunchentoot:parameter "%33%"))
	 (%34% (hunchentoot:parameter "%34%"))
	 (%35% (hunchentoot:parameter "%35%"))
	 (%36% (hunchentoot:parameter "%36%"))
	 (%37% (hunchentoot:parameter "%37%"))
	 (floatfield1 (float (with-input-from-string (in (hunchentoot:parameter "floatfield1"))
		   (read in))))
	 (company (get-login-company)) ;; or get ABAC subject specific login company function. 
	 (requestmodel (make-instance 'CustomerUserActivityRequestModel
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
					 :company company))
	 (adapterobj (make-instance 'CustomerUserActivityAdapter))
	 (redirectlocation  "/hhub/CustomerUserActivity")
	 (params nil))
    (setf params (acons "username" (get-login-user-name) params))
    (setf params (acons "rolename" (get-login-user-role-name) params))
    (setf params (acons "uri" (hunchentoot:request-uri*)  params))
    (with-hhub-transaction "com-hhub-transaction-create-CustomerUserActivity-action" params 
      (handler-case 
	  (let ((domainobj (ProcessCreateRequest adapterobj requestmodel)))
	    ;; Create the GST HSN Code object if not present. 
	    (function (lambda ()
	      (values redirectlocation domainobj))))
	(error (c)
	  (error 'hhub-business-function-error :errstring (format t "got an exception ~A" c)))))))

(defun com-hhub-transaction-create-CustomerUserActivity-dialog (&optional domainobj)
  :description "This function creates a dialog to create CustomerUserActivity entity"
  (let* ((user-id  (if domainobj (slot-value domainobj 'user-id)))
	 (customer-id  (if domainobj (slot-value domainobj 'customer-id)))
	 (activity-type  (if domainobj (slot-value domainobj 'activity-type)))
	 (activity-description  (if domainobj (slot-value domainobj 'activity-description)))
	 (reference-id  (if domainobj (slot-value domainobj 'reference-id)))
	 (ip-address  (if domainobj (slot-value domainobj 'ip-address)))
	 (user-agent  (if domainobj (slot-value domainobj 'user-agent)))
	 (created-at  (if domainobj (slot-value domainobj 'created-at)))
	 (tenant-id  (if domainobj (slot-value domainobj 'tenant-id)))
	 (%9%  (if domainobj (slot-value domainobj '%9%)))
	 (%10%  (if domainobj (slot-value domainobj '%10%)))
	 (%11%  (if domainobj (slot-value domainobj '%11%)))
	 (%12%  (if domainobj (slot-value domainobj '%12%)))
	 (%13%  (if domainobj (slot-value domainobj '%13%)))
	 (%14%  (if domainobj (slot-value domainobj '%14%)))
	 (%15%  (if domainobj (slot-value domainobj '%15%)))
	 (%16%  (if domainobj (slot-value domainobj '%16%)))
	 (%17%  (if domainobj (slot-value domainobj '%17%)))
	 (%18%  (if domainobj (slot-value domainobj '%18%)))
	 (%19%  (if domainobj (slot-value domainobj '%19%)))
	 (%20%  (if domainobj (slot-value domainobj '%20%)))
	 (%21%  (if domainobj (slot-value domainobj '%21%)))
	 (%22%  (if domainobj (slot-value domainobj '%22%)))
	 (%23%  (if domainobj (slot-value domainobj '%23%)))
	 (%24%  (if domainobj (slot-value domainobj '%24%)))
	 (%25%  (if domainobj (slot-value domainobj '%25%)))
	 (%26%  (if domainobj (slot-value domainobj '%26%)))
	 (%27%  (if domainobj (slot-value domainobj '%27%)))
	 (%28%  (if domainobj (slot-value domainobj '%28%)))
	 (%29%  (if domainobj (slot-value domainobj '%29%)))
	 (%30%  (if domainobj (slot-value domainobj '%30%)))
	 (%31%  (if domainobj (slot-value domainobj '%31%)))
	 (%32%  (if domainobj (slot-value domainobj '%32%)))
	 (%33%  (if domainobj (slot-value domainobj '%33%)))
	 (%34%  (if domainobj (slot-value domainobj '%34%)))
	 (%35%  (if domainobj (slot-value domainobj '%35%)))
	 (%36%  (if domainobj (slot-value domainobj '%36%)))
	 (%37%  (if domainobj (slot-value domainobj '%37%))))
    (cl-who:with-html-output (*standard-output* nil)
      (:div :class "row" 
	    (:div :class "col-xs-12 col-sm-12 col-md-12 col-lg-12"
		  (with-html-form (format nil "form-addCustomerUserActivity~A" user-id)  (if domainobj "updateCustomerUserActivityaction" "createCustomerUserActivityaction")
		    (:img :class "profile-img" :src "/img/logo.png" :alt "")
		    (:div :class "form-group"
			  (:input :class "form-control" :name "user-id" :maxlength "20"  :value  user-id :placeholder "CustomerUserActivity (max 20 characters) " :type "text" ))
		    (:div :class "form-group"
			  (:label :for "description")
			  (:textarea :class "form-control" :name "description"  :placeholder "Description ( max 500 characters) "  :rows "5" :onkeyup "countChar(this, 500)" (cl-who:str description)))
		    (:div :class "form-group" :id "charcount")
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value customer-id :placeholder "customer-id"  :name "customer-id" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value activity-type :placeholder "activity-type"  :name "activity-type" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value activity-description :placeholder "activity-description"  :name "activity-description" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value reference-id :placeholder "reference-id"  :name "reference-id" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value ip-address :placeholder "ip-address"  :name "ip-address" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value user-agent :placeholder "user-agent"  :name "user-agent" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value created-at :placeholder "created-at"  :name "created-at" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value tenant-id :placeholder "tenant-id"  :name "tenant-id" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %9% :placeholder "%9%"  :name "%9%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %10% :placeholder "%10%"  :name "%10%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %11% :placeholder "%11%"  :name "%11%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %12% :placeholder "%12%"  :name "%12%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %13% :placeholder "%13%"  :name "%13%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %14% :placeholder "%14%"  :name "%14%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %15% :placeholder "%15%"  :name "%15%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %16% :placeholder "%16%"  :name "%16%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %17% :placeholder "%17%"  :name "%17%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %18% :placeholder "%18%"  :name "%18%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %18% :placeholder "%18%"  :name "%18%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %19% :placeholder "%19%"  :name "%19%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %20% :placeholder "%20%"  :name "%20%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %21% :placeholder "%21%"  :name "%21%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %22% :placeholder "%22%"  :name "%22%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %23% :placeholder "%23%"  :name "%23%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %24% :placeholder "%24%"  :name "%24%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %25% :placeholder "%25%"  :name "%25%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %26% :placeholder "%26%"  :name "%26%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %27% :placeholder "%27%"  :name "%27%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %28% :placeholder "%28%"  :name "%28%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %29% :placeholder "%29%"  :name "%29%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %30% :placeholder "%30%"  :name "%30%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %31% :placeholder "%31%"  :name "%31%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %32% :placeholder "%32%"  :name "%32%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %31% :placeholder "%33%"  :name "%33%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %34% :placeholder "%34%"  :name "%34%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %35% :placeholder "%35%"  :name "%35%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %36% :placeholder "%36%"  :name "%36%" ))
		    (:div :class "form-group"
			  (:input :class "form-control" :type "text" :value %37% :placeholder "%37%"  :name "%37%" ))
		    
		    (:div :class "form-group"
			  (:button :class "btn btn-lg btn-primary btn-block" :type "submit" "Submit"))))))))





(defun create-widgets-for-createCustomerUserActivity (modelfunc)
  :description "This is a create widget function for CustomerUserActivity entity"
  (funcall #'create-widgets-for-genericredirect modelfunc))




(defun create-widgets-for-searchCustomerUserActivity (modelfunc)
  :description "This is a widget function for search CustomerUserActivity entities"
  (multiple-value-bind (viewallmodel htmlview) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil) 
		       (:div :class "row"
			     (:div :class"col-xs-6"
				   (:button :type "button" :class "btn btn-primary" :data-toggle "modal" :data-target "#editCustomerUserActivity-modal" "Add CustomerUserActivity")
				   (modal-dialog "editCustomerUserActivity-modal" "Add/Edit CustomerUserActivity" (com-hhub-transaction-create-CustomerUserActivity-dialog)))
			     (:div :class "col-xs-6" :align "right" 
				   (:span :class "badge" (cl-who:str (format nil "~A" (length viewallmodel))))))
		       (:hr)
		       (RenderListViewHTML htmlview viewallmodel))))))
      (list widget1))))



 
(defun display-CustomerUserActivity-row (CustomerUserActivity)
  :description "This function has HTML row code for CustomerUserActivity entity row"
  (with-slots (user-id customer-id activity-type activity-description reference-id ip-address user-agent created-at tenant-id %9% %10% %11% %12% %13% %14% %15% %16% %17% %18% %19% %20% %21% %22% %23% %24% %25% %26% %27% %28% %29% %30% %31% %32% %33% %34% %35% %36% %37%) CustomerUserActivity 
    (cl-who:with-html-output (*standard-output* nil)
      (:td  :height "10px" (cl-who:str user-id))
      (:td  :height "10px" (cl-who:str customer-id))
      (:td  :height "10px" (cl-who:str activity-type))
      (:td  :height "10px" (cl-who:str activity-description))
      (:td  :height "10px" (cl-who:str reference-id))
      (:td  :height "10px" (cl-who:str ip-address))
      (:td  :height "10px" (cl-who:str user-agent))
      (:td  :height "10px" (cl-who:str created-at))
      (:td  :height "10px" (cl-who:str tenant-id))
      (:td  :height "10px" (cl-who:str %9%))
      (:td  :height "10px" (cl-who:str %10%))
      (:td  :height "10px" (cl-who:str %11%))
      (:td  :height "10px" (cl-who:str %12%))
      (:td  :height "10px" (cl-who:str %13%))
      (:td  :height "10px" (cl-who:str %14%))
      (:td  :height "10px" (cl-who:str %15%))
      (:td  :height "10px" (cl-who:str %16%))
      (:td  :height "10px" (cl-who:str %17%))
      (:td  :height "10px" (cl-who:str %18%))
      (:td  :height "10px" (cl-who:str %19%))
      (:td  :height "10px" (cl-who:str %20%))
      (:td  :height "10px" (cl-who:str %21%))
      (:td  :height "10px" (cl-who:str %22%))
      (:td  :height "10px" (cl-who:str %23%))
      (:td  :height "10px" (cl-who:str %24%))
      (:td  :height "10px" (cl-who:str %25%))
      (:td  :height "10px" (cl-who:str %26%))
      (:td  :height "10px" (cl-who:str %27%))
      (:td  :height "10px" (cl-who:str %28%))
      (:td  :height "10px" (cl-who:str %29%))
      (:td  :height "10px" (cl-who:str %30%))
      (:td  :height "10px" (cl-who:str %31%))
      (:td  :height "10px" (cl-who:str %32%))
      (:td  :height "10px" (cl-who:str %33%))
      (:td  :height "10px" (cl-who:str %34%))
      (:td  :height "10px" (cl-who:str %35%))
      (:td  :height "10px" (cl-who:str %36%))
      (:td  :height "10px" (cl-who:str %37%))
      (:td  :height "10px" 
	    (:button :type "button" :class "btn btn-primary" :data-toggle "modal" :data-target (format nil "#editCustomerUserActivity-modal~A" user-id) (:i :class "fa-solid fa-pencil"))
	    (modal-dialog-v2 (format nil "editCustomerUserActivity-modal~A" user-id) (cl-who:str (format nil "Add/Edit CustomerUserActivity " )) (com-hhub-transaction-create-CustomerUserActivity-dialog CustomerUserActivity))
	    (modal-dialog (format nil "editCustomerUserActivity-modal~A" user-id) "Add/Edit CustomerUserActivity" (com-hhub-transaction-create-CustomerUserActivity-dialog CustomerUserActivity))))))


(defun com-hhub-transaction-update-CustomerUserActivity-action ()
  :description "This is the MVC function to update action for CustomerUserActivity entity"
  (with-cust-session-check ;; delete if not needed. 
  (with-vend-session-check ;; delete if not needed. 
  (with-cad-session-check ;; delete if not needed. 
  (with-opr-session-check ;; delete if not needed. 
    (let ((url (with-mvc-redirect-ui  #'create-model-for-updateCustomerUserActivity #'create-widgets-for-updateCustomerUserActivity)))
      (format nil "~A" url)))))))


(defun com-hhub-transaction-create-CustomerUserActivity-action ()
  :description "This is a MVC function for create CustomerUserActivity entity"
  (with-cust-session-check ;; delete if not needed. 
  (with-vend-session-check ;; delete if not needed. 
  (with-cad-session-check ;; delete if not needed. 
  (with-opr-session-check ;; delete if not needed. 
    (let ((url (with-mvc-redirect-ui  #'create-model-for-createCustomerUserActivity #'create-widgets-for-createCustomerUserActivity)))
      (format nil "~A" url)))))))









