;;; dod-ini-sys.lisp
;;;
;;; Copyright (c) 2027 Nine Stores. All rights reserved.
;;;
;;; Distributed under the MIT License. See LICENSE file in the project root.

;; -*- mode: common-lisp; coding: utf-8 -*-
(in-package :nstores)
(clsql:file-enable-sql-reader-syntax)


;; You must set these variables to appropriate values.
(defvar *crm-database-type* :odbc
  "Possible values are :postgresql :postgresql-socket, :mysql,
:oracle, :odbc, :aodbc or :sqlite")
(defvar *crm-database-name* "hhubdb"
  "The name of the database we will work in.")
(defvar *crm-database-user* "hhubuser"
  "The name of the database user we will work as.")
(defvar *crm-database-server* "localhost"
  "The name of the database server if required")
(defvar *crm-database-password* "Welcome$123"
  "The password if required")
(defvar *dod-dbconn-spec* (list *crm-database-server* *crm-database-name* *crm-database-user* *crm-database-password*))

(defvar *nst-function-symbols* nil
  "The generated symbol DAG, populated by START-NST-SERVER via FUNCINFO-REFRESH.
   NIL means not loaded yet; FUNCINFO-TABLE falls back to the generated file.")

(defvar *HHUB-CUSTOMER-ORDER-CUTOFF-TIME* "23:59:00")
(defvar *HHUB-DEMO-TENANT-ID* 2)

(defvar *HHUB-COMPILE-FILES-LOCATION* "/home/ubuntu/ninestores/bin/hhubcompilelog.txt") 
(defvar *HHUB-EMAIL-CSS-FILE* "/data/www/ninestores.in/public/css")
(defvar *HHUB-EMAIL-CSS-CONTENTS* NIL)
(defvar *NST-WEBREPL-TEMPLATE* "/home/ubuntu/ninestores/hhub/core/templates/webrepltemplate.html")
(defvar *NST-ABOUTUSPAGE-TEMPLATE* "/home/ubuntu/ninestores/hhub/core/templates/aboutuspage.html")
(defvar *NST-CORE-TEMPLATES* nil)
(defvar *NST-ALL-INDIA-PINCODES* nil)
;; Email templates
(defvar *NST-EMAIL-TEMPLATES* NIL)
(defvar *HHUB-EMAIL-TEMPLATES-FOLDER* "/home/ubuntu/ninestores/hhub/email/templates")
(defvar *HHUB-CUST-REG-TEMPLATE-FILE* "cust-reg.html")
(defvar *HHUB-CUST-PASSWORD-RESET-FILE* "cust-pass-reset.html")
(defvar *HHUB-CUST-TEMP-PASSWORD-FILE* "temppass.html")
(defvar *HHUB-NEW-COMPANY-REQUEST* "newcompanyrequest.html")
(defvar *HHUB-CONTACTUS-EMAIL-TEMPLATE* "contactustemplate.html")
(defvar *HHUB-GUEST-CUST-ORDER-TEMPLATE-FILE* "guestcustorder.html")
(defvar *HHUB-VENDOR-REGISTERED-TEMPLATE-FILE* "vend-registered.html")
(defvar *HHUB-VENDOR-ADMIN-PENDING-TEMPLATE-FILE* "vend-admin-pending.html")
(defvar *HHUB-VENDOR-APPROVED-TEMPLATE-FILE* "vend-approved.html")
(defvar *HHUB-VENDOR-REJECTED-TEMPLATE-FILE* "vend-rejected.html")
(defvar *HHUB-VENDOR-STATUS-TEMPLATE-FILE* "vend-status.html")
(defvar *HHUB-CUSTOMER-REGISTERED-TEMPLATE-FILE* "cust-registered.html")
(defvar *HHUB-CUSTOMER-ADMIN-PENDING-TEMPLATE-FILE* "cust-admin-pending.html")
(defvar *HHUB-CUSTOMER-APPROVED-TEMPLATE-FILE* "cust-approved.html")
(defvar *HHUB-TERMSANDCONDITIONS-FILE* "tnc.html")
(defvar *HHUB-PRIVACY-FILE* "privacy.html")
(defvar *HHUB-STATIC-FILES* "/home/ubuntu/ninestores/site/public")

;; This global variable represents the standard output terminal which will be used
;; to display output in multi threaded situations.
(defvar *stdoutstream* *standard-output*)
(defvar *dod-db-instance*)
(defvar *siteurl* "https://www.ninestores.in")
;; Base URL of the node file server which receives uploads and reads them back from the local
;; image directory. An upload only succeeds when this points at the file server running on the
;; SAME host as this Lisp image, because that server reads the uploaded file from its own
;; /data/www/public/img. It defaults to *siteurl*, which is correct only when the web site and
;; this application run on one host. Where they do not (on the development box *siteurl* is the
;; public production domain) set this to the local file server, i.e. the address nginx proxies
;; /file/ to, e.g. "http://127.0.0.1:4301".
(defvar *HHUBFILESERVERURL* "http://127.0.0.1:4301")
(defvar *current-customer-session* nil) 
(defvar *customer-page-title* nil) 
(defvar *vendor-page-title* nil) 
(defvar *admin-page-title* nil) 
(defvar *ABAC-ATTRIBUTE-NAME-PREFIX* "com.hhub.attribute.")
(defvar *ABAC-POLICY-NAME-PREFIX* "com.hhub.policy.")

(defvar *ABAC-TRANSACTION-NAME-PREFIX* "com.hhub.transaction.")
(defvar *ABAC-ATTRIBUTE-FUNC-PREFIX* "com-hhub-attribute-")
(defvar *ABAC-POLICY-FUNC-PREFIX* "com-hhub-policy-")
(defvar *ABAC-TRANSACTION-FUNC-PREFIX* "com-hhub-transaction-")
(defvar *PAYGATEWAYRETURNURL* "https://www.ninestores.in/hhub/custpaymentsuccess")
(defvar *PAYGATEWAYCANCELURL* "https://www.ninestores.in/hhub/custpaymentcancel")
(defvar *PAYGATEWAYFAILUREURL* "https://www.ninestores.in/hhub/custpaymentfailure")
(defvar *HHUBRESOURCESDIR* "/data/www/public/img")
(defvar *HHUBDEFAULTPRDIMG* "HHubDefaultPrdImg.png")
(defvar *HHUBDEFAULTLOGOIMG* "/img/logo.png")
(defvar *HHUBGLOBALLYCACHEDLISTSFUNCTIONS* NIL)
(defvar *HHUBGLOBALBUSINESSFUNCTIONS-HT* NIL)
(defvar *HHUBBUSINESSFUNCTIONSLOGFILE* "/home/hunchentoot/hhublogs/ninestores-busfunctions.log")

;;; EXPERIMENTING WITH DDD 
(defvar *HHUBENTITYINSTANCES-HT* nil)
(defvar *HHUBENTITY-WEBPUSHNOTIFYVENDOR-HT* NIL)
(defvar *HHUBBUSINESSSESSIONS-HT* NIL) 
(defvar *HHUBBUSINESSLOCATION-VENDOR* NIL)
(defvar *HHUBBUSINESSSERVER* NIL)

(defvar *HHUBGLOBALROLES* NIL) 
(defvar *HHUBFEATURESWISHLISTURL* "https://goo.gl/forms/hI9LIM9ebPSFwOrm1")
(defvar *HHUBBUGSURL* "https://goo.gl/forms/3iWb2BczvODhQiWW2") 
(defvar *HHUBCUSTLOGINPAGEURL* "/hhub/hhubcustloginv2")
(defvar *HHUBVENDLOGINPAGEURL* "/hhub/hhubvendloginv2")
(defvar *HHUBOPRLOGINPAGEURL* "/hhub/opr-login.html")
(defvar *HHUBCADLOGINPAGEURL* "/hhub/cad-login.html")
(defvar *HHUBPASSRESETTIMEWINDOW* 20) ; 20 minutes. Depicts the reset password time window. 
(defvar *HHUBGUESTCUSTOMERPHONE* "9999999999")
(defvar *HHUBSUPERADMINEMAIL* "support@ninestores.in")
(defvar *HHUBSUPPORTEMAIL* "support@ninestores.in")
(defvar *HHUBPENDINGUPIFUNCTIONS-HT* nil)
(defvar *HHUBTRIALCOMPANYEXPIRYDAYS* 90)
(defvar *HHUBOTPTESTING* NIL)
(defvar *HHUBUSELOCALSTORFORRES* NIL)
(defvar *HHUBWHATAPPLINKURLINDIA* "https://wa.me/91")
(defvar *HHUBWHATSAPPBUTTONIMG* "WhatsAppButtonGreenSmall.png")
(defvar *HHUBUPIBUTTON* "upibutton.png")
(defvar *HHUBUPILOGOIMG* "upilogo.png")
(defvar *HHUBUTRNUMHELPIMG* "phonepeutrnum.png")
(defvar *HHUBCHECKOUTBUTTON* "checkoutbutton.png")
(defvar *HHUBFREESHIPPINGIMG* "FreeShipping.jpg")
(defvar *HHUBSTANDARDSHIPPINGIMG* "StandardShipping.jpg")
(defvar *HHUBPICKUPINSTOREIMG* "PickupInStore.jpg")
(defvar *HTMLRUPEESYMBOL* "&#8377;")
(defvar *HTMLDOLLARSYMBOL* "&#36;")
(defvar *HHUBSHIPPINGZONES* nil)
(defvar *HHUBDEFAULTSHIPRATETABLECSV* "defaultshipratetable.csv")
(defvar *HHUBDEFAULTSHIPZONESCSV*  "defaultshipzonepincodes.csv")
(defvar *HHUBSHIPPINGPARTNERSITE* "https://www.ithinklogistics.com/")
(defvar *HHUBFREESHIPMINORDERAMT* 500.00)
(defvar *HHUBMAXVENDORLOGINS* 2)
(defvar *HHUBMAXUSERLOGINS* 2)
(defvar *HHUBMEMOIZEDFUNCTIONS* nil)
(defvar *HHUBDEFAULTCURRENCY* "INR")
(defvar *HHUBDEFAULTCOUNTRY* "India")
(defvar *NSTGSTSTATECODES-HT* nil)
(defvar *NSTUOM-HT* nil)
(defvar *NSTGSTBUSINESSSTATE* "29")

;;; Invoice templates 
(defvar *NSTGSTINVOICETERMS* NIL)
(defvar *NST-INVOICEDRAFT-TEMPLATEFILE* "/home/ubuntu/ninestores/hhub/invoice/templates/invoicedraft.html")
(defvar *NST-INVOICEPAYREMINDER-TEMPLATEFILE* "/home/ubuntu/ninestores/hhub/invoice/templates/invoicepayreminder.html")
(defvar *NST-INVOICEPAYOVERDUEREMINDER-TEMPLATEFILE* "/home/ubuntu/ninestores/hhub/invoice/templates/invoicepayoverduereminder.html")
(defvar *NST-INVOICEPAID-TEMPLATEFILE* "/home/ubuntu/ninestores/hhub/invoice/templates/invoicepaid.html")
(defvar *NST-INVOICESHIPPED-TEMPLATEFILE* "/home/ubuntu/ninestores/hhub/invoice/templates/invoiceshipped.html")
(defvar *NST-INVOICECANCELLED-TEMPLATEFILE* "/home/ubuntu/ninestores/hhub/invoice/templates/invoicecancelled.html")
(defvar *NST-INVOICEREFUNDED-TEMPLATEFILE* "/home/ubuntu/ninestores/hhub/invoice/templates/invoicerefunded.html")
(defvar *NST-INVOICEPAYMENT-TEMPLATEFILE* "/home/ubuntu/ninestores/hhub/invoice/templates/invoicepayment.html")
(defvar *NST-INVOICESETTINGS-HTMLFILE* "/home/ubuntu/ninestores/hhub/invoice/templates/invoicesettings.html")
(defvar *NST-INVOICESETTINGS-YAMLFILE* "/home/ubuntu/ninestores/hhub/invoice/templates/invoicesettings.yaml")
(defvar *NST-GSTINVOICE-TEMPLATEFILE-1* "/home/ubuntu/ninestores/hhub/invoice/templates/gstinvoice1.html")
(defvar *NST-GSTINVOICE-TEMPLATEFILE-2* "/home/ubuntu/ninestores/hhub/invoice/templates/gstinvoice2.html")
(defvar *NST-GSTINVOICE-TEMPLATEFILE-3* "/home/ubuntu/ninestores/hhub/invoice/templates/gstinvoice3A5.html")
(defvar *NST-GSTINVOICE-TEMPLATEFILE-4* "/home/ubuntu/ninestores/hhub/invoice/templates/gstinvoice480mm.html")
(defvar *NST-GSTINVOICE-TEMPLATEFILE-5* "/home/ubuntu/ninestores/hhub/invoice/templates/gstinvoice5A4.html")
;; Default invoice template number used by the invoice confirm page (13 = gstinvoice5A4.html)
(defvar *NST-GSTINVOICE-DEFAULTTEMPLATENUM* 13)
;; Dropdown map for the invoice confirm page : key = templatenum (string, as it arrives from the request), value = display name
(defvar *NST-GSTINVOICE-TEMPLATES-HT*
  (let ((ht (make-hash-table :test 'equal)))
    (setf (gethash "9" ht) "GST Invoice 1 - gstinvoice1")
    (setf (gethash "10" ht) "GST Invoice 2 - gstinvoice2")
    (setf (gethash "11" ht) "GST Invoice 3 - gstinvoice3A5")
    (setf (gethash "12" ht) "GST Invoice 4 - gstinvoice480mm")
    (setf (gethash "13" ht) "GST Invoice 5 - gstinvoice5A4")
    ht))
;; Shared 4-Eye Review Mode control bar, injected into the invoice confirm page for every template
(defvar *NST-INVOICE-REVIEWCONTROLS-TEMPLATEFILE* "/home/ubuntu/ninestores/hhub/invoice/templates/invoicereviewcontrols.html")
(defvar *NST-INVOICE-REVIEWCONTROLS-HTML* nil)
(defvar *NST-INVOICE-TEMPLATES* nil)
;; Product templates
(defvar *NST-PRDDETAILSFORCUST-TEMPLATEFILE* "/home/ubuntu/ninestores/hhub/products/templates/prddetailsforcust.html")
(defvar *NST-PRDDETAILSFORVEND-TEMPLATEFILE* "/home/ubuntu/ninestores/hhub/products/templates/prddetailsforvend.html")
(defvar *NST-PRODUCT-TEMPLATES* nil)
;; order templates
(defvar *NST-ORDER-TEMPLATEFILE-1* "/home/ubuntu/ninestores/hhub/order/templates/ordertemplate1.html")
(defvar *NST-ORDER-TEMPLATEFILE-2* "/home/ubuntu/ninestores/hhub/order/templates/ordertemplate2.html")
(defvar *NST-ORDER-TEMPLATES* nil)
;; customer templates
(defvar *NST-DUPLICATE-CUSTOMER-TEMPLATEFILE* "/home/ubuntu/ninestores/hhub/customer/templates/duplicate-customer.html")
(defvar *NST-CUSTOMER-PROFILE-TEMPLATEFILE* "/home/ubuntu/ninestores/hhub/customer/templates/customerprofile.html")
(defvar *NST-CUSTOMER-TEMPLATES* nil)
;; warehouse template
(defvar *NST-WAREHOUSE-DETAILS-PAGE* "/home/ubuntu/ninestores/hhub/warehouse/templates/warehousedetailspage.html")
(defvar *NST-WAREHOUSE-TEMPLATES* nil)
;; vendor templates
(defvar *NST-VENDOR-PROFILE-PAGE* "/home/ubuntu/ninestores/hhub/vendor/templates/vendorprofile.html")
(defvar *NST-VENDOR-TEMPLATES* nil)



;; NINE STORES ACTOR MODEL
(defvar  *NSTSENDORDEREMAILACTOR* NIL)
;; shared actor for every already rendered email : see send-email-async
(defvar *NSTGENERICEMAILACTOR* NIL)
(defvar *NSTAWSS3FILEDELETEACTOR* NIL)
;; one email actor per persona, ((:vendor . actor) ...): see send-email-async's PERSONA key
(defvar *NST-EMAIL-ACTORS* NIL)
;; NINE STORE OTP store
(defvar *otp-store* nil)
;; Agentic AI with ollama
(defvar *NST-VENDOR-TABLES-FOR-AGENTIC-AI* nil)
(defvar *DOD-VEND-PROFILE-TABLE* "/home/ubuntu/ninestores/hhub/vendor/templates/dod-vend-profile.txt")
(defvar *DOD-INVOICE-HEADER-TABLE* "/home/ubuntu/ninestores/hhub/vendor/templates/dod-invoice-header.txt")
(defvar *DOD-INVOICE-ITEMS-TABLE* "/home/ubuntu/ninestores/hhub/vendor/templates/dod-invoice-items.txt")
;; Outbound route registry
(defvar *NST-OUTBOUND-ROUTE-REGISTRY* (make-hash-table :test 'equal))

;; Connect to the database (see the CLSQL documentation for vendor
;; specific connection specs).

(defun crm-db-connect (&key strdb strusr strpwd servername strdbtype)
  :documentation "This function is responsibile for connecting to the CRM system. Arguments accepted are 
Database 
Username
Password 
Servername 
Database type: Supported type is ':odbc'"
  (case strdbtype
    ((:mysql :postgresql :postgresql-socket)
     (setf *dod-db-instance* (clsql:connect `(,servername
					      ,strdb
					      ,strusr
					      ,strpwd)
					    :database-type strdbtype)))
    ((:odbc :aodbc :oracle)
     (clsql:connect `(,strdb
		      ,strusr
		      ,strpwd)
		    :database-type strdbtype))
    (:sqlite
     (clsql:connect `(,strdb)
		    :database-type strdbtype))))

(defun nst-db-refresh ()
  "Re-establish the database connection after MySQL drops it while idle.

Idle connections are dropped after a couple of hours, which surfaces as error 2006
(\"server has gone away\") or 2013 (\"lost connection during query\") on the next
statement — typically the `select 1' liveness probe at the top of a controller.

This is deliberately NOT (stop-das) (start-das): the connection is the only thing that
went stale, and rebuilding the other 28 subsystems would reload every template set,
rebuild the business server, re-query all-India pincodes, destroy both actors and
replace the OTP store — all on the request path.

CLSQL DETAIL: clsql:reconnect closes the old handle and RETURNS A NEW database object.
Every query in this codebase passes (… :database *dod-db-instance*), so the return value
must be stored back — discarding it leaves the global pointing at a closed connection
and the next query fails again. clsql:reconnect also repoints *DEFAULT-DATABASE*.

The `select 1' at the end proves the new handle answers before the caller continues, so
a caller that has already been told `reconnected' is never handed a dead connection."
  (let ((db (clsql:reconnect :database *dod-db-instance* :force t)))
    (setf *dod-db-instance* db)
    (clsql:query "select 1" :flatp t :field-names nil :database db)
    db))

(defvar *http-server* nil)
(defvar *ssl-http-server* nil)
(defvar *dod-debug-mode* nil)
(defvar *dod-database-caching* nil)


(defun init-hhubplatform ()
  (cond  ((null *dod-debug-mode*)
	  (setf *dod-database-caching* T))
	 (*dod-debug-mode*
	  (setf *dod-database-caching* nil))
	 (T
	  (setf *dod-database-caching* NIL))))


;;; START-DAS / STOP-DAS now delegate to the revertible lifecycle in
;;; core/nst-server-context.lisp: START-NST-SERVER registers every subsystem's
;;; startup beside its own inverse, and STOP-NST-SERVER is the reverse walk of
;;; that one stack. The two bodies that used to live here are the source of
;;; START-NST-SERVER (dod-ini-sys.lisp:218 at the time of the port) and
;;; STOP-NST-SERVER (:295); keeping them would mean two live lifecycles in one
;;; image, which is what this delegation removes.
;;;
;;; The names stay, because the in-process restart path uses them: on MySQL
;;; error 2013 the UI calls (stop-das) (start-das) to reconnect, in
;;; dod-ui-utl, dod-ui-cus, dod-ui-cad, dod-ui-sys and dod-ui-ven.
;;;
;;; The declaim is here because nst-server-context.lisp loads LAST (it depends
;;; on the whole tree), so these are forward references from this file.

(declaim (ftype (function (&optional t t) t) start-nst-server)
         (ftype (function () t) stop-nst-server))

(defun start-das (&optional (withssl nil) (debug-mode T))
  :documentation "Start ninestores server with or without ssl. If withssl is T, then start the hunchentoot server with ssl settings. Delegates to START-NST-SERVER."
  (start-nst-server withssl debug-mode))




(defun init-httpserver-withssl ()

;(ssl-accslogdest (hunchentoot:acceptor-access-log-destination *ssl-http-server* ))
;(ssl-msglogdest  (hunchentoot:acceptor-message-log-destination *ssl-http-server*)))

(progn 
  (setf *ssl-http-server* (make-instance 'hunchentoot:easy-ssl-acceptor :port 9443 
							  :document-root #p"~/ninestores/hhub/"
							  :ssl-privatekey-file #p"~/ninestores/privatekey.key"
							  :ssl-certificate-file #p"~/ninestores/certificate.crt" ))
(setf (hunchentoot:acceptor-access-log-destination *ssl-http-server* )  #p"~/hhublogs/ninestores-ssl-access.log")
       (setf  (hunchentoot:acceptor-message-log-destination *ssl-http-server*)   #p"~/hhublogs/ninestores-ssl-messages.log")))



(defun stop-das ()
  :documentation "Stop ninestores server and revert every global START-DAS set. Delegates to STOP-NST-SERVER."
  (stop-nst-server))


;;;;*********** Globally Cached lists and their accessor functions *********************************

(defun hhub-gen-globally-cached-lists-functions ()
  :documentation "These functions are list returning functions. The various lists are accessible throughout the application. For example, list of all the authorization policies, attributes, etc."
  (let ((policies (get-system-auth-policies))
	(roles (get-system-roles))
	(transactions (get-system-bus-transactions))
	(busobjects (get-system-bus-objects))
	(abacsubjects (get-system-abac-subjects))
	(abacattributes (get-system-abac-attributes))
	(transactions-ht (get-system-bus-transactions-ht))
	(policies-ht (get-system-auth-policies-ht))
	(companies (get-system-companies))
	(currencies-ht (get-system-currencies-ht))
	(curr-html-symbols-ht (get-currency-html-symbol-map))
	(curr-fa-symbols-ht (get-currency-fontawesome-map))
	(gst-hsn-codes-ht (get-system-gst-hsn-codes))
	(gst-sac-codes-ht (get-all-gst-sac-codes)))

    (list (function (lambda () policies)) ;0
	  (function (lambda () roles)) ;1
	  (function (lambda () transactions)) ;2
	  (function (lambda () busobjects)) ;3
	  (function (lambda () abacsubjects)) ;4
 	  (function (lambda () abacattributes)) ;5
	  (function (lambda () companies)) ;6
	  (function (lambda () transactions-ht)) ;7
	  (function (lambda () policies-ht)) ;8
	  (function (lambda () currencies-ht)) ;9
	  (function (lambda () curr-html-symbols-ht)) ;10
	  (function (lambda () curr-fa-symbols-ht)) ;11
	  (function (lambda () gst-hsn-codes-ht)) ;12
	  (function (lambda () gst-sac-codes-ht))))) ;13	
;;******************************************************************************************

(defun hhub-get-cached-auth-policies()
  :documentation "This function gets a list of all the globally cached policies."
  (let ((policiesfunc (nth 0  *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
    (funcall policiesfunc)))

(defun hhub-get-cached-roles ()
  :documentation "This function gets a list of all the globally cached roles."
  (let ((rolesfunc (nth 1 *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
    (funcall rolesfunc)))


(defun hhub-get-cached-transactions ()
  :documentation "This function gets a list of all the globally cached transactions."
  (let ((transfunc (nth 2 *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
    (funcall transfunc)))


(defun hhub-get-cached-bus-objects ()
  :documentation "This function gets a list of all the globally cached bus objects for System"
  (let ((busobjfunc (nth 3 *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
    (funcall busobjfunc)))


(defun hhub-get-cached-abac-subjects ()
  :documentation "This function gets a list of all the globally cached ABAC Subjects for System"
  (let ((abacsubjectfunc (nth 4 *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
    (funcall abacsubjectfunc)))


(defun hhub-get-cached-abac-attributes ()
  :documentation "This function gets a list of all the globally cached ABAC Attrributes for the system"
  (let ((abacattributesfunc (nth 5  *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
    (funcall abacattributesfunc)))


(defun hhub-get-cached-companies ()
  :documentation "This function gets a list of all the globally cached transactions in a Hashtable."
 (let ((companies-func (nth 6 *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
   (funcall companies-func)))

(defun hhub-get-cached-transactions-ht ()
  :documentation "This function gets a list of all the globally cached transactions in a Hashtable."
 (let ((transfunc-ht (nth 7 *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
    (funcall transfunc-ht)))

(defun hhub-get-cached-auth-policies-ht ()
  :documentation "This function gets a list of all the globally cached ABAC policies in a hashtable."
  (let ((policiesfunc-ht (nth 8 *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
    (funcall policiesfunc-ht)))

(defun hhub-get-cached-currencies-ht ()
  :documentation "This function gets a list of all the globally cached currencies."
  (let ((currencies-ht (nth 9 *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
    (funcall currencies-ht)))

(defun hhub-get-cached-currency-html-symbols-ht ()
  :documentation "This function gets a list of all the globally cached currencies."
  (let ((currency-html-symbols-ht (nth 10 *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
    (funcall currency-html-symbols-ht)))

(defun hhub-get-cached-currency-fontawesome-symbols-ht ()
  :documentation "This function gets a list of all the globally cached currencies."
  (let ((currency-fa-symbols-ht (nth 11 *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
    (funcall currency-fa-symbols-ht)))

(defun hhub-get-cached-gst-hsn-codes-ht ()
  :documentation "This function gets a hash table which contains gst hsn codes."
  (let ((gst-hsn-codes-func  (nth 12 *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
    (funcall gst-hsn-codes-func)))

(defun hhub-get-cached-gst-sac-codes-ht ()
  :documentation "This function gets a hash table which contains gst hsn codes."
  (let ((gst-sac-codes-func  (nth 13 *HHUBGLOBALLYCACHEDLISTSFUNCTIONS*)))
    (funcall gst-sac-codes-func)))


(defun hhub-init-business-function-registrations ()
  :documentation "This function will be called at system startup time to register all the business functions"
  (hhub-register-business-function "com.hhub.businessfunction.getpushnotifysubscriptionforvendor" "com-hhub-businessfunction-getpushnotifysubscriptionforvendor"))


(defun nst-load-core-templates ()
  (let ((webrepltemplatehtml (hhub-read-file *NST-WEBREPL-TEMPLATE*))
	(aboutuspagehtml (hhub-read-file *NST-ABOUTUSPAGE-TEMPLATE*)))
    (function (lambda ()
      (values (function (lambda () webrepltemplatehtml))
	      (function (lambda () aboutuspagehtml)))))))

(defun nst-get-cached-core-template-func (&key templatenum)
  :documentation "returns the function responsible for invoice email HTML template. Call the returning function to get the HTML."
  (multiple-value-bind (webrepltemplatehtmlfunc aboutuspagehtmlfunc) (funcall *NST-CORE-TEMPLATES*)
    (case templatenum
      (1 webrepltemplatehtmlfunc)
      (2 aboutuspagehtmlfunc))))



;;;;;;;;;;;;;Agentic AI Experiment with ollama;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun nst-load-vendor-tables-structure-for-agentic-ai ()
  (let ((vendprofiletable  (hhub-read-file *dod-vend-profile-table*))
	(invoiceheadertable (hhub-read-file *dod-invoice-header-table*))
	(invoiceitemstable (hhub-read-file *dod-invoice-items-table*)))
    (function (lambda ()
      (values (function (lambda () vendprofiletable))
	      (function (lambda () invoiceheadertable))
	      (function (lambda () invoiceitemstable)))))))

(defun nst-get-cached-vendor-tables-structure-for-agentic-ai  (&key templatenum)
  :documentation "returns the function responsible for invoice email HTML template. Call the returning function to get the HTML."
  (multiple-value-bind (vendprofiletablefunc invoiceheadertablefunc invoiceitemstablefunc) (funcall *NST-VENDOR-TABLES-FOR-AGENTIC-AI*)
    (case templatenum
      (1 vendprofiletablefunc)
      (2 invoiceheadertablefunc)
      (3 invoiceitemstablefunc))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun nst-load-invoice-templates ()
  :documentation "Load the invoice templates at startup"
  (let* ((draftemailhtml (hhub-read-file *NST-INVOICEDRAFT-TEMPLATEFILE*))
	 (invoicepaymenthtml (hhub-read-file *NST-INVOICEPAYMENT-TEMPLATEFILE*))
	 (paymentreminderhtml (hhub-read-file *NST-INVOICEPAYREMINDER-TEMPLATEFILE*))
	 (overduepaymentreminderhtml (hhub-read-file *NST-INVOICEPAYOVERDUEREMINDER-TEMPLATEFILE*))
	 (invoicepaidhtml (hhub-read-file *NST-INVOICEPAID-TEMPLATEFILE*))
	 (invoiceshippedhtml (hhub-read-file *NST-INVOICESHIPPED-TEMPLATEFILE*))
	 (invoicecancelledhtml (hhub-read-file *NST-INVOICECANCELLED-TEMPLATEFILE*))
	 (invoicerefundedhtml (hhub-read-file *NST-INVOICEREFUNDED-TEMPLATEFILE*))
	 (invoicesettingshtml (hhub-read-file *NST-INVOICESETTINGS-HTMLFILE*))
	 (invoicesettingsyaml (hhub-read-file *NST-INVOICESETTINGS-YAMLFILE*))
	 (gstinvoice1html (hhub-read-file *NST-GSTINVOICE-TEMPLATEFILE-1*))
	 (gstinvoice2html (hhub-read-file *NST-GSTINVOICE-TEMPLATEFILE-2*))
	 (gstinvoice3html (hhub-read-file *NST-GSTINVOICE-TEMPLATEFILE-3*))
	 (gstinvoice4html (hhub-read-file *NST-GSTINVOICE-TEMPLATEFILE-4*))
	 (gstinvoice5html (hhub-read-file *NST-GSTINVOICE-TEMPLATEFILE-5*))
	 (reviewcontrolshtml (hhub-read-file *NST-INVOICE-REVIEWCONTROLS-TEMPLATEFILE*)))
    (setf *NST-INVOICE-REVIEWCONTROLS-HTML* reviewcontrolshtml)
    (function (lambda ()
      (values (function (lambda () draftemailhtml))
	      (function (lambda () invoicepaymenthtml))
	      (function (lambda () paymentreminderhtml))
	      (function (lambda () overduepaymentreminderhtml))
	      (function (lambda () invoicepaidhtml))
	      (function (lambda () invoiceshippedhtml))
	      (function (lambda () invoicecancelledhtml))
	      (function (lambda () invoicerefundedhtml))
	      (function (lambda () gstinvoice1html))
	      (function (lambda () gstinvoice2html))
	      (function (lambda () gstinvoice3html))
	      (function (lambda () gstinvoice4html))
	      (function (lambda () gstinvoice5html))
	      (function (lambda () invoicesettingshtml))
	      (function (lambda () invoicesettingsyaml)))))))


(defun nst-get-cached-invoice-template-func (&key templatenum)
  :documentation "returns the function responsible for invoice email HTML template. Call the returning function to get the HTML."
  (multiple-value-bind (draftemailhtmlfunc invoicepaymenthtmlfunc paymentreminderhtmlfunc overduepaymentreminderhtmlfunc invoicepaidhtmlfunc invoiceshippedhtmlfunc invoicecancelledhtmlfunc invoicerefundedhtmlfunc gstinvoice1htmlfunc gstinvoice2htmlfunc gstinvoice3htmlfunc gstinvoice4htmlfunc gstinvoice5htmlfunc invoicesettingshtmlfunc invoicesettingsyamlfunc) (funcall *NST-INVOICE-TEMPLATES*)
    (case templatenum
      (1 draftemailhtmlfunc)
      (2 paymentreminderhtmlfunc)
      (3 overduepaymentreminderhtmlfunc)
      (4 invoicepaidhtmlfunc)
      (5 invoiceshippedhtmlfunc)
      (6 invoicecancelledhtmlfunc)
      (7 invoicerefundedhtmlfunc)
      (8 invoicepaymenthtmlfunc)
      (9 gstinvoice1htmlfunc)
      (10 gstinvoice2htmlfunc)
      (11 gstinvoice3htmlfunc)
      (12 gstinvoice4htmlfunc)
      (13 gstinvoice5htmlfunc)
      (14 invoicesettingshtmlfunc)
      (15 invoicesettingsyamlfunc))))

;;;;;;;;;;;;;; PRODUCT TEMPLATES ;;;;;;;;;;;;;;;;;;;;;;;;

(defun nst-load-product-templates ()
  :documentation "Load the product templates at startup"
  (let* ((prddetailsforcusthtml  (hhub-read-file *NST-PRDDETAILSFORCUST-TEMPLATEFILE*))
	 (prddetailsforvendhtml  (hhub-read-file *NST-PRDDETAILSFORVEND-TEMPLATEFILE*)))
    (function (lambda ()
      (values
       (function (lambda () prddetailsforcusthtml))
       (function (lambda () prddetailsforvendhtml)))))))

(defun nst-get-cached-product-template-func (&key templatenum)
  :documentation "returns the function responsible for product HTML template. Call the returning function to get the HTML."
  (multiple-value-bind (prddetailsforcusthtmlfunc prddetailsforvendhtmlfunc) (funcall *NST-PRODUCT-TEMPLATES*)
    (case templatenum
      (1 prddetailsforcusthtmlfunc)
      (2 prddetailsforvendhtmlfunc))))

;;;;;;;;;;;;;;;;;;;;;;;ORDER TEMPLATES ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(defun nst-load-order-templates ()
  :documentation "Load the order templates at startup"
  (let* ((ordertemplate1  (hhub-read-file *NST-ORDER-TEMPLATEFILE-1*))
	 (ordertemplate2  (hhub-read-file *NST-ORDER-TEMPLATEFILE-2*)))
    (function (lambda ()
      (values
       (function (lambda () ordertemplate1))
       (function (lambda () ordertemplate2)))))))

(defun nst-get-cached-order-template-func (&key templatenum)
  :documentation "returns the function responsible for order HTML template. Call the returning function to get the HTML."
  (multiple-value-bind (ordertemplate1 ordertemplate2) (funcall *NST-ORDER-TEMPLATES*)
    (case templatenum
      (1 ordertemplate1)
      (2 ordertemplate2))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;CUSTOMER TEMPLATES ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(defun nst-load-customer-templates ()
  :documentation "Load the customer templates at startup"
  (let* ((duplicatecustomertemplate  (hhub-read-file *NST-DUPLICATE-CUSTOMER-TEMPLATEFILE*))
	 (customerprofiletemplate  (hhub-read-file *NST-CUSTOMER-PROFILE-TEMPLATEFILE*)))
    (function (lambda ()
      (values
       (function (lambda () duplicatecustomertemplate))
       (function (lambda () customerprofiletemplate)))))))

(defun nst-get-cached-customer-template-func (&key templatenum)
  :documentation "returns the function responsible for customer HTML template. Call the returning function to get the HTML."
  (multiple-value-bind (duplicatecustomertemplate customerprofiletemplate) (funcall *NST-CUSTOMER-TEMPLATES*)
    (case templatenum
      (1 duplicatecustomertemplate)
      (2 customerprofiletemplate))))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;WAREHOUSE TEMPLATES ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(defun nst-load-warehouse-templates ()
  :documentation "Load the warehouse templates at startup"
  (let* ((warehousedetailspage (hhub-read-file *NST-WAREHOUSE-DETAILS-PAGE*)))
    (function (lambda ()
      (values
       (function (lambda () warehousedetailspage)))))))

(defun nst-get-cached-warehouse-template-func (&key templatenum)
  :documentation "returns the function responsible for warehouse HTML template. Call the returning function to get the HTML."
  (multiple-value-bind (warehousedetailspage) (funcall *NST-WAREHOUSE-TEMPLATES*)
    (case templatenum
      (1 warehousedetailspage))))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;VENDOR PROFILE TEMPLATES ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(defun nst-load-vendor-templates ()
  :documentation "Load the vendor profile templates at startup"
  (let* ((vendorprofilepage (hhub-read-file *NST-VENDOR-PROFILE-PAGE*)))
    (function (lambda ()
      (values
       (function (lambda () vendorprofilepage)))))))

(defun nst-get-cached-vendor-template-func (&key templatenum)
  :documentation "returns the function responsible for vendor HTML template. Call the returning function to get the HTML."
  (multiple-value-bind (vendorprofilepage) (funcall *NST-VENDOR-TEMPLATES*)
    (case templatenum
      (1 vendorprofilepage))))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



;;;;;;;;;;;;;;;;;;EMAIL TEMPLATES ;;;;;;;;;;;;;;;;;;;;;;;;

(defun nst-load-email-templates ()
  :documentation "Read every .html in the email folder ONCE at startup, keyed by bare filename.
The template set is scanned rather than enumerated, so a new mail file is cached without editing a list."
  (let ((alist (mapcar (lambda (path)
			 (cons (file-namestring path) (hhub-read-file (namestring path))))
		       (directory (format nil "~A/*.html" *HHUB-EMAIL-TEMPLATES-FOLDER*)))))
    (function (lambda ()
      (values alist)))))

(defun nst-cached-email-template (filename)
  :documentation "The cached body for FILENAME, or a per-send read when the cache is not up
(REPL, tests, early startup). A cached body is fixed until the image restarts — the cost of caching."
  (or (and *NST-EMAIL-TEMPLATES*
	   (cdr (assoc filename (funcall *NST-EMAIL-TEMPLATES*) :test #'string-equal)))
      (hhub-read-file (format nil "~A/~A" *HHUB-EMAIL-TEMPLATES-FOLDER* filename))))

(defun nst-get-cached-email-template-func (&key templatenum)
  :documentation "Legacy accessor used by the guest-order actor behaviour: returns a function
that returns the body text. Kept so send-order-email-behavior is unchanged."
  (case templatenum
    (1 (lambda () (nst-cached-email-template *HHUB-GUEST-CUST-ORDER-TEMPLATE-FILE*)))))








;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;; Nine Stores GLOBAL BUSINESS FUNCTIONS ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun hhub-register-business-function (name funcsymbol)
:documentation "This function registers a new business function and adds it to the *HHUBGLOBALBUSINESSFUNCTIONS-HT* Hash Table. It should conform to naming convention com.hhub.businessfunction*"
  (multiple-value-bind (fname) (ppcre:scan "com.hhub.businessfunction.*" name)
    (when fname
      (multiple-value-bind (fsymbol) (ppcre:scan "com-hhub-businessfunction-*" funcsymbol)
	(when fsymbol
	  (setf (gethash name  *HHUBGLOBALBUSINESSFUNCTIONS-HT*) funcsymbol))))))


(defun hhub-execute-business-function (name params) 
  :documentation "This is a general business function adapter for HHub. It takes parameters in a association list"
(handler-case 
    (let ((funcsymbol (gethash name *HHUBGLOBALBUSINESSFUNCTIONS-HT*)))
      (if (null funcsymbol) (error 'hhub-business-function-error :errstring "Business function not registered"))
      (multiple-value-bind (returnvalues exception) (funcall (intern  (string-upcase funcsymbol) :hhub) params)
	;Return a list of return values and exception as nil. 
	(list returnvalues exception)))
  (hhub-business-function-error (condition)
    (list nil (format nil "HHUB Business Function error triggered in Function - ~A. Error: ~A" (string-upcase name) (getExceptionStr condition))))
  ; If we get any general error we will not throw it to the upper levels. Instead set the exception and log it. 
  (error (c)
    (let ((exceptionstr (format nil  "HHUB General Business Function Error: ~A  ~a~%" (string-upcase name) c)))
      (with-open-file (stream *HHUBBUSINESSFUNCTIONSLOGFILE* 
			   :direction :output
			   :if-exists :supersede
			   :if-does-not-exist :create)
	(format stream "~A" exceptionstr))
      (list nil (format nil "HHUB General Business Function Error. See logs for more details."))))))



(defun hhub-init-business-functions ()
  (hhub-register-business-function "com.hhub.businessfunction.bl.getpushnotifysubscriptionforvendor" "com-hhub-businessfunction-bl-getpushnotifysubscriptionforvendor")
;;  (hhub-register-business-function "com.hhub.businessfunction.tempstorage.getpushnotifysubscriptionforvendor" "com-hhub-businessfunction-tempstorage-getpushnotifysubscriptionforvendor")
  (hhub-register-business-function "com.hhub.businessfunction.db.getpushnotifysubscriptionforvendor" "com-hhub-businessfunction-db-getpushnotifysubscriptionforvendor")
  ;; Business functions for Creating Push Notify Subscription for Vendor 
  (hhub-register-business-function "com.hhub.businessfunction.bl.createpushnotifysubscriptionforvendor" "com-hhub-businessfunction-bl-createpushnotifysubscriptionforvendor")
  (hhub-register-business-function "com.hhub.businessfunction.tempstorage.createpushnotifysubscriptionforvendor" "com-hhub-businessfunction-tempstorage-createpushnotifysubscriptionforvendor")
  (hhub-register-business-function "com.hhub.businessfunction.db.createpushnotifysubscriptionforvendor" "com-hhub-businessfunction-db-createpushnotifysubscriptionforvendor"))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;; NINE STORES GLOBAL BUSINESS FUNCTIONS END ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;; EXPERIMENTING WITH DOMAIN DRIVEN DESIGN ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; 🚨 initBusinessContexts USED TO BE DEFINED HERE, AND IT COULD NOT BE. The generic
;;; and its one method SPECIALIZE ON BusinessServer, which is defined in
;;; core/hhub-bl-ent.lisp — and the build order is `:serial t` with no :module forms, so
;;; dod-ini-sys (component 13) loads BEFORE hhub-bl-ent (component 22). A method's
;;; specializer is installed at LOAD time, so a cold `(ql:quickload :nstores)` aborted
;;; with
;;;     There is no class named COM.NSTORES.APP::BUSINESSSERVER
;;; leaving startup/load.lisp's (start-das) unreached — the application came up with NO
;;; ACCEPTOR. (initBusinessServer below still CALLS it, at runtime, which is fine: by then
;;; hhub-bl-ent has loaded.)
;;;
;;; IT WAS MOVED TO hhub-bl-ent.lisp, NEXT TO THE CLASSES IT SPECIALIZES ON, rather than
;;; moving hhub-bl-ent earlier. That was tried first and it BROKE THE LEGACY READS:
;;; hhub-bl-ent uses the with-bo-knowledge-check macro, which is defined in
;;; core/nst-bl-beltrusys.lisp (component 21), so loading hhub-bl-ent before it compiled
;;; that use as a FUNCTION CALL whose arguments include the macro's own `payload` binding —
;;; giving "The variable PAYLOAD is unbound" on every successful legacy read, and taking
;;; the vendor UI's invoice pages and the public invoice page down with it.
;;;
;;; The order is therefore: beltrusys (macro) → hhub-bl-ent (classes + the method) →
;;; and dod-ini-sys keeps only its runtime CALL.


    
(defun initBusinessServer ()
  (let ((business-server  (make-instance 'BusinessServer)))
    (setf (slot-value business-server 'ipaddress) "127.0.0.1") ;; Not useful Today. May be on future.
    (setf (slot-value business-server 'name) "NineStores")
    (setf (slot-value business-server 'id)  (format nil "~A" (uuid:make-v1-uuid )))
    (setf (slot-value business-server 'BusinessContexts) (initBusinessContexts business-server (list "vendorsite" "compadminsite")))
    business-server))


(defun deleteBusinessServer ()
  (let ((businesscontexts (slot-value *HHUBBUSINESSSERVER* 'BusinessContexts)))
    (loop for bc in businesscontexts do
      (let ((name (slot-value bc 'name)))
	(deletebusinesscontext *HHUBBUSINESSSERVER* name))) 
    (setf *HHUBBUSINESSSERVER* NIL)
    (sb-ext:gc :full t)))



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;; EXPERIMENTING WITH DOMAIN DRIVEN DESIGN -- END  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

  
