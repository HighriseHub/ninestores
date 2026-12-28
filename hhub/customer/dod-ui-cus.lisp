;;; dod-ui-cus.lisp
;;;
;;; Copyright (c) 2026 Nine Stores. All rights reserved.
;;;
;;; Distributed under the MIT License. See LICENSE file in the project root.

;; -*- mode: common-lisp; coding: utf-8 -*-
(in-package :nstores)
(clsql:file-enable-sql-reader-syntax)

(defun dod-controller-customer-address  ()
  (with-cust-session-check
    (let* ((path (hunchentoot:script-name hunchentoot:*request*))
           ;; extract last 10 digits
           (phone (cl-ppcre:register-groups-bind (num)
                      ("([0-9]{10})$" path)
                    num))
	   (jsondata
	     (dispatch-route :customer/read (list :phone phone :company (get-login-customer-company)) :trans-func-name "com-hhub-transaction-customer-address" :request-uri (hunchentoot:request-uri*) :output-type 'json)))
    (logiamhere (format nil "~A" jsondata))
      (setf (hunchentoot:content-type*) "application/json; charset=utf-8")
      (setf (hunchentoot:return-code*) 200)
      jsondata)))
    
(defun display-products-carousel (numitems products)
 (let ((prdcount (length products)))
  (cl-who:with-html-output (*standard-output* nil)      
    (:section :class "carousel-container" :id "carousel-container"
	      (:div :class "carousel-wrapper"
		    (:div :class "hhubcarousel"
			  (loop for i from 1 to numitems do 
			    (let* ((k (random prdcount))
				   (prd (nth k products))
				   (prd-id (slot-value prd 'row-id))
				   (image (slot-value prd 'prd-image-path)))
			      (cl-who:htm
			       (:a :href (format nil "/hhub/prddetailsforcust?id=~A" prd-id) :style "display: contents;" (:img :id (format nil "slide~d" i) :src image))))))
		    (:div :class "hhubcarousel-nav"
			  (loop for i from 1 to numitems  do
			    (cl-who:htm
			     (:a :class "carousel-slide" :id (format nil "slidelink~A" i)  :href (format nil "#slide~A" i)))))))
    (:hr))))

(defun display-prdcatg-carousel (numitems categories)
  (let ((catgcount (length categories)))
    (cl-who:with-html-output (*standard-output* nil)      
      (:section :class "carousel-container" :id "carousel-container"
		(:div :class "carousel-wrapper"
		      (:div :class "hhubcarousel"
			    (loop for i from 1 to numitems do 
			      (let* ((k (random catgcount))
				     (catg (nth k categories))
				     (catg-id (slot-value catg 'row-id))
				     (catg-name (slot-value catg 'catg-name)))
				     ;;(image (slot-value catg 'catg-image-path)))
				(cl-who:htm
				 (:a :href (format nil "/hhub/dodproductsbycatg?id=~A" catg-id) :style "display: contents;" (:img :id (format nil "slide~d" i) :src "" :alt catg-name))))))
		      (:div :class "hhubcarousel-nav"
			    (loop for i from 1 to numitems  do
			      (cl-who:htm
			       (:a :class "carousel-slide" :id (format nil "slidelink~A" i)  :href (format nil "#slide~A" i))))))))))
    


(defun save-temp-guest-customer (name address city state zip phone email company)
  (let ((temp-customer (make-instance 'DOD-CUST-PROFILE
				      :row-id (get-login-customer-id))))
    (setf (slot-value temp-customer 'name) name)
    (setf (slot-value temp-customer 'address) address)
    (setf (slot-value temp-customer 'city) city)
    (setf (slot-value temp-customer 'state) state)
    (setf (slot-value temp-customer 'zipcode) zip)
    (setf (slot-value temp-customer 'phone) phone)
    (setf (slot-value temp-customer 'email) email)
    (setf (slot-value temp-customer 'company) company)
    (setf (hunchentoot:session-value :temp-guest-customer) temp-customer)))

(defun render-pickup-only-page (modelfunc)
  (multiple-value-bind (vaddress vcity vzipcode vphone currsymbol shopcart-total)
      (funcall modelfunc)
    (with-html-card
        (:title "Pickup In Store"
         :image-src "/img/PickupInStore.jpg"
         :image-alt "Pickup In Store"
         :image-style "width: 300px; height: 300px; object-fit: cover; border-radius: .5rem;")
      (cl-who:htm
       (:div :class "text-center p-3"
             (:h4 :class "fw-semibold mb-2 text-primary" "Pick Up Your Order In-Store")
             (:p :class "text-muted mb-1"
                 (cl-who:str (format nil "Address: ~A, ~A, ~A" vaddress vcity vzipcode)))
             (:p :class "text-muted"
                 (cl-who:str (format nil "Phone: ~A" vphone)))
             (:div :class "mt-3 border-top pt-3"
                   (:p :class "fw-semibold"
                       (cl-who:str (format nil "Cost of Items: ~A ~$" currsymbol shopcart-total)))
                   (:p "Shipping Charges: Free (Pickup Only)")
                   (:h5 :class "text-success mt-2"
                         (cl-who:str (format nil "Total: ~A ~$" currsymbol shopcart-total))))
             (:div :class "mt-3"
                   (:i :class "fa-solid fa-store fa-2x text-primary")))))))



;; Assuming the existence of these rendering functions
(defun render-free-shipping-page (modelfunc)
  (multiple-value-bind (currsymbol freeshipminorderamt)
      (funcall modelfunc)
    (with-html-card
        (:title "Free Shipping"
         :image-src (format nil "/img/~A" *HHUBFREESHIPPINGIMG*)
         :image-alt "Free Shipping"
         :image-style "width: 300px; height: 300px; object-fit: cover; border-radius: .5rem;")
      (cl-who:htm
       (:div :class "text-center p-3"
             (:h4 :class "text-success fw-bold mb-3" "You’ve unlocked FREE Shipping!")
             (:p :class "text-muted"
                 (cl-who:str (format nil "Your order exceeds ~A ~$. Enjoy FREE delivery on all items."
                                     currsymbol freeshipminorderamt)))
             (:div :class "mt-3"
                   (:i :class "fa-solid fa-truck-fast fa-2x text-success")))))))

(defun render-standard-shipping-page (modelfunc)
  (multiple-value-bind (freeshipenabled freeshipminorderamt shipping-cost currsymbol goods-subtotal delivery-display)
      (funcall modelfunc)
    ;; ⚠ SHIPPING-COST IS DELIBERATELY UNUSED ON THIS PAGE. It is the value the TOTAL ARITHMETIC may add —
    ;; 0 in B2B, because the delivery is one of the lines — while what the customer PAYS, and therefore what
    ;; this summary must show and add up, is DELIVERY-DISPLAY. Using the arithmetic value here is what put
    ;; "Shipping Charges ₹120.00" beside a Total that had added 0.
    (declare (ignore shipping-cost))
    (with-html-card
        (:title "Standard Shipping"
         :image-src "/img/StandardShipping.jpg"
         :image-alt "Standard Shipping"
         :image-style "width: 300px; height: 300px; object-fit: cover; border-radius: .5rem;")
      (cl-who:htm
       (:div :class "text-center p-3"
             (:h5 :class "text-secondary fw-semibold mb-3" "Order Summary")
             (:div :class "d-flex justify-content-between border-bottom pb-2 mb-2"
                   (:span "Cost of Items:")
                   (:span :class "fw-semibold"
                          (cl-who:str (format nil "~A ~$" currsymbol goods-subtotal))))
             (:div :class "d-flex justify-content-between border-bottom pb-2 mb-2"
                   (:span "Shipping Charges:")
                   (:span :class "fw-semibold"
                          (cl-who:str (format nil "~A ~$" currsymbol delivery-display))))
             (:div :class "d-flex justify-content-between mt-3"
                   (:span :class "fw-bold text-success"
                          ;; ⚠ SUBTOTAL + THE DELIVERY THE CUSTOMER PAYS, not + the total-arithmetic value:
                          ;; in B2B the charge is already inside the total (shipping-cost is 0 for exactly
                          ;; that reason), so the old sum showed parts that did not add up to the Total.
                          (cl-who:str (format nil "Total: ~A ~$" currsymbol (+ goods-subtotal delivery-display)))))
             (when (equal freeshipenabled "Y")
               (if (< goods-subtotal freeshipminorderamt)
                   (cl-who:htm
                    (:p :class "text-warning mt-3 fw-semibold"
                        (cl-who:str (format nil "Shop for ~A ~$ more for FREE shipping!"
                                            currsymbol (- freeshipminorderamt goods-subtotal)))))
                   (cl-who:htm
                    (:p :class "text-success mt-3 fw-semibold"
                        "Congratulations! You qualify for FREE shipping!")))))))))


;; This is a pure function.
(defun display-cust-shipping-costs-widget (goods-subtotal shipping-options storepickupenabled vendor freeshipenabled company)
  :description "The display-cust-shipping-costs-widget function generates an HTML widget for displaying shipping costs, allowing users to choose between shipping or store pickup. It dynamically updates cost information and visibility based on user interactions"
  (let* ((vaddress (address vendor))
         (vcity (city vendor))
         (vzipcode (zipcode vendor))
         (vphone (phone vendor))
         (vshipping-enabled (slot-value vendor 'shipping-enabled))
         ;; ⚠ TWO VALUES, TWO JOBS. SHIPPING-COST is what the TOTAL may add: the charge when it is still a
        ;; charge (B2C) and 0 when the delivery is one of the LINES (B2B — shopcart-total already has it).
        ;; DELIVERY-DISPLAY is what the customer is SHOWN. Conflating them added the delivery twice here.
        ;;
        ;; 🚨 AND A THIRD VALUE IS NEEDED TO KNOW WHETHER DELIVERY IS *FREE*: (nth 0 SHIPPING-OPTIONS) — the
        ;; charge `calculate-shipping-cost-for-order` decided, since SHIPLST is (COST OPTIONS MINIMUM PAGE).
        ;; It is 0 ONLY when the server's own rule found the order eligible. The STORED "shipping-cost" is
        ;; the post-delivery-line bookkeeping value, and reading ITS zero as "free" is what put the FREE
        ;; shipping page beside a ₹120 charge: MEASURED with a GSTIN on 2 × product 75 — items ₹1496.24,
        ;; delivery ₹120, total ₹1616.24 — the page said "You've unlocked FREE Shipping!" because the
        ;; delivery had become a line (0 for the arithmetic) and `shopcart-total` had become 1616.24, which
        ;; the OLD threshold test then read as "over ₹1500". The charge was right in both scenarios; only
        ;; the page lied. The threshold is the SERVER's to test (it uses >= and tests the GOODS, before the
        ;; delivery line exists) — see the two-scenario report in knowledge/gst-tax-jurisdiction-CONTEXT.md.
        (server-cost (float (or (nth 0 shipping-options) 0.0)))
        (shipping-cost (let ((stored (gethash "shipping-cost" (get-cust-order-params))))
                         (if stored stored server-cost)))
        (delivery-display (or (gethash "delivery-gross" (get-cust-order-params)) shipping-cost))
         ;; the MINIMUM is TEXT here, never a test — and it must not be NIL either, or `(> total NIL)` is a
         ;; TYPE-ERROR that kills the whole shipping page (measured).
         (freeshipminorderamt (or (nth 2 shipping-options) 0.0))
	 (freeshippingapplied (equal freeshipenabled "Y"))
	 (currsymbol (get-currency-html-symbol (get-account-currency company))))
    (cl-who:with-html-output (*standard-output* nil)
	(with-html-div-row
	  (with-html-div-col-12 (:hr)))
	(when (and (equal vshipping-enabled "Y") (equal storepickupenabled "Y")) ;; (> shipping-cost 0))
          (cl-who:htm
	   (:div :class "custom-control custom-switch"
		 (:input :type "checkbox" :class "custom-control-input" :id "idstorepickup" :name "storepickup" :value "N"
			 :onclick (parenscript:ps (togglepickupinstore)) :tabindex "1")
		 (:label :class "custom-control-label" :for "idstorepickup" "Pickup In Store"))))
	(with-html-div-row :id "costwithshipping" :class "shipping-cost-section"
	  (with-html-div-col-12
	    (cond
	      ;; Standard Shipping — the SERVER's cost is what decides, not the post-line bookkeeping zero
	      ((and (equal vshipping-enabled "Y") (> server-cost 0))
	       (render-standard-shipping-page (lambda () (values freeshipenabled freeshipminorderamt shipping-cost currsymbol goods-subtotal delivery-display))))
	      ;; Free Shipping — the server decided it, and its cost is 0 for that reason
	      ((and (equal vshipping-enabled "Y") (= server-cost 0) freeshippingapplied)
	       (render-free-shipping-page (lambda () (values currsymbol freeshipminorderamt))))
	      ;; Pickup in Store only
	      ((equal vshipping-enabled "N")
	       (render-pickup-only-page (lambda () (values vaddress vcity vzipcode vphone currsymbol goods-subtotal))))
	      ;; ⚠ NO ARM USED TO MATCH when shipping was enabled, the cost was 0 and free shipping was not
	      ;; configured — and then this whole section rendered NOTHING. The standard page is the honest
	      ;; fallback: it shows the charge (0.00) and the totals, rather than leaving a hole in the page.
	      (t
	       (render-standard-shipping-page (lambda () (values freeshipenabled freeshipminorderamt shipping-cost currsymbol goods-subtotal delivery-display)))))))
      (with-html-div-row :id "costwithoutshipping" :style "display: none;" :class "shipping-cost-section"
	(with-html-div-col-12
	  (:br)
	  (render-pickup-only-page (lambda () (values vaddress vcity vzipcode vphone currsymbol goods-subtotal)))))
      (:script "function togglepickupinstore() {
    const storepickup = document.getElementById('idstorepickup');

    if (storepickup.checked) {
        storepickup.value = \"Y\"; // set value to Y
        $('#costwithoutshipping').show();
        $('#costwithshipping').hide();
    } else {
        storepickup.value = \"N\"; // set value to N
        $('#costwithoutshipping').hide();
        $('#costwithshipping').show();
    }
}"))))


(defun dod-controller-customer-payment-methods-page ()
  (with-cust-session-check
    (with-mvc-ui-page "Customer Payment Methods" #'create-model-for-customerpaymentmethodspage #'create-widgets-for-customerpaymentmethodspage :role :customer)))


(defun create-widgets-for-customerpaymentmethodspage (modelfunc)
  (multiple-value-bind
        (cust-type lstcount vendor-list customer custcomp singlevendor-p
         vpayapikey-p vupiid-p phone codenabled upienabled payprovidersenabled
         walletenabled paylaterenabled shipping-cost shopcart-total totalbeforetax
         delivery-display)
      (funcall modelfunc)
    (let ((widget1
           (function
            (lambda ()
              ;; Breadcrumb navigation
              (with-customer-breadcrumb
                (:li :class "breadcrumb-item"
                     (:a :href "dodcustshopcart" "Cart"))
                (:li :class "breadcrumb-item"
                     (:a :href "dodcustordershipaddrpage" "Address"))
                (:li :class "breadcrumb-item active"
                     :aria-current "page"
                     "Payment")))))
          ;; Order summary card
          (widget2
           (function
            (lambda ()
              (cl-who:with-html-output (*standard-output* nil)
                (with-html-div-row :class "justify-content-center"
                  (with-html-div-col-12
                    (:div :class "card shadow-sm border-0 mb-4"
                          (:div :class "card-body p-4"
                                (:h4 :class "card-title text-center text-primary fw-bold mb-3"
                                     "Order Summary")
                                (:ul :class "list-group list-group-flush text-start mb-3"
                                     (:li :class "list-group-item d-flex justify-content-between align-items-center"
                                          "Amount Before Tax"
                                          (:span :class "fw-semibold"
                                                 (cl-who:str (format nil "~$" totalbeforetax))))
                                     (:li :class "list-group-item d-flex justify-content-between align-items-center"
                                          "Amount After Tax (GST)"
                                          (:span :class "fw-semibold"
                                                 (cl-who:str (format nil "~$" shopcart-total))))
                                     (:li :class "list-group-item d-flex justify-content-between align-items-center"
                                          "Shipping Cost"
                                          (:span :class "fw-semibold"
                                                 (cl-who:str (format nil "~$" delivery-display)))))
                                (:div :class "d-flex justify-content-between align-items-center mt-3 pt-3 border-top"
                                      (:h4 :class "text-success fw-bold mb-0" "Total Amount:")
                                      (:h4 :class "text-success fw-bold mb-0"
                                            (cl-who:str (format nil "~$" (+ shopcart-total shipping-cost)))))
                                (:div :class "text-center mt-4"
                                      (:h5 :class "fw-semibold text-secondary"
                                           "Select a Payment Method Below"))))))))))

	  ;; Payment method accordion
	  (widget3 (function (lambda ()
		     (if (> lstcount 0)
			 (custpaymentmethods
			  (function (lambda ()
			    (values cust-type vendor-list customer custcomp phone singlevendor-p vpayapikey-p vupiid-p codenabled upienabled payprovidersenabled walletenabled paylaterenabled)))))))))
       (list widget1 widget2 widget3))))






(defun create-model-for-customerpaymentmethodspage ()
  (let* ((lstshopcart (hunchentoot:session-value :login-shopping-cart))
	 (lstcount (length lstshopcart))
	 (orderparams-ht (get-cust-order-params))
	 (shipping-cost (gethash "shipping-cost" orderparams-ht))
	 ;; ⚠ TWO VALUES, TWO JOBS: shipping-cost is 0 because the charge is one of the LINES (the totals
	 ;; already include it — adding it again would double it); THIS is what the customer is shown.
	 (delivery-display (or (gethash "delivery-gross" orderparams-ht) shipping-cost))
	 (shopcart-total (gethash "shopcart-total" orderparams-ht))
	 (totalbeforetax (gethash "totalbeforetax" orderparams-ht))
	 (cust-type (get-login-customer-type))
	 (vendor-list (get-shopcart-vendorlist lstshopcart))
	 (singlevendor-p (if (= (length vendor-list) 1) T NIL))
	 (singlevendor (first vendor-list))
	 (vendoraddress (slot-value singlevendor 'address))
	 (customer (get-login-customer))
	 (custcomp (get-login-customer-company))
	 ;;(wallet-balance (slot-value (get-cust-wallet-by-vendor customer (first vendor-list) custcomp) 'balance))
	 (storepickup (hunchentoot:parameter "storepickup"))
	 (orderparams-ht (get-cust-order-params)) 
	 (phone (gethash "phone" orderparams-ht))
	 (vpayapikey-p (if singlevendor-p (when (slot-value singlevendor 'payment-api-key) t)))
	 (vupiid-p (if singlevendor-p (when (slot-value singlevendor 'upi-id) t)))
	 (adapter (make-instance 'VPaymentMethodsAdapter))
	 (requestmodel (make-instance 'VPaymentMethodsRequestModel
				      :company custcomp
				      :vendor singlevendor))
	 (vpaymentmethods (processreadrequest adapter requestmodel)))

    (when (and storepickup (equal storepickup "N"))
      (setf (gethash "orderpickupinstore" orderparams-ht) "N"))
      
    (when (and storepickup (equal storepickup "Y"))
      (setf (gethash "shipping-cost" orderparams-ht) 0.00)
      (setf shipping-cost 0.00)
      (setf (gethash "orderpickupinstore" orderparams-ht) "Y")
      (setf (gethash "vendoraddress" orderparams-ht) vendoraddress)
      (save-cust-order-params orderparams-ht)) 
    ;; create a list of all the required data points or create a model and return it. 
    (lambda ()
      (with-slots (codenabled upienabled payprovidersenabled walletenabled paylaterenabled) vpaymentmethods
	;; ⚠ delivery-display IS RETURNED, not merely bound here: the WIDGETS are a separate function that
	;; receives only these values, and using a model-local in them is an UNBOUND-VARIABLE at render time
	;; (measured — the payment page threw exactly that).
	(values cust-type lstcount vendor-list customer custcomp singlevendor-p vpayapikey-p vupiid-p phone codenabled upienabled payprovidersenabled walletenabled paylaterenabled shipping-cost shopcart-total totalbeforetax delivery-display)))))



(defun create-prepaid-wallet-widget (customer cust-type vendor-list custcomp walletenabled)
  (lambda ()
    (let ((itembodyhtml
	    (cl-who:with-html-output (*standard-output* nil)
	      (:li :class "list-group-item"  
		   (when (and (equal cust-type "STANDARD") (equal walletenabled "Y"))
		     (cl-who:htm
		      (with-html-div-row
			(with-html-div-col
			  (:h5 (:u "Prepaid Wallet Balance"))))
		      (mapcar (lambda (vendor)
				(let* ((wallet (get-cust-wallet-by-vendor customer vendor custcomp))
				       (wallet-balance (slot-value wallet 'balance))
				       (vendorname (slot-value vendor 'name)))
				  (cl-who:htm
				   (with-html-div-row
				     (with-html-div-col
				       (:h6 (cl-who:str (format nil "Vendor - ~A" vendorname))))
				     (with-html-div-col
				       (:span  :style "color:blue" (cl-who:str (format nil "~d" wallet-balance)))))))) vendor-list)
		      (with-html-form "form-standardcustpaymentmode" "dodcustshopcartro"
			(with-html-input-text-hidden "paymentmode" "PRE")
			(:input :type "submit"  :class "btn btn-primary btn-lg" :value "Prepaid Checkout"))))))))
      (values itembodyhtml))))

(defun create-cash-on-delivery-widget (phone codenabled)
  (lambda ()
    (let* ((idcodpaymentevent (format nil "idcodpaymentevent~A" (gensym)))
	   (itembodyhtml 
	     (cl-who:with-html-output (*standard-output* nil)
	       (:li :class "list-group-item"  
		    (when (equal codenabled "Y")
		      (cl-who:htm
		       (with-catch-submit-event idcodpaymentevent
			 (:div :class "list-group col-sm-6 col-md-6 col-lg-6 col-xs-12"
			       (with-html-form "form-custpaymentmode" "dodcustshopcartotpstep"
				 (with-html-input-text-hidden "paymentmode" "COD")
				 (with-html-input-text-hidden "phone" phone)
				 (:input :type "submit" :class "btn btn-primary btn-lg" :value "Cash On Delivery"))))))))))
      (values itembodyhtml))))
  

(defun create-upi-payment-widget (vupiid-p upienabled)
  (lambda ()
    (let* ((itembodyhtml
	    (cl-who:with-html-output (*standard-output* nil)
	      (:li :class "list-group-item"    
		   (when (and vupiid-p (equal upienabled "Y")) 
		     (cl-who:htm
		      (:div :class "list-group col-sm-6 col-md-6 col-lg-6 col-xs-12"
			    (with-html-form "form-standardcustpaymentmode" "hhubcustorderupipage"
			      (with-html-input-text-hidden "paymentmode" "UPI")
			      (:input :type "submit"  :class "btn btn-primary btn-lg" :value "UPI Payment")))))))))
      (values itembodyhtml))))
  

(defun create-payment-gateway-widget (singlevendor-p vpayapikey-p payprovidersenabled)
  (lambda ()
    (let ((itembodyhtml
	    (cl-who:with-html-output (*standard-output* nil)
	      (:li :class "list-group-item"  
		   (when (and (equal payprovidersenabled "Y")
			      singlevendor-p vpayapikey-p)
		     (cl-who:htm
		      (:div :class "list-group col-sm-6 col-md-6 col-lg-6 col-xs-12"
			    (with-html-form "form-standardcustpaymentmode" "dodcustshopcartro"
			      (with-html-input-text-hidden "paymentmode" "OPY")
			      (:input :type "submit"  :class "btn btn-primary btn-lg" :value "Payment Gateway")))))))))
	  (values itembodyhtml))))
  

;; This is not a pure function as it talks to the database.  
(defun custpaymentmethods (vpmsettingsfunc)
  "Render the available payment method widgets dynamically using Bootstrap 5.3 accordion.
Only shows sections based on availability flags and customer type."
  (multiple-value-bind (cust-type vendor-list customer custcomp phone singlevendor-p
                                  vpayapikey-p vupiid-p codenabled upienabled payprovidersenabled walletenabled) (funcall vpmsettingsfunc)
    ;; Create available widgets based on feature flags
    (let* ((accordion-items '())
           (show-wallet (and (equal cust-type "STANDARD") walletenabled))
           (show-cod codenabled)
           (show-upi upienabled)
           (show-gateway payprovidersenabled)
           (wallet-widget (when show-wallet
                            (create-prepaid-wallet-widget customer cust-type vendor-list custcomp walletenabled)))
           (cod-widget (when show-cod
                         (create-cash-on-delivery-widget phone codenabled)))
           (upi-widget (when show-upi
                         (create-upi-payment-widget vupiid-p upienabled)))
           (gateway-widget (when show-gateway
                             (create-payment-gateway-widget singlevendor-p vpayapikey-p payprovidersenabled))))

      ;; Build accordion items list in order
      (when show-wallet (push 'wallet accordion-items))
      (when show-cod (push 'cod accordion-items))
      (when show-upi (push 'upi accordion-items))
      (when show-gateway (push 'gateway accordion-items))
      (setq accordion-items (reverse accordion-items))

      (if (null accordion-items)
          ;; Fallback message if no payment options are available
          (cl-who:with-html-output (*standard-output* nil)
            (:div :class "alert alert-warning text-center mt-4"
                  "No payment methods are currently available. Please contact support."))
          
          ;; Render accordion with available options
          (cl-who:with-html-output (*standard-output* nil)
            (:div :class "accordion mt-3" :id "paymentAccordion"

                  ;; 💰 Wallet Payment
                  (when show-wallet
                    (cl-who:htm
                     (:div :class "accordion-item"
                           (:h2 :class "accordion-header" :id "headingWallet"
                                 (:button :class (format nil "accordion-button fw-semibold ~A"
                                                         (if (eq (car accordion-items) 'wallet) "" "collapsed"))
                                          :type "button"
                                          :data-bs-toggle "collapse"
                                          :data-bs-target "#collapseWallet"
                                          :aria-expanded (if (eq (car accordion-items) 'wallet) "true" "false")
                                          :aria-controls "collapseWallet"
                                          "💰 Wallet Payment"))
                           (:div :id "collapseWallet"
                                 :class (format nil "accordion-collapse collapse ~A"
                                                (if (eq (car accordion-items) 'wallet) "show" ""))
                                 :aria-labelledby "headingWallet"
                                 :data-bs-parent "#paymentAccordion"
                                 (:div :class "accordion-body"
                                       (funcall wallet-widget))))))

                  ;; 📦 Cash On Delivery
                  (when show-cod
                    (cl-who:htm
                     (:div :class "accordion-item"
                           (:h2 :class "accordion-header" :id "headingCOD"
                                 (:button :class (format nil "accordion-button fw-semibold ~A"
                                                         (if (and (not show-wallet)
                                                                  (eq (car accordion-items) 'cod)) "" "collapsed"))
                                          :type "button"
                                          :data-bs-toggle "collapse"
                                          :data-bs-target "#collapseCOD"
                                          :aria-expanded (if (and (not show-wallet)
                                                                  (eq (car accordion-items) 'cod)) "true" "false")
                                          :aria-controls "collapseCOD"
                                          "📦 Cash on Delivery"))
                           (:div :id "collapseCOD"
                                 :class (format nil "accordion-collapse collapse ~A"
                                                (if (and (not show-wallet)
                                                         (eq (car accordion-items) 'cod)) "show" ""))
                                 :aria-labelledby "headingCOD"
                                 :data-bs-parent "#paymentAccordion"
                                 (:div :class "accordion-body"
                                       (funcall cod-widget))))))

                  ;; 📱 UPI Payment
                  (when show-upi
                    (cl-who:htm
                     (:div :class "accordion-item"
                           (:h2 :class "accordion-header" :id "headingUPI"
                                 (:button :class (format nil "accordion-button fw-semibold ~A"
                                                         (if (and (not show-wallet)
                                                                  (not show-cod)
                                                                  (eq (car accordion-items) 'upi)) "" "collapsed"))
                                          :type "button"
                                          :data-bs-toggle "collapse"
                                          :data-bs-target "#collapseUPI"
                                          :aria-expanded (if (and (not show-wallet)
                                                                  (not show-cod)
                                                                  (eq (car accordion-items) 'upi)) "true" "false")
                                          :aria-controls "collapseUPI"
                                          "📱 UPI Payment"))
                           (:div :id "collapseUPI"
                                 :class (format nil "accordion-collapse collapse ~A"
                                                (if (and (not show-wallet)
                                                         (not show-cod)
                                                         (eq (car accordion-items) 'upi)) "show" ""))
                                 :aria-labelledby "headingUPI"
                                 :data-bs-parent "#paymentAccordion"
                                 (:div :class "accordion-body"
                                       (funcall upi-widget))))))

                  ;; 💳 Online Payment Gateway
                  (when show-gateway
                    (cl-who:htm
                     (:div :class "accordion-item"
                           (:h2 :class "accordion-header" :id "headingGateway"
                                 (:button :class (format nil "accordion-button fw-semibold ~A"
                                                         (if (and (not show-wallet)
                                                                  (not show-cod)
                                                                  (not show-upi)
                                                                  (eq (car accordion-items) 'gateway)) "" "collapsed"))
                                          :type "button"
                                          :data-bs-toggle "collapse"
                                          :data-bs-target "#collapseGateway"
                                          :aria-expanded (if (and (not show-wallet)
                                                                  (not show-cod)
                                                                  (not show-upi)
                                                                  (eq (car accordion-items) 'gateway)) "true" "false")
                                          :aria-controls "collapseGateway"
                                          "💳 Online Payment Gateway"))
                           (:div :id "collapseGateway"
                                 :class (format nil "accordion-collapse collapse ~A"
                                                (if (and (not show-wallet)
                                                         (not show-cod)
                                                         (not show-upi)
                                                         (eq (car accordion-items) 'gateway)) "show" ""))
                                 :aria-labelledby "headingGateway"
                                 :data-bs-parent "#paymentAccordion"
                                 (:div :class "accordion-body"
                                       (funcall gateway-widget))))))))))))




(defun accordion-example1 ()
  (let ((itembodyhtml 
	  (cl-who:with-html-output (*standard-output* nil)
	    (:h2 "Testing Testing")
	    (:strong "This is strong text. This is strong text")))
	(id "idaccordionexample1")
	(buttontext "Strong Text"))
    (values id buttontext itembodyhtml)))

(defun accordion-example2 ()
  (let ((itembodyhtml 
	  (cl-who:with-html-output (*standard-output* nil)
	    (:h2 "Testing Testing")
	    (:strong "This is strong text. This is strong text")))
	(id "idaccordionexample2")
	(buttontext "Strong Text"))
    (values id buttontext itembodyhtml)))

(defun hhub-controller-get-shipping-rate ()
  (let* ((pincode (hunchentoot:parameter "pincode"))
	   (params nil)
	   (addressadapter (make-instance 'Address-Adapter))
	   (presenter (make-instance 'Address-Presenter))
	   (jsonview (make-instance 'JSONView)))
      
      (setf params (acons "pincode" pincode params))
      (render jsonview (createviewmodel presenter (processrequest addressadapter params)))))


(defun hhub-controller-pincode-check ()
  (let* ((pincode (parse-integer (hunchentoot:parameter "pincode")))
	 (params nil)
	 (addressadapter (make-instance 'Address-Adapter))
	 (presenter (make-instance 'Address-Presenter))
	 (jsonview (make-instance 'JSONView)))
    (setf params (acons "pincode" pincode params))
    (render jsonview (createviewmodel presenter (processrequest addressadapter params)))))
  
  
(defmethod Render ((view JSONView) (viewmodel AddressViewModel))
  (let* ((templist '())
	 (appendlist '())
	 (mylist '())
	 (locality (slot-value viewmodel 'locality))
	 (city (slot-value viewmodel 'city))
	 (state (slot-value viewmodel 'state)))

    (if (and 
	     (not (null locality))
	     (not (null city))
	     (not (null state)))
      (progn
	(setf templist (acons "locality" (format nil "~A" locality) templist))
	(setf templist (acons "city" (format nil "~A" city) templist))
	(setf templist (acons "state" (format nil "~A" state) templist))
	(setf appendlist (append appendlist (list templist)))
	(setf mylist (acons "result" appendlist mylist))
	(setf mylist (acons "success" 1 mylist)))
      ;;else 
    (setf mylist (acons "success" 0 mylist)))
    (let ((jsondata (json:encode-json-to-string mylist)))
      (setf (slot-value view 'jsondata) jsondata)
      ;; return jsondata
      jsondata)))

;; This is a pure function
(defun modal.customer-update-details (customer)
  (let* ((name (name customer))
	 (address (address customer))
	 (phone  (phone customer))
	 (zipcode (zipcode customer))
	 (email (email customer)))
    (cl-who:with-html-output (*standard-output* nil)
      (:div :class "row" 
	    (:div :class "col-xs-12 col-sm-12 col-md-12 col-lg-12"
		  (:form :id (format nil "form-customerupdate")  :role "form" :method "POST" :action "hhubcustupdateaction" :enctype "multipart/form-data" 
					;(:div :class "account-wall"
			 
		 (:h1 :class "text-center login-title"  "Update Customer Details")
		 (:div :class "form-group"
		       (:input :class "form-control" :name "name" :value name :placeholder "Customer Name" :type "text"))
		 (:div :class "form-group"
		       (:label :for "address")
		       (:textarea :class "form-control" :name "address"  :placeholder "Enter Address ( max 400 characters) "  :rows "5" :onkeyup "countChar(this, 400)" (cl-who:str (format nil "~A" address))))
		 (:div :class "form-group" :id "charcount")
		 (:div :class "form-group"
		       (:input :class "form-control" :name "zipcode"  :value zipcode :placeholder "Pincode"  :type "text" ))
		 (:div :class "form-group"
		       (:input :class "form-control" :name "phone"  :value phone :placeholder "Phone"  :type "text" ))
		 
		 (:div :class "form-group"
		       (:input :class "form-control" :name "email" :value email :placeholder "Email" :type "text"))
		 
		 (:div :class "form-group"
		       (:button :class "btn btn-lg btn-primary btn-block" :type "submit" "Submit"))))))))

(defun dod-controller-customer-update-action ()
  "Controller for the customer profile update action. Thin wrapper in the
   style of com-hhub-transaction-update-warehouse-action: the model performs
   the update and returns ONLY the redirect URL, which the generic redirect
   widget emits."
  (with-cust-session-check
    (with-mvc-redirect-ui (if (equal (hunchentoot:parameter "doc-prefix-change") "Y")
                              #'create-model-for-customer-docprefix-change
                              #'create-model-for-customer-update-action)
                          #'create-widgets-for-genericredirect)))

(defun create-model-for-customer-update-action ()
  "Model for the customer profile update action. Reads every posted field of
   customerprofile.html (parameter names kept verbatim from the template),
   applies them as a partial update to the logged-in customer, persists via the
   gana verb (!update 'nst-customer), and returns (function (lambda ()
   redirecturl)) - the sole value create-widgets-for-genericredirect consumes."
  (flet ((parse-int-or-0 (s)
           "Parse S as an integer, returning 0 if S is nil or empty."
           (if (and s (string/= s ""))
               (parse-integer s)
               0))
         (parse-float-or-0 (s)
           "Parse S as a float, returning 0.0 if S is nil or empty."
           (if (and s (string/= s ""))
               (float (with-input-from-string (in s) (read in)))
               0.0)))
    (let* ((customer (get-login-customer))
           ;; ctx is a domain-ctx (the gana kāraka passenger), NOT the
           ;; conflodis call-context. tenant = hosting company from the
           ;; customer session, scoping the dod_cust_profile tenant.
           (ctx (make-domain-ctx :actor "CUSTOMER"
                                 :tenant (get-login-customer-company)
                                 :channel "ONLINE"
                                 :recipient customer
                                 :source "CUSTOMER"))
           (row-id (slot-value customer 'row-id))
           ;; --- names below are the name= attributes of customerprofile.html ---
           (name (hunchentoot:parameter "name"))
           (phone (hunchentoot:parameter "phone"))
           (email (hunchentoot:parameter "email"))
           (address (hunchentoot:parameter "address"))
           (zipcode (hunchentoot:parameter "zipcode"))
           (activeflag (hunchentoot:parameter "activeflag"))
           ;; Company Details
           (legal-company-name (hunchentoot:parameter "legal-company-name"))
           (industry (hunchentoot:parameter "industry"))
           (employee-count (parse-int-or-0 (hunchentoot:parameter "employee-count")))
           (annual-turnover (parse-float-or-0 (hunchentoot:parameter "annual-turnover")))
           (business-established-date
             (let ((ds (hunchentoot:parameter "business-established-date")))
               (when (and ds (string/= ds ""))
                 (get-dateobj-from-string-yyyymmdd ds))))
           (msme-number (hunchentoot:parameter "msme-number"))
           ;; GST & Tax
           (gstin (hunchentoot:parameter "gstin"))
           (pan-number (hunchentoot:parameter "pan-number"))
           (tan-number (hunchentoot:parameter "tan-number"))
           (is-tax-exempt (if (hunchentoot:parameter "is-tax-exempt") "Y" "N"))
           (tax-exemption-cert (hunchentoot:parameter "tax-exemption-cert"))
           ;; Financial Terms
           (paymentterms (hunchentoot:parameter "paymentterms"))
           (credit-days (parse-int-or-0 (hunchentoot:parameter "credit-days")))
           (credit-limit (parse-float-or-0 (hunchentoot:parameter "credit-limit")))
           ;; Contacts
           (primary-contact-name (hunchentoot:parameter "primary-contact-name"))
           (primary-contact-phone (hunchentoot:parameter "primary-contact-phone"))
           (primary-contact-email (hunchentoot:parameter "primary-contact-email"))
           (primary-contact-designation (hunchentoot:parameter "primary-contact-designation"))
           (accounts-contact-name (hunchentoot:parameter "accounts-contact-name"))
           (accounts-contact-phone (hunchentoot:parameter "accounts-contact-phone"))
           (accounts-contact-email (hunchentoot:parameter "accounts-contact-email"))
           ;; Addresses
           (registered-address (hunchentoot:parameter "registered-address"))
           (registered-city (hunchentoot:parameter "registered-city"))
           (registered-state (hunchentoot:parameter "registered-state"))
           (registered-zipcode (hunchentoot:parameter "registered-zipcode"))
           (billing-address (hunchentoot:parameter "billing-address"))
           (shipping-address (hunchentoot:parameter "shipping-address"))
           ;; Bank Details
           (bank-account-holder-name (hunchentoot:parameter "bank-account-holder-name"))
           (bank-account-number (hunchentoot:parameter "bank-account-number"))
           (bank-ifsc-code (hunchentoot:parameter "bank-ifsc-code"))
           (bank-name (hunchentoot:parameter "bank-name"))
           (bank-branch (hunchentoot:parameter "bank-branch"))
           ;; Dropdowns (selects injected by create-model-for-customer-profile-page)
           (businesstype (hunchentoot:parameter "businesstype"))
           (customertype (hunchentoot:parameter "customertype"))
           (gstregistrationtype (hunchentoot:parameter "gstregistrationtype"))
           (kycstatus (hunchentoot:parameter "kycstatus"))

           ;; plist of every mutable slot, mirroring the warehouse update-args
           (update-args (list :name name
			      :phone phone
                              :email email
                              :address address
                              :zipcode zipcode
                              :active-flag activeflag
                              :legal-company-name legal-company-name
                              :industry industry
                              :employee-count employee-count
                              :annual-turnover annual-turnover
                              :business-established-date business-established-date
                              :msme-number msme-number
                              :gstin gstin
                              :pan-number pan-number
                              :tan-number tan-number
                              :is-tax-exempt is-tax-exempt
                              :tax-exemption-cert tax-exemption-cert
                              :payment-terms paymentterms
                              :credit-days credit-days
                              :credit-limit credit-limit
                              :primary-contact-name primary-contact-name
                              :primary-contact-phone primary-contact-phone
                              :primary-contact-email primary-contact-email
                              :primary-contact-designation primary-contact-designation
                              :accounts-contact-name accounts-contact-name
                              :accounts-contact-phone accounts-contact-phone
                              :accounts-contact-email accounts-contact-email
                              :registered-address registered-address
                              :registered-city registered-city
                              :registered-state registered-state
                              :registered-zipcode registered-zipcode
                              :billing-address billing-address
                              :shipping-address shipping-address
                              :bank-account-holder-name bank-account-holder-name
                              :bank-account-number bank-account-number
                              :bank-ifsc-code bank-ifsc-code
                              :bank-name bank-name
                              :bank-branch bank-branch
                              :business-type businesstype
                              :gst-customer-type customertype
                              :gst-registration-type gstregistrationtype
                              :kyc-status kycstatus))
           (redirecturl "/hhub/dodcustprofile"))
      (with-nst-debugger
          ;; !update re-hydrates the row by id+tenant and applies the posted
          ;; slots as CLOS reinitialize-initargs (genuine partial update),
          ;; then persists via nst-copy-customer-domaintodb + clsql update.
          (apply #'!update 'nst-customer (write-to-string row-id) ctx update-args)
        'hhub-business-function-error)
      ;; Refresh the session login customer straight from the DB (mirroring the
      ;; fetch in dod-cust-login) so subsequent reads see the values just
      ;; written, not the pre-update object cached at login time.
      (let ((fresh (nst-select-customer-by-id row-id
                                              (slot-value customer 'tenant-id))))
        (when fresh
          (setf (hunchentoot:session-value :login-customer) fresh)
          (setf (hunchentoot:session-value :login-customer-name)
                (slot-value fresh 'name))))
      ;; Return ONLY the redirect URL - the sole value create-widgets-for-
      ;; genericredirect consumes to emit the browser redirect.
      (function (lambda () redirecturl)))))

      
(defun create-model-for-customer-docprefix-change ()
  "Explicit DOC_PREFIX change; existing orders keep their number. The generic !update freeze stays."
  (let* ((customer (get-login-customer))
         (row-id (slot-value customer 'row-id))
         (tenant-id (slot-value customer 'tenant-id))
         (requested (hunchentoot:parameter "doc-prefix"))
         (redirecturl
           (multiple-value-bind (ok message)
               (nst-customer-doc-prefix-set row-id tenant-id requested)
             (if ok
                 (progn
                   (setf (slot-value customer 'doc-prefix) requested)
                   (logiamhere (format nil "customer ~D set DOC_PREFIX to ~A" row-id requested))
                   "/hhub/nstcustprofilepage?docprefixok=1")
                 (format nil "/hhub/nstcustprofilepage?docprefixerr=~A"
                         (hunchentoot:url-encode message))))))
    (function (lambda () redirecturl))))

(defun modal.customer-change-pin ()
  (cl-who:with-html-output (*standard-output* nil)
    (with-html-div-row
      (with-html-div-col
	(with-html-form "form-customerchangepin" "hhubcustomerchangepin"  
					;(:div :class "account-wall"
	  (:h1 :class "text-center login-title"  "Change Password")
	  (:div :class "form-group"
		(:label :for "password" "Password")
		(:input :class "form-control" :name "password" :value "" :placeholder "Old Password" :type "password" :required T))
	  (:div :class "form-group"
		(:label :for "newpassword" "New Password")
		(:input :class "form-control" :id "newpassword" :data-minlength "8" :name "newpassword" :value "" :placeholder "New Password" :type "password" :required T))
	  (:div :class "form-group"
		(:label :for "confirmpassword" "Confirm New Password")
		(:input :class "form-control" :name "confirmpassword" :value "" :data-minlength "8" :placeholder "Confirm New Password" :type "password" :required T :data-match "#newpassword"  :data-match-error "Passwords dont match"  ))
	  (:div :class "form-group"
		(:button :class "btn btn-lg btn-primary btn-block" :type "submit" "Submit")))))))



(defun dod-controller-customer-change-pin ()
  (with-cust-session-check 
    (let* ((customer (get-login-customer))
	   (password (hunchentoot:parameter "password"))
	   (newpassword (hunchentoot:parameter "newpassword"))
	   (confirmpassword (hunchentoot:parameter "confirmpassword"))
	   (salt (createciphersalt))
	   (encryptedpass (check&encrypt newpassword confirmpassword salt))
	   (present-salt (if customer (slot-value customer 'salt)))
	   (present-pwd (if customer (slot-value customer 'password)))
	   (password-verified (if customer  (check-password password present-salt present-pwd))))
     (cond 
       ((or
	 (not password-verified) 
	 (null encryptedpass)) (dod-response-passwords-do-not-match-error)) 
       ((and password-verified encryptedpass) (progn 
       (setf (slot-value customer 'password) encryptedpass)
       (setf (slot-value customer 'salt) salt) 
       (update-customer customer)
       (hunchentoot:redirect "/hhub/dodcustprofile")))))))

;;;;;;;;;;;;;;;; CUSTOMER PROFILE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun customer-profile-widget (customername customer-instance)
  (make-ui-widget
   (lambda ()
     (cl-who:with-html-output (*standard-output* nil)
       (:h3 "Welcome " (cl-who:str (format nil "~a" customername)))
       (:hr)
       (:div :class "list-group col-sm-6 col-md-6 col-lg-6 col-xs-12"
	     (:a :class "list-group-item" :href "nstcustprofilepage"  "Customer Profile")
	     (:a :class "list-group-item" :data-bs-toggle "modal" :data-bs-target (format nil "#dodcustupdate-modal")  :href "#"  "Quick Update Contact Info")
	     (modal-dialog-v2 (format nil "dodcustupdate-modal") "Update Customer" (modal.customer-update-details customer-instance)) 
	     ;; We have OTP based login now, so will not support changing password by customer.
	     ;;(:a :class "list-group-item" :data-bs-toggle "modal" :data-bs-target (format nil "#dodcustchangepin-modal")  :href "#"  "Change Password")
	     ;;(modal-dialog-v2 (format nil "dodcustchangepin-modal") "Change Password" (modal.customer-change-pin)) 
	     ;;(:a :class "list-group-item" :href "#" "Settings")
	     (:a :class "list-group-item" :href *HHUBFEATURESWISHLISTURL*  "Feature Wishlist")
	     (:a :class "list-group-item" :href *HHUBBUGSURL* "Report Issues"))))))

(defun customer-profile-component ()
  (make-ui-component :customer-profile-component
		     (lambda (mf)
		       (multiple-value-bind (customername customer-instance) (funcall mf)
			 (list (customer-profile-widget customername customer-instance))))))

(defun customer-profile-page ()
  (make-ui-page :customer
		:customer-profile-page
		(customer-profile-component)))

(defun create-widgets-for-displaycustomerproile (modelfunc)
  (render-ui-page (customer-profile-page) modelfunc))
    
(defun create-model-for-displaycustomerproile ()
  (function (lambda ()
    (values (get-login-cust-name)
	    (get-login-customer)))))

(defun dod-controller-customer-profile ()
  (with-cust-session-check
    (with-mvc-ui-page "Customer Profile" #'create-model-for-displaycustomerproile #'create-widgets-for-displaycustomerproile :role :customer)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun get-login-customer ()
    :documentation "get the login session for customer"
    (hunchentoot:session-value :login-customer ))

(defun get-login-customer-id ()
  :documentation "get login customer id"
  (hunchentoot:session-value :login-customer-id))


(defun get-login-cust-company ()
    :documentation "get the login customer company."
    (hunchentoot:session-value :login-customer-company))

(defun get-login-cust-name ()
    :documentation "gets the name of the currently logged in customer"
    (hunchentoot:session-value :login-customer-name))

(defun dod-controller-customer-logout ()
  :documentation "customer logout."
  (let ((company-website (get-login-customer-company-website)))
    (when hunchentoot:*session* (hunchentoot:remove-session hunchentoot:*session*))
    (if (> (length company-website) 0) (hunchentoot:redirect (format nil "http://~A" company-website)) 
	;; else
	(hunchentoot:redirect *siteurl*))))

(defun dod-controller-guest-customer-logout ()
  (when hunchentoot:*session* (hunchentoot:remove-session hunchentoot:*session*))
  (hunchentoot:redirect "/hhub/customer-login.html"))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; das-cust-page-with-tiles;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun das-cust-page-with-tiles (displayfunc pagetitle &rest args)
  :documentation "this is a standard higher order function which takes the display function as argument and displays the information"
  (with-cust-session-check
    (with-standard-customer-page (:title pagetitle) 
      (apply displayfunc args))))


;; This is a pure function. 
(defun wallet-card (wallet-instance custom-message)
  (let* ((customer (get-customer wallet-instance))
	(company (get-login-customer-company))
	(currsymbol (get-currency-html-symbol (get-account-currency company)))
	(balance (slot-value wallet-instance 'balance)) 
	(lowbalancep (if (check-low-wallet-balance wallet-instance) t nil)))
    (cl-who:with-html-output (*standard-output* nil)
      (:div :class "wallet-box"
	    (:div :class "row"
		  (:div :class "col-sm-6"  (:h3  (cl-who:str (format nil "customer: ~a " (slot-value customer 'name)))))
		  (:div :class "col-sm-6"  (:h3  (cl-who:str (format nil "ph:  ~a " (slot-value customer 'phone))))))
	    (:div :class "row"
		  (if lowbalancep 
		      (cl-who:htm (:div :class "col-sm-6 " (:h4 (:span :class "label label-warning" (cl-who:str (format nil "~A ~$ - low balance. please recharge the  wallet." currsymbol balance))))))
					;else
		      (cl-who:htm (:div :class "col-sm-3"  (:h4 (:span :class "label label-info" (cl-who:str (format nil "balance: ~A. ~$" currsymbol  balance))))))))
	    (:div :class "row"
		  (:form :class "cust-wallet-recharge-form" :method "post" :action "dodsearchcustwalletaction"
			 (:input :class "form-control" :name "phone" :type "hidden" :value (cl-who:str (format nil "~a" (slot-value customer 'phone))))
			 (:div :class "col-sm-3" (:div :class "form-group"
						       (:button :class "btn btn-lg btn-primary btn-block" :type "submit" "recharge")))))
	    (:div :class "row"
		  (:div :class "col-sm-6"  (:h3  (cl-who:str (format nil " ~a " custom-message)))))))))



;; This is a pure function. 
(defun cust-wallet-as-row (wallet &rest arguments)
  (declare (ignore arguments))
  (let* ((vendor (slot-value wallet 'vendor))
	 (balance (slot-value wallet 'balance))
	 (wallet-id (slot-value wallet 'row-id))
	 (company (get-company wallet))
	 (currsymbol (get-currency-html-symbol (get-account-currency company)))
	 (lowbalancep (if (check-low-wallet-balance wallet) t nil)))
    (cl-who:with-html-output (*standard-output* nil)
 	  (:td  :height "10px" (cl-who:str (slot-value vendor  'name)))
	  (:td  :height "10px" (cl-who:str (slot-value vendor  'phone)))
	  
	  (if lowbalancep
	      (cl-who:htm (:td :height "10px" (:h4 (:span :class "label label-danger" (cl-who:str (format nil "~A ~$ " currsymbol balance))))))
					;else
	      (cl-who:htm (:td :height "10px" (cl-who:str (format nil "Rs. ~$ " balance)))))
      (:td :height "10px" 
	   (:a  :class "btn btn-primary" :role "button"  :href (format nil "/hhub/hhubcustwalletrechargepage?amount=1000.00&wallet-id=~A" wallet-id)  "1000"))
					; Recharge 1500 
      (:td :height "10px"
	   (:a  :class "btn btn-primary" :role "button"  :href (format nil "/hhub/hhubcustwalletrechargepage?amount=2000.00&wallet-id=~A" wallet-id) "2000")))))

;; This is a pure function. 
(defun list-customer-low-wallet-balance (wallets order-items-totals)
  (let ((header (list "Vendor" "Phone" "Balance" "Order Items Total"  "Recharge")))
    (cl-who:with-html-output (*standard-output* nil)
      (:h3 "My Wallets.")      
      (:table :class "table table-striped"
	      (:thead (:tr
		       (mapcar (lambda (item) (cl-who:htm (:th (cl-who:str item)))) header))) 
	      (:tbody
	       (mapcar (lambda (wallet order-item-total)
			 (let* ((vendor (slot-value wallet 'vendor))
				(balance (slot-value wallet 'balance))
				(wallet-id (slot-value wallet 'row-id))
				(company (get-company wallet))
				(currsymbol (get-currency-html-symbol (get-account-currency company)))
				(lowbalancep (or (if (check-low-wallet-balance wallet) t nil)
						 (< balance order-item-total))))
			   (cl-who:htm (:tr
					(:td  :height "12px" (cl-who:str (slot-value vendor  'name)))
					(:td  :height "12px" (cl-who:str (slot-value vendor  'phone)))
					
					(if lowbalancep
					    (cl-who:htm (:td :height "12px" (:h4 (:span :class "label label-danger" (cl-who:str (format nil "~A ~$ " currsymbol balance))))))
					;else
					    (cl-who:htm (:td :height "12px" (cl-who:str (format nil "~A ~$ " currsymbol balance)))))
					
					(:td :height "12px" (cl-who:str (format nil "~A ~$ " currsymbol order-item-total)))
					
					(:td :height "10px" 
					     (:a  :class "btn btn-primary" :role "button"  :href (format nil "/hhub/hhubcustwalletrechargepage?amount=1000.00&wallet-id=~A" wallet-id)  "1000"))
					(:td :height "10px" 
					     (:a  :class "btn btn-primary" :role "button"  :href (format nil "/hhub/hhubcustwalletrechargepage?amount=2000.00&wallet-id=~A" wallet-id)  "2000")))))) wallets order-items-totals))))))





(defun create-model-for-custdeleteordersubscription ()
  (let ((ordpref-id (parse-integer (hunchentoot:parameter "id")))
	(cust (hunchentoot:session-value :login-customer))
	(company (hunchentoot:session-value :login-customer-company))
	(redirectlocation "/hhub/custsubscriptions"))
    
    (delete-opref (get-opref-by-id ordpref-id company))
    (setf (hunchentoot:session-value :login-cusopf-cache) (get-opreflist-for-customer cust))
    (function (lambda ()
      (values redirectlocation)))))


(defun create-widgets-for-custdeleteordersubscription (modelfunc)
  (multiple-value-bind (redirectlocation) (funcall modelfunc)
    (let ((widget1 (function (lambda () redirectlocation))))
      (list widget1))))

(defun dod-controller-cust-del-orderpref-action ()
    :documentation "delete order preference"
  (with-cust-session-check
    (let ((uri (with-mvc-redirect-ui #'create-model-for-custdeleteordersubscription #'create-widgets-for-custdeleteordersubscription)))
      (format nil "~A" uri))))

(defun create-model-for-custorders ()
  (let ((dodorders (hunchentoot:session-value :login-cusord-cache))
	(header (list  "Order #" "Order Date" "Request Date"  "Actions")))
    (function (lambda ()
      (values dodorders header)))))
    
(defun create-widgets-for-custorders (modelfunc)
  (multiple-value-bind (dodorders header) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil)
		       (:br)
		       (:ul :class "nav nav-pills" 
			    (:li  :class "nav-item" (:a :class "nav-link active" :href "dodmyorders" (:i :class "fa-solid fa-list")))
			    (:li  :class "nav-item" (:a :class "nav-link" :href "dodcustorderscal" (:i :class "fa-regular fa-calendar-days")))
			    (:li  :class "nav-item" (:a :class "nav-link" :href "dodcustindex" "Shop Now")))
		       (:br)))))
	  (widget2 (function (lambda ()
		     (if dodorders (ui-list-customer-orders header dodorders) "No Orders")))))
      (list widget1 widget2))))


(defun dod-controller-my-orders ()
    :documentation "a callback function which prints orders for a logged in customer in html format."
  (with-cust-session-check
    (with-mvc-ui-page "Customer Orders" #'create-model-for-custorders #'create-widgets-for-custorders :role :customer)))

(defun dod-controller-cust-order-data-json ()
 (with-cust-session-check
  (let ((templist '())
	(appendlist '())
	(mylist '())
	(dodorders (hunchentoot:session-value :login-cusord-cache)))
	
    (setf (hunchentoot:content-type*) "application/json")
    
    (mapcar (lambda (order) 
	      (let* ((reqdate (slot-value order 'req-date))
		    (fulfilled (slot-value order 'order-fulfilled))
		    (id (slot-value order 'row-id)))
	 (progn 
	   (setf templist (acons "start"  (format nil "~A" (* 1000 (universal-to-unix-time (get-universal-time-from-date reqdate )))) templist))
	   (setf templist (acons "end"  (format nil "~A" (* 1000 (universal-to-unix-time (get-universal-time-from-date reqdate)))) templist))
	   (if (equal fulfilled "Y")
	       (progn (setf templist (acons "title" (format nil "Order ~A (Completed)" id)  templist))
		      (setf templist (acons "class" "event-success" templist)))
	   ;else
	       (progn (setf templist (acons "title" (format nil "Order ~A (Pending)" id)  templist))
		      (setf templist (acons "class" "event-warning" templist))))
	   (setf templist (acons "url" (format nil "/hhub/hhubcustmyorderdetails?id=~A" id )  templist))
	   (setf templist (acons "id" (format nil "~A" id) templist))
	   
	   (setf appendlist (append appendlist (list templist))) 
	   (setf templist nil)))) dodorders)
	  
           
    (setf mylist (acons "result" appendlist  mylist))    
    (setf mylist (acons "success" 1 mylist))
    (json:encode-json-to-string mylist))
  ;else
	))
    

(defun dod-controller-cust-orders-calendar ()
  (with-cust-session-check
    (with-standard-customer-page-v2  "list dod customer orders"   
      (:link :href "/css/calendar.css" :rel "stylesheet")
      (:ul :class "nav nav-pills" 
	   (:li :class "nav-item" (:a :class "nav-link" :href "dodmyorders" (:span :class "fa-solid fa-list")))
	   (:li :class "nav-item" (:a :class "nav-link active" :href "dodcustorderscal" (:span :class "fa-regular fa-calendar-days")))
	   (:li :class "nav-item" (:a :class "nav-link" :href "dodcustindex" "Shop Now")))
      (:br)
      (:div :class "container"
	    (:div :class "page-header"
		  (:div :class "form-inline" :style "justify-content: end;"
			(:div :style "padding: 0.5rem" (:h3))
			(:div :class "btn-group" 
			      (:button :class "btn btn-primary" :data-calendar-nav "prev" "<< Prev")
			      (:button :class "btn btn-default" :data-calendar-nav "today" "Today")
			      (:button :class "btn btn-primary" :data-calendar-nav "next" "Next >>"))
			
			))
	    (:div :class "row"
		  (:div :id "calendar")))
      
      ;;(modal-dialog-v2 (format nil "events-modal") "Calendar Modal" )
      
      (:script :type "text/javascript" :src "/js/underscore-min.js")
      (:script :type "text/javascript" :src "/js/calendar.js")
      (:script :type "text/javascript" :src "/js/app.js"))))




(defun dod-controller-my-orders1 ()
    :documentation "a callback function which prints orders for a logged in customer in html format."
    (let (( dodorders (hunchentoot:session-value :login-cusord-cache)))
      (setf (hunchentoot:content-type*) "application/json")
      (json:encode-json-to-string (get-date-string (slot-value (first dodorders) 'req-date)))))
      ;(with-standard-customer-page (:title "list dod customer orders")   
      ;(if dodorders (mapcar (lambda (ord)
			   ;   (json:encode-json-to-string (get-date-string (slot-value ord 'req-date)))) dodorders))))
					;(cl-who:str (format nil "\"~a\"," (get-date-string (slot-value ord 'req-date))))) dodorders)))))




(defun dod-controller-del-order()
    (with-cust-session-check
      (let* ((order-id (parse-integer (hunchentoot:parameter "id")))
	     (cust (hunchentoot:session-value :login-customer))
	     (company (hunchentoot:session-value :login-customer-company))
	     (dodorder (get-order-by-id order-id company)))
	;; ⚠ CHILDREN FIRST, THEN THE HEADER: this controller deleted the HEADER ALONE, so lines and vendor rows
	;; stayed live (measured 2026-10-05). The लोप helpers are the grammar's, so both channels agree.
	(when dodorder
	  (let ((tenant-id (slot-value company 'row-id)))
	    (nst-soft-delete-order-items-for-header order-id tenant-id)
	    (nst-soft-delete-vendor-orders-for-header order-id tenant-id))
	  (delete-order dodorder))
	(setf (hunchentoot:session-value :login-cusord-cache) (get-orders-for-customer cust))
	(hunchentoot:redirect "/hhub/dodmyorders"))))

(defun modal.vendor-details (id) 
  (let ((vendor (select-vendor-by-id id)))  
    (vendor-details-card vendor)))


(defun create-model-for-deletecustorditem ()
  (let* ((order-id (parse-integer (hunchentoot:parameter "ord")))
	 (redirectlocation (format nil "/hhub/hhubcustmyorderdetails?id=~a" order-id))
	 (item-id (parse-integer (hunchentoot:parameter "id")))
	 (company (hunchentoot:session-value :login-customer-company))
	 (order (get-order-by-id order-id company)))
    ;; delete the order item. 
    (delete-order-items (list item-id) company)
    ;; get the new order items list and find out the total. update the order with this new amount.
    (let* ((odtlst (get-order-items order))
	   (vendors (get-vendors-by-orderid order-id company))
	   (custordertotal (if odtlst (reduce #'+ (mapcar (lambda (odt) (* (slot-value odt 'prd-qty) (calculate-order-item-cost odt))) odtlst )) 0))) 
      ;; for each vendor, delete vendor-order if the order items total for that vendor is 0. 
      (mapcar (lambda (vendor) 
		(let ((vendororder (get-vendor-orders-by-orderid order-id vendor company))
		      (vendorordertotal (get-order-items-total-for-vendor vendor odtlst)))
		  (if (equal vendorordertotal 0)
		      (delete-vendor-order vendororder)))) vendors)
      (setf (slot-value order 'order-amt) (coerce custordertotal 'float))
      (update-order order)
      (if (equal custordertotal 0) 
	  (progn (delete-order order)
		 ;; ⚠ My Orders, not the details page: emptying an order deletes it, and the old redirect sent the
		 ;; customer to that order's page, which signalled MISSING-SLOT TENANT-ID on NIL (measured 2026-10-06).
		 (setf redirectlocation "/hhub/dodmyorders")))
      ;;(sleep 1) 
      (setf (hunchentoot:session-value :login-cusord-cache) (get-orders-for-customer (get-login-customer)))) 
    (function (lambda ()
      (values redirectlocation)))))

(defun create-widgets-for-deletecustorditem (modelfunc)
  (multiple-value-bind (redirectlocation) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     redirectlocation))))
      (list widget1))))

(defun dod-controller-del-cust-ord-item ()
  (with-cust-session-check
    (let ((uri (with-mvc-redirect-ui #'create-model-for-deletecustorditem #'create-widgets-for-deletecustorditem)))
      (format nil "~A" uri))))

(defun create-model-for-custmyorderdetails ()
  (let* ((order-id (parse-integer (hunchentoot:parameter "id")))
	 (dodorder (get-order-by-id order-id (get-login-cust-company)))
	 (header (list "Status" "Action" "Name" "Qty"   "Sub-total" ))
	 (odtlst (get-order-items dodorder))
	 (shipping-cost (slot-value dodorder 'shipping-cost))
	 (order-amt (slot-value dodorder 'order-amt))
	 (storepickupenabled (slot-value dodorder 'storepickupenabled))
	 (total (if shipping-cost (+ order-amt shipping-cost) order-amt))
	 (company (get-company dodorder))
	 (currsymbol (get-currency-html-symbol (get-account-currency company))))
    (function (lambda ()
      (values odtlst header order-amt shipping-cost total  dodorder storepickupenabled currsymbol)))))


(defun create-widgets-for-custmyorderdetails (modelfunc)
  (multiple-value-bind (odtlst header order-amt shipping-cost total dodorder storepickupenabled currsymbol) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil)
		       (if odtlst (ui-list-cust-orderdetails header odtlst) "No Order Details")))))
	  (widget2 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil)
		       (with-html-div-row
			 (:div :class "col" :align "right"
			       (:p (cl-who:str (format nil "Sub Total = ~A ~$" currsymbol order-amt)))))  
		       (with-html-div-row
			 (with-html-div-col "")
			 (when shipping-cost
			   (cl-who:htm
			    (:div :class "col" :align "right"
				  (:p (cl-who:str (format nil "Shipping = ~A ~$" currsymbol shipping-cost)))))))
		       (:div :class "row" 
			     (:div :class "col-md-12" :align "right" 
				   (:h2 (:span :class "label label-default" (cl-who:str (format nil "Total = ~A ~$" currsymbol total))))))
		       (if (equal storepickupenabled "Y") (cl-who:htm (:div :class "stampbox rotated" (:strong (cl-who:str "Store Pickup")))))))))
	  (widget3 (function (lambda ()
		     (display-order-header-for-customer  dodorder)))))
      (list widget1 widget2 widget3))))

(defun hhub-controller-customer-my-orderdetails ()
  (with-cust-session-check
    (let* ((raw (hunchentoot:parameter "id"))
	   (order-id (and raw (parse-integer raw :junk-allowed t)))
	   (dodorder (and order-id (get-order-by-id order-id (get-login-cust-company)))))
      (if (null dodorder)
	  ;; ⚠ NO ORDER TO SHOW — deleted, a stale link, or an id that is not a number: this used to
	  ;; reach the model and signal MISSING-SLOT TENANT-ID on NIL (MEASURED 2026-10-06).
	  (hunchentoot:redirect "/hhub/dodmyorders")
	  (with-mvc-ui-page "Customer My Order Details" #'create-model-for-custmyorderdetails #'create-widgets-for-custmyorderdetails :role :customer)))))

(defun create-model-for-searchproducts ()
  (let* ((search-clause (hunchentoot:parameter "prdlivesearch"))
	 (products (if (not (equal "" search-clause)) (search-products search-clause (get-login-cust-company))))
	 (shoppingcart (hunchentoot:session-value :login-shopping-cart)))
    (function (lambda ()
      (values products shoppingcart)))))

(defun create-widgets-for-searchproducts (modelfunc)
  (multiple-value-bind (products shoppingcart) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (cl-who:with-html-output-to-string (*standard-output* nil :prologue t :indent t)
		       (:div :id "prdlivesearchresult" 
			     (render-products-list products shoppingcart)))))))
      
      (list widget1))))
		     
(defun dod-controller-search-products ()
  (let* ((modelfunc (funcall #'create-model-for-searchproducts))
	 (widgets (funcall #'create-widgets-for-searchproducts modelfunc)))
    (cl-who:with-html-output-to-string (*standard-output* nil :prologue t :indent t)
      (loop for widget in widgets do
	(cl-who:str (funcall widget))))))

(eval-when (:compile-toplevel :load-toplevel :execute) 
  (defun with-customer-navigation-bar ()
    :documentation "this macro returns the html text for generating a navigation bar using bootstrap."
    (let ((customer-type (get-login-customer-type)))
       (cl-who:with-html-output (*standard-output* nil)
	 (:div :class "navbar navbar-inverse  navbar-static-top" :id "hhubcustnavbar"
	     (:div :class "container-fluid"
		   (:div :class "navbar-header"
			 (:button :type "button" :class "navbar-toggle" :data-toggle "collapse" :data-target "#navheadercollapse"
				  (:span :class "icon-bar")
				  (:span :class "icon-bar")
				  (:span :class "icon-bar"))
			 (:a :class "navbar-brand" :href *siteurl* :title "Nine Stores" (:img :style "width: 30px; height: 24px;" :src "/img/logo.png" )))
			;; (:a :class "navbar-brand" :onclick "javascript:history.go(-1);"  :href "#"  (:span :class "glyphicon glyphicon-arrow-left")))
		   (:div :class "collapse navbar-collapse" :id "navheadercollapse"
			 (:ul :class "nav navbar-nav navbar-left"
			      (:li :class "active" :align "center" (:a :href "/hhub/dodcustindex" (:i :class "fa-solid fa-house") "&nbsp;Home"))
			      (if (equal customer-type "STANDARD")
				  (cl-who:htm (:li :align "center" (:a :href "custsubscriptions" "Subscriptions"))
					      (:li :align "center" (:a :href "dodcustorderscal" "Orders"))
					      (:li :align "center" (:a :href "dodcustwallet" (:i :class "fa-solid fa-people-line") "&nbsp;Vendor Management" ))))
					;(:li :align "center" (:a :href "#" (print-web-session-timeout)))
			      (:li :align "center" (:a :href "#" (cl-who:str (format nil "~a" (get-login-customer-company-name))))))
			      
			      (:ul :class "nav navbar-nav navbar-right"
				   (if (equal customer-type "STANDARD")
				       (cl-who:htm
					(:li :align "right" (:a :href "#"   (:i :class "fa-regular fa-bell") "&nbsp;" ))
					(:li :align "right" (:a :href "dodcustprofile"   (:i :class "fa-regular fa-user") "&nbsp;" ))))
				   
			      (if (equal customer-type "GUEST")
				  (cl-who:htm
				   (:li :class "dropdown"
					(:a :href "#" :class "dropdown-toggle" :data-toggle "dropdown" :role "button" :aria-haspopup "true" :aria-expanded "false" "My Account" (:span :class "caret" ))
					(:ul :class "dropdown-menu"
					     (:li (:a :href "dodguestcustlogout" "Member Login" ))
					     (:li 
					      (:form :method "POST" :action "custsignup1action" :id "custsignup1form" 
						     (:div :class "form-group"
							   (:input :class "form-control" :name "cname" :type "hidden" :value (cl-who:str (format nil "~A" (get-login-customer-company-name)))))
						     (:div :class "form-group"
							   (:button :class "btn btn-sm btn-primary btn-block" :type "submit" (cl-who:str (format nil "Sign Up" ))))))))))
			      
					;(:li :align "center" (:a :href "/dodcustshopcart" (:span :class "glyphicon glyphicon-shopping-cart") " my cart " (:span :class "badge" (cl-who:str (format nil " ~a " (length (hunchentoot:session-value :login-shopping-cart)))) )))
			      (:li :align "center" (:a :href "dodcustlogout" (:i :class "fa-solid fa-arrow-right-from-bracket")))))))))))
    

(eval-when (:compile-toplevel :load-toplevel :execute) 
  (defun with-customer-navigation-bar-v2 ()
    :documentation "this macro returns the html text for generating a navigation bar using bootstrap."
    (let* ((customer-type (get-login-customer-type))
	   (company (get-login-customer-company))
	   (subs-plan (subscription-plan company))
	   (cmp-type (cmp-type company)))
       (cl-who:with-html-output (*standard-output* nil)
	 (:nav :class "navbar navbar-expand-sm  sticky-top navbar-dark bg-dark" :id "hhubcustnavbar"  
	       (:div :class "container-fluid"
		     (:a :class "navbar-brand" :href "/hhub/dodcustindex" (:img :style "width: 30px; height: 24px;" :src "/img/logo.png" ))
		     (:button :class "navbar-toggler" :type "button" :data-bs-toggle "collapse" :data-bs-target "#navbarSupportedContent" :aria-controls "navbarSupportedContent" :aria-expanded "false" :aria-label "Toggle navigation" 
			      (:span :class "navbar-toggler-icon" ))
		     (:div :class "collapse navbar-collapse justify-content-between" :id "navbarSupportedContent"
			   (:ul :class "navbar-nav me-auto mb-2 mb-lg-0" 
				(:li :class "nav-item" 	
				     (:a :class "nav-link active" :aria-current "page" :href "/hhub/dodcustindex" (:i :class "fa-solid fa-house") "&nbsp;Home"))
				(if (and (com-hhub-attribute-company-prdsubs-enabled subs-plan cmp-type) (equal customer-type "STANDARD"))
				    (cl-who:htm (:li :class "nav-item"  (:a :class "nav-link" :href "custsubscriptions" "Subscriptions"))))
				(if (equal customer-type "STANDARD")
				    (cl-who:htm (:li :class "nav-item"  (:a :class "nav-link" :href "dodcustorderscal" "Orders"))))
				(if (equal customer-type "STANDARD")
				    (cl-who:htm (:li :class "nav-item"  (:a :class "nav-link" :href "nstcustinvoices" "Invoices"))))
				(if (and (com-hhub-attribute-company-wallets-enabled subs-plan cmp-type) (equal customer-type "STANDARD"))
				    (cl-who:htm (:li :class "nav-item"  (:a :class "nav-link" :href "dodcustwallet" (:i :class "fa-solid fa-people-line")  "&nbsp;Vendors" ))))
				(:li :class "nav-item"  (:a :class "nav-link" :href "#" (cl-who:str (format nil "~a" (get-login-customer-company-name))))))


				(:ul :class "navbar-nav ms-auto"
				     (if (equal customer-type "STANDARD")
					 (cl-who:htm
					  (:li :class "nav-item"  (:a :class "nav-link" :href "#"  (:i :class "fa-regular fa-bell")))
					  (:li :class "nav-item"  (:a :class "nav-link" :href "dodcustprofile"  (:i :class "fa-regular fa-user")))))
				     
				     ;;(:li :class "nav-item"
					;;  (:div :class "form-check form-switch"
					;;	(:input :class "form-check-input" :type "checkbox" :id "darkModeSwitch" :checked "checked")
					;;	(:label :class "form-check-label" :for "darkModeSwitch" "Dark Mode")))

				     (when (equal customer-type "GUEST")
				       (cl-who:htm
					(:li :class "nav-item dropdown"
					     (:a :class "nav-link dropdown-toggle" :href "#" :id "navbarDropdown" :role "button" :data-bs-toggle "dropdown" :aria-expanded="false" "My Account&nbsp;")
					     
					     (:ul :class "dropdown-menu" :aria-labelledby "navbarDropdown"
						  (:li (:a :class "dropdown-item" :href "dodguestcustlogout" "Member Login" ))
						  (:li 
						   (:form :method "POST" :action "custsignup1action" :id "custsignup1form" 
						     (:div :class "form-group"
							   (:input :class "form-control" :name "cname" :type "hidden" :value (cl-who:str (format nil "~A" (get-login-customer-company-name)))))
						     (:div :class "form-group"
							   (:button :class "btn btn-sm btn-primary btn-block" :type "submit" (cl-who:str (format nil "Sign Up" ))))))))))
				     (:li :class "nav-item" (:a :class "nav-link" :href "dodcustlogout" (:i :class "fa-solid fa-arrow-right-from-bracket")))))))))))






;;deprecated 
(eval-when (:compile-toplevel :load-toplevel :execute) 
  (defun with-guestuser-navigation-bar ()
    :documentation "this macro returns the html text for generating a navigation bar using bootstrap."
    (cl-who:with-html-output (*standard-output* nil)
       (:div :class "navbar navbar-inverse  navbar-static-top"
	     (:div :class "container-fluid"
		   (:div :class "navbar-header"
			 (:button :type "button" :class "navbar-toggle" :data-toggle "collapse" :data-target "#navheadercollapse"
				  (:span :class "icon-bar")
				  (:span :class "icon-bar")
				  (:span :class "icon-bar"))
			 (:a :class "navbar-brand" :href "#" :title "Nine Stores" (:img :style "width: 50px; height: 50px;" :src "/img/logo.png" )  ))
		   (:div :class "collapse navbar-collapse" :id "navheadercollapse"
			 (:ul :class "nav navbar-nav navbar-left"
			      (:li :class "active" :align "center" (:a :href "/hhub/dodcustindex" (:i :class "fa-solid fa-house")  "&nbsp;Home"))
			      (:li :align "center" (:a :href "#" (cl-who:str (format nil "Group: ~a" (get-login-customer-company-name))))))
			 (:ul :class "nav navbar-nav navbar-right"
			      (:li :class "dropdown"
				   (:a :href "#" :class "dropdown-toggle" :data-toggle "dropdown" :role "button" :aria-haspopup "true" :aria-expanded "false" "My Account" (:span :class "caret" ))
				   (:ul :class "dropdown-menu"
					(:li (:a :href "hhubcustloginv2"))
					(:li 
					(:form :method "POST" :action "custsignup1action" :id "custsignup1form" 
				     (:div :class "form-group"
					   (:input :class "form-control" :name "cname" :type "hidden" :value (cl-who:str (format nil "~A" (get-login-customer-company-name)))))
				     (:div :class "form-group"
					   (:button :class "btn btn-sm btn-primary btn-block" :type "submit" (cl-who:str (format nil "~A - Sign Up" (get-login-customer-company-name)))))))
					
					(:li :align "center" (:a :href "dodcustlogout" (:i :class "fa-solid fa-arrow-right-from-bracket")  )))))))))))
  
  
  ;;**********************************************************************************
  ;;***************** customer login related functions ******************************

(defun dod-controller-cust-apt-no ()
 (let ((cname (hunchentoot:parameter "cname")))
   (with-standard-customer-page (:title "welcome to das platform - your demand and supply destination.")
     (:form :class "form-custresister" :role "form" :method "post" :action "dodcustregisteraction"
	    (:div :class "row" 
		  (:div :class "col-lg-6 col-md-6 col-sm-6"
			(:div :class "form-group"
			      (:input :class "form-control" :name "address" :placeholder "Apartment No (Required)" :type "text" ))
			(:div :class "form-group"
			      (:input :class "form-control" :name "tenant-name" :value (format nil "~A" cname) :type "text" :readonly T ))))))))

(defun dod-controller-cust-register-page ()
  (with-mvc-ui-page "Customer/Vendor SignUp Page" #'create-model-for-custven-signup-page #'create-widgets-for-custven-signup-page :role :customer))


(defun create-model-for-custven-signup-page ()
  (let* ((cname (hunchentoot:parameter "cname"))
	 (company (select-company-by-name cname))
	 (cmpname (slot-value company 'name))
         (cmpaddress (slot-value company 'address))
	 (cmpcountry (nst-registration-country-iso (slot-value company 'country)))
	 (signup-error (hunchentoot:parameter "err")))
    ;; Need to logout of all logged in sessions if any
    (if hunchentoot:*session*  (hunchentoot:remove-session hunchentoot:*session*))
    (function (lambda ()
      (values cmpname cmpaddress cmpcountry signup-error)))))

(defun render-signup-help (company-name)
  "The collapsible right-hand help panel for the customer/vendor sign-up page."
  (cl-who:with-html-output-to-string (*standard-output* nil)
    (:div :class "card h-100 border-0 shadow-sm rounded-4"
      (:div :class "card-body text-start"
        (:div :class "d-flex justify-content-between align-items-center mb-2"
          (:h3 :class "card-title h5 mb-0" "How to fill this form")
          (:button :class "btn btn-sm btn-outline-secondary" :type "button"
                   :data-bs-toggle "collapse" :data-bs-target "#signupHelp"
                   :aria-expanded "true" :aria-controls "signupHelp"
                   "Show / hide help"))
        (:div :class "collapse show" :id "signupHelp"
          (:p :class "small text-muted" "A guide only - it does not submit the form.")
          (:p :class "small" "You are registering with "
              (:strong (cl-who:str (cl-who:escape-string company-name))) ".")
          (:h6 :class "mt-3" "Before you start")
          (:ul :class "small ps-3"
            (:li "Use the mobile number and email you will use to sign in - the mobile receives the one-time code.")
            (:li "One vendor account per mobile number per store. If you already have one, sign in instead of registering again.")
            (:li "A company administrator reviews every registration; you cannot sign in until it is approved."))
          (:h6 :class "mt-4" "The fields")
          (:dl :class "small mb-0"
            (:dt "Contact person")
            (:dd "The person the store will call or email about this account.")
            (:dt "Email")
            (:dd "A business email; the approval and rejection emails go here.")
            (:dt "Mobile")
            (:dd "10-digit number; used for the one-time code.")
            (:dt "Register as")
            (:dd "Vendor to sell to this store; Customer to buy from it.")
            (:dt "Company legal name")
            (:dd "Exactly as on your GST/PAN, at least 3 letters or digits. It becomes the invoice/document prefix.")
            (:dt "Trade / brand name")
            (:dd "Optional; the name your customers know. Preferred over the legal name for the prefix.")
            (:dt "Registered address")
            (:dd "Street, building and area of the registered premises.")
            (:dt "PIN code")
            (:dd "6 digits; city and state fill automatically.")
            (:dt "City / State")
            (:dd "Confirm the auto-filled values; edit them if needed."))
          (:p :class "small text-muted mt-2" "Company Details apply to B2B registrations - both vendors and business customers fill this block.")
          (:h6 :class "mt-4" "What happens after you submit")
          (:ol :class "small ps-3"
            (:li "Solve the captcha and submit. We send an OTP to your mobile.")
            (:li "The store administrator receives an email and reviews your registration.")
            (:li "We email you when it is approved. Only then can you sign in with your phone and a one-time code.")
            (:li "The confirmation page names the administrator and their contact details for follow-up."))
          (:h6 :class "mt-4" "Tips")
          (:ul :class "small ps-3"
            (:li "Use a business email, not a personal one, so approval mail reaches the right person.")
            (:li "Keep the legal name consistent with your tax records.")
            (:li "If the PIN does not fill the city and state, type them manually."))
          (:p :class "small mb-0" "Need help? Write to "
              (:a :href (format nil "mailto:~A" *HHUBSUPPORTEMAIL*) (cl-who:str *HHUBSUPPORTEMAIL*)) "."))))
    (:script :type "text/javascript"
      (cl-who:str "if (window.matchMedia('(max-width: 991.98px)').matches) { var h=document.getElementById('signupHelp'); if(h){h.classList.remove('show');} var b=document.querySelector('[data-bs-target=\"#signupHelp\"]'); if(b){b.setAttribute('aria-expanded','false');} }"))))

(defun create-widgets-for-custven-signup-page (modelfunc)
  (multiple-value-bind (cmpname cmpaddress cmpcountry signup-error) (funcall modelfunc)
    ;; --- WIDGET 1: Company Header & Read-only Info ---
    (let* ((widget1 (function (lambda ()
                     (cl-who:with-html-output (*standard-output* nil)
                         ;; This widget contains the Company/Tenant Name, Address, and the Reg Type dropdown
                         (:div :class "mb-4"
                           (when signup-error
                             (cl-who:htm
                              (:div :class "alert alert-danger" :role "alert"
                                    (cl-who:str (cl-who:escape-string signup-error)))))
                           (:p :class "text-muted mb-4" (cl-who:str (format nil "Joining: ~A Store" cmpname)))
                           ;; Read-Only Company Name — static label, not a control
                           (:div :class "mb-3 text-start"
                             (:label :class "form-label fw-bold d-block" "Company:")
                             (:div :class "form-control-plaintext border-bottom" (cl-who:str (format nil "~A" cmpname)))
                             (:input :type "hidden" :name "tenant-name" :value (format nil "~A" cmpname)))
                           ;; Read-Only Address — static label, not a control
                           (:div :class "mb-4 text-start"
                             (:label :class "form-label fw-bold d-block" "Address:")
                             (:div :class "form-control-plaintext border-bottom" (cl-who:str (format nil "~A" cmpaddress))))
                           ;; Registration Type Dropdown (CRITICAL for conditional logic)
                           (:div :class "mb-3 text-start"
                             (:label :for "reg-type" :class "form-label" "Register as:")
                             (customer-vendor-dropdown))
                           (:hr))))))
          ;; --- WIDGET 2: Core Registration Details (User Account) ---
	  (widget2 (function (lambda ()
                     (cl-who:with-html-output (*standard-output* nil)
                       (:div :class "mb-4"
                             (:h5 :class "text-primary mb-3" "Your Contact Details")
                             ;; Full Name Field
                             (:div :class "mb-3"
				   (:input :class "form-control" :name "name" :placeholder "Contact Person - Full Name (Required)"
					   :type "text" :required T ))
                             ;; Email Field
                             (:div :class "mb-3"
				   (:input :class "form-control" :name "email" :placeholder "Email (Required)"
					   :type "email" :required T ))
                             ;; Phone Field
                             (:div :class "mb-3"
                               (:input :class "form-control" :name "phone" :placeholder "Your Mobile Number (Required)"
                                       :type "text" :required T))
                             (:hr))))))
          ;; --- WIDGET 3: Conditional Vendor Fields (Tax/Compliance) ---
	  (widget3 (function (lambda ()
                           (cl-who:with-html-output (*standard-output* nil)
                             ;; d-none hides this section initially - controlled by JS based on widget1's dropdown
                             (:div :id "business-fields" :class "border p-3 rounded mb-4"
                               (:h5 :class "mb-3 text-primary" "Company Details")
                               (:p :class "text-muted small" "GSTIN, PAN and payout details are collected later, on your profile.")
                               (:div :class "mb-3"
                                 (:label :class "form-label" "Company legal name")
                                 (:input :class "form-control" :name "company-name" :type "text"
                                         :placeholder "Acme Traders Pvt Ltd (Required)" :maxlength "70"))
                               (:div :class "mb-3"
                                 (:label :class "form-label" "Trade / brand name")
                                 (:input :class "form-control" :name "trade-name" :type "text"
                                         :placeholder "Optional - the name your customers know" :maxlength "70"))
                               (:input :type "hidden" :name "country" :value (cl-who:str (or cmpcountry "IN")))
                               (:div :class "mb-3"
                                 (:label :class "form-label" "Registered address")
                                 (:textarea :class "form-control" :name "biz-address" :id "bizaddress" :rows "2"
                                            :placeholder "Street, building, area"))
                               (:div :class "mb-3"
                                 (:label :class "form-label" "PIN code")
                                 (:input :class "form-control" :name "biz-zipcode" :id "bizzipcode" :type "text"
                                         :maxlength "6" :onkeyup "hhubFillCityState()"
                                         :placeholder "6-digit PIN code - city and state fill in"))
                               (:div :class "mb-3"
                                 (:label :class "form-label" "City")
                                 (:input :class "form-control" :name "biz-city" :id "bizcity" :type "text"))
                               (:div :class "mb-3"
                                 (:label :class "form-label" "State")
                                 (:input :class "form-control" :name "biz-state" :id "bizstate" :type "text"))
                               (:script :type "text/javascript"
					(cl-who:str
					 "function hhubFillCityState(){var p=document.getElementById('bizzipcode').value;
if(!p||p.length!==6)return;
fetch('/hhub/hhubpincodecheck?pincode='+encodeURIComponent(p)).then(function(r){return r.json()}).then(function(d){
if(d&&d.result&&d.result.length){var a=d.result[0];
document.getElementById('bizcity').value=a.city||'';
document.getElementById('bizstate').value=a.state||'';}}).catch(function(){});}
window.addEventListener('DOMContentLoaded',function(){var z=document.getElementById('bizzipcode');if(z){z.addEventListener('change',hhubFillCityState)}});"))
                             )))))
          (widget4 (function (lambda ()
                     (cl-who:with-html-output (*standard-output* nil)
                       (cl-who:str (render-signup-help cmpname))))))
            ;; --- WIDGET 5: Submit Button and Captcha (Optional, but included for completeness) ---
            ;; We'll use 4 widgets and put the last elements here for simplicity,
            ;; or treat them as a part of widget2 for a strict 4-widget division.
            ;; Let's make the final output block part of the main rendering logic for simplicity.

            ;; The overall page structure that wraps the widgets:
          (main-wrapper (function (lambda ()
                          (cl-who:with-html-output (*standard-output* nil)
                            (:div :class "container my-5"
                                  (:div :class "row g-4 justify-content-center align-items-start"
                                        (:div :class "col-lg-7"
					      (with-html-card
						  (:title (format nil "Registration to ~A Store" cmpname)
						   :image-src "/img/logo.png" 
						   :image-alt "Customer Logo"
						   :image-style "width: 200px; height: 200px;")
						(with-html-form-having-submit-event "form-custvensignup" "custsignup1step2"
						  (funcall widget1)
						  (funcall widget2)
						  (funcall widget3)
						  (:div :class "mb-4 text-center"
							(:div :class "g-recaptcha d-inline-block" :data-sitekey *HHUBRECAPTCHAV2KEY*))
						  (:div :class "d-grid gap-2"
							(:button :class "btn btn-lg btn-primary" :type "submit" "Submit Registration")))))
					(:div :class "col-lg-5"
					  (funcall widget4))))
                            (hhub-html-page-footer))))))

      ;; Return only the primary, final wrapper widget to be rendered by the caller
      (list main-wrapper))))

            
(defun com-hhub-transaction-customer&vendor-create-otpstep ()
  (with-mvc-redirect-ui #'create-model-for-customer&vendor-create-otpstep #'create-widgets-for-genericredirect))

(defun create-model-for-customer&vendor-create-otpstep ()
  (let* ((reg-type (hunchentoot:parameter "reg-type"))
	 (captcha-resp (hunchentoot:parameter "g-recaptcha-response"))
	 (paramname (list "secret" "response" ) ) 
	 (paramvalue (list *HHUBRECAPTCHAV2SECRET*  captcha-resp))
	 (param-alist (pairlis paramname paramvalue ))
	 (json-response (json:decode-json-from-string  (map 'string 'code-char(drakma:http-request *HHUBRECAPTCHAURL*
												   :method :POST
												   :parameters param-alist  ))))
	 (name (hunchentoot:parameter "name"))
	 (email (hunchentoot:parameter "email"))
	 (groupname (hunchentoot:parameter "tenant-name"))
	 ;; the vendor/customer now types its own address; "address" here was the STORE's, and fulladdress only fed the slot with it

	 (phone (hunchentoot:parameter "phone"))
	 ;; We are not getting initial password from the customer or vendor as we have moved to OTP based authentication.
	 ;; Customer & vendor passwords will still remain part of the system which can be used for impersonation. 
	 ;;(password (hunchentoot:parameter "password"))
	 ;;(confirmpass (hunchentoot:parameter "confirmpass"))
	 ;;(salt (createciphersalt))
	 ;;(encryptedpass (check&encrypt password confirmpass salt))
	 (company-name (hunchentoot:parameter "company-name"))
	 (trade-name (hunchentoot:parameter "trade-name"))
	 (biz-address (hunchentoot:parameter "biz-address"))
	 (biz-city (hunchentoot:parameter "biz-city"))
	 (biz-state (hunchentoot:parameter "biz-state"))
	 (biz-zipcode (hunchentoot:parameter "biz-zipcode"))
	 (country (hunchentoot:parameter "country"))
	 (tenant-name (hunchentoot:parameter "tenant-name"))
	 (company (select-company-by-name tenant-name))
	 (tenant-id (slot-value company 'row-id))
	 (persona (if (equal reg-type "CUS") "customer" "vendor"))
	 (purpose "newregistration")
	 (context "dodcustregisteraction")
	 (redirectlocation ""))

    
    ;; Start a new session 
    (hunchentoot:start-session)
    ;; Keep the session for 5 mins only. 
    (setf hunchentoot:*session-max-time* (* 60 5))
    ;; The identity block is the SAME for both personas (turn 51), so it is validated once.
    (let ((signup-errors (nst-validate-business-signup
			  :company-name company-name :trade-name trade-name :contact-name name
			  :phone phone :email email :country country
			  :address biz-address :city biz-city :state biz-state
			  :zipcode biz-zipcode)))
      (when signup-errors
	(setf redirectlocation
	      (format nil "/hhub/custsignup1action?cname=~A&err=~A"
		      (hunchentoot:url-encode (or groupname ""))
		      (hunchentoot:url-encode (format nil "~{~A~^; ~}" (mapcar #'cdr signup-errors))))))
      (when (and (equal reg-type "VEN") (null signup-errors))
	(progn
	      (logiamhere (format nil "Registration type is Vendor ~A" reg-type))
	      (let ((vendor (make-instance 'dod-vend-profile
				     :name name
				     :legal-name company-name
				     :trade-name trade-name
				     :address biz-address
				     :email email 
				     :phone phone
				     :city biz-city
				     :state biz-state
				     :zipcode biz-zipcode
				     :country country
				     :approved-flag "N"
				     :active-flag "Y"
				     :approval-status "PENDING"
				     :tenant-id tenant-id
				     :push-notify-subs-flag "N"
				     :deleted-state "N"
				     ;; seed the invoice settings now: a NULL column reads back as the
				     ;; DAL void-value "undefined" and the first update WRITES that text.
				     :invoice-settings (nst-invoicesettings-seed-string)
				     ;; the public invoice link is SIGNED with this salt; with none the
				     ;; first invoice dies on "vendor N has no SALT to sign it with".
				     :salt (createciphersalt))))
		(setf (hunchentoot:session-value :newvendorcreate) vendor)
		(setf redirectlocation (generateotp&redirect persona purpose phone context)))))
      (when (equal reg-type "CUS")
	(cond
	  ((duplicate-customerp phone company)
	   (progn
	     (hunchentoot:remove-session hunchentoot:*session*)
	     (setf redirectlocation (format nil "/hhub/duplicate-cust.html?email=~A&phone=~A" email phone))))
	  (T
	   (let ((customer (make-instance 'dod-cust-profile
					  :name name
					  :legal-company-name company-name
					  :company-name trade-name
					  :address biz-address
					  :email email
					  :birthdate nil
					  :phone phone
					  :city biz-city
					  :state biz-state
					  :zipcode biz-zipcode
					  :country country
					  :approved-flag "N"
					  :active-flag "Y"
					  :approval-status "PENDING"
					  :tenant-id tenant-id
					  :cust-type "STANDARD"
					  :deleted-state "N")))
	     (setf (hunchentoot:session-value :newcustomercreate) customer)
	     (setf redirectlocation (generateotp&redirect persona purpose phone context)))))))
    ;; Universal Check 1: Check whether captcha has been solved (If this applies to ALL types)
    (when (null (cdr (car json-response))) (dod-response-captcha-error))
    
    (setf (hunchentoot:session-value :reg-type) reg-type)
    (setf (hunchentoot:session-value :company) company)
    
    
    (function (lambda ()
	  (values redirectlocation)))))
   

(defun com-hhub-transaction-customer&vendor-create ()
  (let* ((reg-type (hunchentoot:session-value :reg-type))
	 (company (hunchentoot:session-value :company))
	 (customer (hunchentoot:session-value :newcustomercreate))
	 (vendor (hunchentoot:session-value :newvendorcreate))
	 (params nil))
        (logiamhere (format nil "Registration type is ~A and session is ~A" reg-type hunchentoot:*session*))
    ;; Let us clear the session we created in previous pages. 
      (hunchentoot:remove-session hunchentoot:*session*)
    ;; Preparing for security policy execution. 
    (setf params (acons "company" company params))
    (setf params (acons "uri" (hunchentoot:request-uri*)  params))
    (with-hhub-transaction "com-hhub-transaction-customer&vendor-create" params 
      (cond
      	((equal reg-type "VEN")
	 (progn
	   ;; 1 
	   (clsql:update-records-from-instance vendor)
	   (sleep 1) ; Sleep for 1 second after creating the vendor record.  
	   (progn
	     (create-vendor-tenant vendor "Y" company)
	     ;; 2
	     (create-free-shipping-method *HHUBFREESHIPMINORDERAMT*  vendor company)
	     ;; the delivery charge can only print as a LINE, and a line needs a product row
	     (create-freight-product-for-vendor vendor company)
	     ;; one editable SALE row, so the catalogue and the invoice step are not empty
	     (create-default-product-for-vendor vendor company)
	     ;; one payment-method row, so the vendor's session has payment settings to read
	     (create-default-vendor-payment-methods vendor company)
	     ;; 3  E1: vendor-specific mail, not the legacy customer welcome (see onboarding-journeys-CONTEXT.md)
	     (send-vendor-registered-email vendor company)
	     ;; E2: the company administrator is told, or nobody ever approves
	     (send-vendor-admin-pending-email vendor company))
	   ;; 4
	   (let* ((tenant-id (slot-value company 'row-id))
		  (admins (select-compadmin-contacts-for-tenant tenant-id))
		  (contact (or (find-if (lambda (a) (getf a :email)) admins)
			       (first admins)))
		  (admin-emailed (find-if (lambda (a) (getf a :email)) admins)))
	     (with-no-navbar-page "Vendor registration received"
	       (:div :class "container"
		 (:div :class "row"
		   (:div :class "col-md-8 col-md-offset-2"
		     (:div :class "panel panel-default"
		       (:div :class "panel-heading"
			 (:h3 :class "panel-title" "Vendor registration received"))
		       (:div :class "panel-body"
			 (:p "Thank you, " (:strong (cl-who:str (slot-value vendor 'name)))
			     ". Your vendor registration with "
			     (:strong (cl-who:str (slot-value company 'name))) " has been received.")
			 (:div :class "alert alert-info"
			   (:h4 "Approval is pending")
			   (:p "A company administrator at "
			       (:strong (cl-who:str (slot-value company 'name)))
			       " must review and approve your registration before you can sign in.")
			   (if admin-emailed
			       (cl-who:htm (:p "We have emailed the administrator about your registration."))
			       (cl-who:htm (:p "We could not find an administrator email on file. Please contact the store or our support team."))))
			 (when contact
			   (cl-who:htm
			    (:div :class "well"
			      (:h4 "Your approval contact")
			      (when (getf contact :name)
				(cl-who:htm (:p (:strong (cl-who:str (getf contact :name))))))
			      (when (getf contact :email)
				(cl-who:htm (:p "Email: " (:a :href (format nil "mailto:~A" (getf contact :email))
							     (cl-who:str (getf contact :email))))))
			      (when (getf contact :phone)
				(cl-who:htm (:p "Phone: " (cl-who:str (getf contact :phone)))))
			      (:p :class "text-muted" "Quote your registered phone number and company name when you follow up."))))
			 (:h4 "What happens next")
			 (:ol
			  (:li "The company administrator reviews your registration.")
			  (:li "We email you as soon as it is approved.")
			  (:li "Only then can you sign in - with your phone and a one-time code. There is no password."))
			 (:p "There is nothing else you need to do right now.")
			 (:p "Need help? Write to "
			     (:a :href (format nil "mailto:~A" *HHUBSUPPORTEMAIL*)
				 (cl-who:str *HHUBSUPPORTEMAIL*))
			     ".")
			 (:a :class "btn btn-default" :href "/hhub/dodcustindex" "Return to store"))))))))))
        ((equal reg-type "CUS")  
	 (progn 
	   ;; 1 
	   (clsql:update-records-from-instance customer)
	   ;; 2  C1: buyer-specific mail, not the legacy B2C welcome (see customeronboarding-EMAILS.md)
	   (send-customer-registered-email customer company)
	   ;; C2: the company administrator is told, or nobody ever approves
	   (send-customer-admin-pending-email customer company)
	   ;; 3
	   (with-no-navbar-page "Welcome to Nine Stores platform"
	     (:h3 (cl-who:str(format nil "Your record has been successfully added" )))
	     (:a :href "/hhub/customer-login.html" "Customer Login"))))))))




(defun dod-response-passwords-do-not-match-error ()
   (with-standard-customer-page (:title "Passwords do not match error.")
    (:h2 "Passwords do not match. Please try again. ")
    	(:a :class "btn btn-primary" :role "button" :onclick "goBack();"  :href "#" (:i :class "fa-solid fa-arrow-left" "Go Back"))))
(defun dod-response-captcha-error ()
  (with-standard-customer-page (:title "Captcha response error from Google")
    (:h2 "Captcha response error from Google. Looks like some unusual activity. Please try again later")))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; DUPLICATE CUSTOMER PAGE ;;;;;;;;;;;;;;;;;;;;;;
(defun dod-controller-duplicate-customer ()
  (with-mvc-ui-page "Duplicate Customer"  #'create-model-for-duplicate-customer-page  #'create-widgets-for-duplicate-customer-page :role :customer))

(defun create-model-for-duplicate-customer-page ()
  (let ((dupcustpage (funcall (nst-get-cached-customer-template-func :templatenum 1)))
	(customeremail (hunchentoot:parameter "email"))
	(customerphone (hunchentoot:parameter "phone")))
    (setf dupcustpage (cl-ppcre:regex-replace-all "%Customer Email%" dupcustpage (or customeremail "")))
    (setf dupcustpage (cl-ppcre:regex-replace-all "%Customer Phone%" dupcustpage (or customerphone "")))
    (function (lambda ()
      (values dupcustpage)))))

(defun create-widgets-for-duplicate-customer-page (modelfunc)
  (multiple-value-bind (dupcustpage) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil)
		       (cl-who:str dupcustpage))))))
      (list widget1))))
;;;;;;;;;;;;;;;;;;;;;; END DUPLICATE CUSTOMER PAGE ;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun dod-controller-company-search-action ()
  (let*  ((qrystr (hunchentoot:parameter "accountlivesearch"))
	  (company-list (if (not (equal "" qrystr)) (select-companies-by-name qrystr))))
    (ui-list-companies company-list)))

(defun dod-controller-company-search-page ()
  (handler-case
      (progn  (if (equal (caar (clsql:query "select 1" :flatp nil :field-names nil :database *dod-db-instance*)) 1) T)	      
	      (with-no-navbar-page-v2 "Welcome to Nine Stores platform" 
		(:br)
		(:h2 "Store Search.")
		(:div :id "custom-search-input"
		      (with-html-search-form "idcompanysearch" "companysearch" "idaccountlivesearch" "accountlivesearch"  "companysearchaction" "onkeyupsearchform1event();" "Enter Store Name..."
			(submitsearchform1event-js "#idaccountlivesearch" "#accountlivesearchresult" )))
		(:div :id "accountlivesearchresult")
		(:hr)
		(with-html-div-row
		  (with-html-div-col
		    (:a :class "order-box"  :href "hhubnewcommstorerequest?cmp-type=COMMUNITY"  "Store Not Found? Create New Public Store For Your Pincode - FREE!"))
		  (with-html-div-col :style "display: none;"
		    (:a :class "order-box"  :href "pricing"  "New Grocery, Mobile, Apparel, Electronics Store.")))
		(:hr)
		;; whenever one or more than one search forms are used, remember to call the searchformevent-js function. 
		(hhub-html-page-footer)))
    
    (clsql:sql-database-data-error (condition)
      (when (equal (clsql:sql-error-error-id condition) 2006 )
	(nst-db-refresh)
	))))


(defun dod-controller-customer-password-reset-action ()
  (let* ((pwdresettoken (hunchentoot:parameter "token"))
	 (rstpassinst (get-reset-password-instance-by-token pwdresettoken))
	 (user-type (if rstpassinst (slot-value rstpassinst 'user-type)))
	 (password (hunchentoot:parameter "password"))
	 (newpassword (hunchentoot:parameter "newpassword"))
	 (confirmpassword (hunchentoot:parameter "confirmpassword"))
	 (salt (createciphersalt))
	 (encryptedpass (check&encrypt newpassword confirmpassword salt))
	 (email (if rstpassinst (slot-value rstpassinst 'email)))
	 (customer (select-customer-by-email email))
	 (present-salt (if customer (slot-value customer 'salt)))
	 (present-pwd (if customer (slot-value customer 'password)))
	 (password-verified (if customer  (check-password password present-salt present-pwd))))
     (cond 
       ((or  (not password-verified)  (null encryptedpass)) (dod-response-passwords-do-not-match-error)) 
       ;Token has expired
       ((and (equal user-type "CUSTOMER")
		 (clsql-sys:duration> (clsql-sys:time-difference (clsql-sys:get-time) (slot-value rstpassinst 'created))  (clsql-sys:make-duration :minute *HHUBPASSRESETTIMEWINDOW*))) (hunchentoot:redirect "/hhub/hhubpassresettokenexpired.html"))
       ((and password-verified encryptedpass) (progn 
       (setf (slot-value customer 'password) encryptedpass)
       (setf (slot-value customer 'salt) salt) 
       (update-customer customer)
       (hunchentoot:redirect "/hhub/customer-login.html"))))))
 


(defun dod-controller-customer-password-reset-page ()
  (let ((token (hunchentoot:parameter "token")))
    (with-standard-customer-page (:title "Password Reset") 
      (:div :class "row" 
	    (:div :class "col-xs-12 col-sm-12 col-md-12 col-lg-12"
		  (with-html-form "form-customerchangepin" "hhubcustpassreset"  
					;(:div :class "account-wall"
		    (:h1 :class "text-center login-title"  "Change Password")
		    (:div :class "form-group"
			  
			  (:input :class "form-control" :name "token" :value token :type "hidden"))
		    (:div :class "form-group"
			  (:label :for "password" "Password")
			  (:input :class "form-control" :name "password" :value "" :placeholder "Enter OTP from Email Old" :type "password" :required T))
		    (:div :class "form-group"
			  (:label :for "newpassword" "New Password")
			  (:input :class "form-control" :id "newpassword" :data-minlength "8" :name "newpassword" :value "" :placeholder "New Password" :type "password" :required T))
		    (:div :class "form-group"
			  (:label :for "confirmpassword" "Confirm New Password")
			  (:input :class "form-control" :name "confirmpassword" :value "" :data-minlength "8" :placeholder "Confirm New Password" :type "password" :required T :data-match "#newpassword"  :data-match-error "Passwords dont match"  ))
		    (:div :class "form-group"
			  (:button :class "btn btn-lg btn-primary btn-block" :type "submit" "Submit"))))))))


(defun dod-controller-customer-generate-temp-password ()
  (let* ((token (hunchentoot:parameter "token"))
	 (rstpassinst (get-reset-password-instance-by-token token))
	 (user-type (if rstpassinst (slot-value rstpassinst 'user-type)))
	 (url (format nil "~A/hhub/hhubcustpassreset.html?token=~A" *siteurl* token))
	 (email (if rstpassinst (slot-value rstpassinst 'email))))
    
    (cond 
      ((and (equal user-type "CUSTOMER")
	    (clsql-sys:duration< (clsql-sys:time-difference (clsql-sys:get-time) (slot-value rstpassinst 'created))  (clsql-sys:make-duration :minute *HHUBPASSRESETTIMEWINDOW*)))
       (let* ((customer (select-customer-by-email email))
	      (newpassword (reset-customer-password customer)))
					;send mail to the customer with new password 
	 (send-temp-password customer newpassword url)
	 (hunchentoot:redirect "/hhub/hhubpassresetmailsent.html")))	  
      ((and (equal user-type "CUSTOMER")
	    (clsql-sys:duration> (clsql-sys:time-difference (clsql-sys:get-time) (slot-value rstpassinst 'created))  (clsql-sys:make-duration :minute *HHUBPASSRESETTIMEWINDOW*))) (hunchentoot:redirect "/hhub/hhubpassresettokenexpired.html"))
	   ((equal user-type "VENDOR") ())
	   ((equal user-type "EMPLOYEE") ()))))


(defun dod-controller-customer-reset-password-action-link ()
  (let* ((email (hunchentoot:parameter "email"))
	 (customer (select-customer-by-email email))
	 (token (format nil "~A" (uuid:make-v1-uuid )))
	 (user-type (hunchentoot:parameter "user-type"))
	 (tenant-id (if customer (slot-value customer 'tenant-id)))
	 (captcha-resp (hunchentoot:parameter "g-recaptcha-response"))
	 (url (format nil "~A/hhub/hhubcustgentemppass?token=~A" *siteurl* token))
	 (paramname (list "secret" "response" ) ) 
	 (paramvalue (list *HHUBRECAPTCHAV2SECRET*  captcha-resp))
	 (param-alist (pairlis paramname paramvalue ))
	 (json-response (json:decode-json-from-string  (map 'string 'code-char(drakma:http-request "https://www.google.com/recaptcha/api/siteverify"
												 :method :POST
												 :parameters param-alist)))))
    
    (cond 	 ; Check whether captcha has been solved 
      ((null (cdr (car json-response))) (dod-response-captcha-error))
      ((null customer) (hunchentoot:redirect "/hhub/hhubinvalidemail.html"))
					; if customer is valid then create an entry in the password reset table. 
      ((and (equal user-type "CUSTOMER") customer)
       (progn 
	 (create-reset-password-instance user-type token email  tenant-id)
					; temporarily disable the customer record 
	 (setf (slot-value customer 'active-flag) "N")
	 (update-customer customer) 
					; Send customer an email with password reset link. 
	 (send-password-reset-link customer url)
	 (hunchentoot:redirect "/hhub/hhubpassresetmaillinksent.html"))))))



(defun modal.customer-forgot-password() 
  (cl-who:with-html-output (*standard-output* nil)
    (:div :class "row" 
	  (:div :class "col-xs-12 col-sm-12 col-md-12 col-lg-12"
		(:form :id (format nil "form-customerforgotpass") :data-toggle "validator"  :role "form" :method "POST" :action "hhubcustforgotpassactionlink" :enctype "multipart/form-data" 
		      (:h1 :class "text-center login-title"  "Forgot Password")
		      (:div :class "form-group"
			    (:input :class "form-control" :name "email" :value "" :placeholder "Email" :type "email" :required "true")
			    (:input :class "form-control" :name "user-type" :value "CUSTOMER"  :type "hidden" :required "true"))
			    
	 	     (:div :class "form-group"
			(:div :class "g-recaptcha" :data-sitekey *HHUBRECAPTCHAV2KEY* ))
		      (:div :class "form-group"
			    (:button :class "btn btn-lg btn-primary btn-block" :type "submit" "Reset Password")))))))


(defun dod-controller-customer-loginpage ()
  (handler-case 
      (progn  
	(if (equal (caar (clsql:query "select 1" :flatp nil :field-names nil :database *dod-db-instance*)) 1) T)      
	(if (is-dod-cust-session-valid?)  
	    (hunchentoot:redirect "/hhub/dodcustindex")
	    (with-standard-customer-page-v2 "Welcome Customer"
	      (with-html-div-row
		(with-html-div-col-12
		  (with-html-card
			(:title "Customer Login"
			 :image-src "/img/logo.png" 
			 :image-alt "Customer Login"
			 :image-style "width: 200px; height: 200px;")
	    	    (:form :class "form-custsignin" :role "form" :method "POST" :action "dodcustlogin" :data-toggle "validator"
			     (:div :class "form-group"
				   (:input :class "form-control" :name "phone" :placeholder "Enter RMN. Ex: 9999999999" :type "number" :required "true" ))
			     (:div :class "form-group"
				   (:input :class "form-control" :name "password" :placeholder "password=Welcome1" :type "password"  :required "true" ))
			     (:div :class "form-group"
				   (:button :class "btn btn-lg btn-primary btn-block" :type "submit" "Login")))
		      (:a :data-bs-toggle "modal" :data-bs-target (format nil "#idcustforgotpass-modal")  :href "#"  "Forgot Password?")
		      (modal-dialog-v2 "idcustforgotpass-modal" "Forgot Password?" (modal.customer-forgot-password))
		      (hhub-html-page-footer)))))))
	
    (clsql:sql-database-data-error (condition)
      (if (equal (clsql:sql-error-error-id condition) 2013 ) (progn
							       (nst-db-refresh)
							       (hunchentoot:redirect "/hhub/hhubcustloginv2"))))))


(defun dod-controller-customer-otploginpage.old ()
  (handler-case 
      (progn  
	(if (equal (caar (clsql:query "select 1" :flatp nil :field-names nil :database *dod-db-instance*)) 1) T)      
	;; if customer is already logged in, then logout and show the login page
	(if (is-dod-cust-session-valid?)
	    (hunchentoot:remove-session hunchentoot:*session*))
	(with-standard-customer-page-v2 "Welcome Customer" 
	      (with-html-div-row
		(with-html-div-col-12
		  (with-html-card
			(:title "Customer Login" 
			 :image-src "/img/logo.png"
			 :image-alt "Customer Login"
			 :image-style "width: 200px; height: 200px;")
	    	    (with-html-form-having-submit-event  "form-custsignin" "hhubcustloginotpstep" :data-toggle "validator"
		      (:div :class "form-group"
			    (:input :class "form-control" :name "phone" :placeholder "Enter RMN. Ex: 9999999999" :type "number" :required "true" ))
		      (:div :class "form-group"
			    (:button :class "btn btn-lg btn-primary btn-block" :type "submit" "Get OTP")))
	      (hhub-html-page-footer))))))
	(clsql:sql-database-data-error (condition)
	  (if (equal (clsql:sql-error-error-id condition) 2013 ) (progn
								   (nst-db-refresh)
								   (hunchentoot:redirect "/hhub/customer-login.html"))))))

(defun dod-controller-customer-otploginpage ()
  (handler-case
      (progn
        (when (equal (caar (clsql:query "select 1"
                                        :flatp nil :field-names nil
                                        :database *dod-db-instance*)) 1)
          t)
        ;; if customer is already logged in, then logout and show the login page
        (if (is-dod-cust-session-valid?)
            (hunchentoot:remove-session hunchentoot:*session*))
        (with-standard-page-template-v3
            "Customer OTP Login | Nine Stores"
            (lambda ()
              (cl-who:htm
                (:nav :class "bg-gray-950/80 backdrop-blur-md text-white p-4 shadow-md"
                  (:div :class "container mx-auto flex justify-between items-center"
                    (:div :class "text-lg font-semibold tracking-wide"
                      "Nine Stores Customer Portal")
                    (:div
                      (:a :href "/" :class "text-gray-300 hover:text-white transition"
                          "← Back to Home"))))))
          (:div :class "bg-white/10 backdrop-blur-md border border-white/20 rounded-2xl shadow-2xl w-[90%] max-w-md p-8 text-center text-white"
                (:img :src "/img/logo.png" :alt "Nine Stores Logo" :class "mx-auto mb-6 w-28 h-28 rounded-full shadow-lg border border-white/10 bg-white/10 p-2")
                (:h1 :class "text-2xl font-bold mb-2" "Welcome to Nine Stores")
                (:p :class "text-gray-300 mb-6" "Customer OTP Login Portal")
                (with-catch-submit-event "idform-custsignin"
                  (:form :id "custsigninwithotp" :method "POST" :action "hhubcustloginotpstep" :class "space-y-5"
                         (:div
                          (:input :type "number"
                                  :id "phone"
                                  :name "phone"
                                  :placeholder "Enter RMN. Ex: 9999999999"
                                  :required "true"
                                  :class "w-full px-4 py-3 bg-white/20 border border-white/30 rounded-lg focus:outline-none focus:ring-2 focus:ring-[#38bdf8] placeholder-gray-300 text-white"))
                         (:button :type "submit"
                                  :class "w-full py-3 bg-gradient-to-r from-[#38bdf8] to-[#3b82f6] hover:opacity-90 rounded-lg text-white font-semibold text-lg shadow-md transition"
                                  "Get OTP")))
                (:div :class "my-6 border-t border-white/20")
                (:footer :class "mt-8 text-xs text-gray-400" "&copy 2026 Nine Stores. All rights reserved."))))
    (clsql:sql-database-data-error (condition)
      (if (equal (clsql:sql-error-error-id condition) 2013 ) (progn
							       (nst-db-refresh)
							       (hunchentoot:redirect "/hhub/customer-login.html"))))))

(defun is-dod-cust-session-valid? ()
  (if hunchentoot:*session* T NIL))

;; This is pure function. 
(defun product-qty-add-html (product product-pricing)
  (let* ((prd-id (slot-value product 'row-id))
	 (images-str (slot-value product 'prd-image-path))
	 (imageslst (safe-read-from-string images-str))
	 (units-in-stock (slot-value product 'units-in-stock))
	 (prd-name (slot-value product 'prd-name)))
  (cl-who:with-html-output (*standard-output* nil)
    (with-html-form  (format nil "form-addproduct")  "dodcustaddtocart" 
      (:input :type "hidden" :name "prd-id" :value (format nil "~A" prd-id))
      (:p :class "product-name"  (cl-who:str prd-name))
      (:a :href (format nil "prddetailsforcust?id=~A" prd-id) (render-single-product-image prd-name imageslst images-str "100" "83"))
      (product-price-with-discount-widget product product-pricing)
      ;; Qty increment and decrement control.
      (html-range-control "prdqty" prd-id "1" (max (mod units-in-stock 20) 10) "1" "1")
      (:div :class "form-group" 
	    (:input :type "submit"  :class "btn btn-primary" :value "Add To Cart"))))))

;; This is a pure function. 
(defun product-qty-edit-html (product oitem)
  (let* ((prd-id (slot-value product 'row-id))
	 (prd-image-path (slot-value product 'prd-image-path))
	 (description (slot-value product 'description))
	 (current-price (slot-value product 'current-price))
	 (qty-per-unit (slot-value product 'qty-per-unit))
	 (units-in-stock (slot-value product 'units-in-stock))
	 (prd-name (slot-value product 'prd-name))
	 (itemqty (slot-value oitem 'prd-qty)))
    (cl-who:with-html-output (*standard-output* nil)
      (:form :class "form-editproduct" :id (format nil "format-editproduct~A" prd-id) :method "POST" :action "dodcustupdatecart"
	     (:input :type "hidden" :name "prd-id" :value (format nil "~A" prd-id))
	     (:p :class "product-name"  (cl-who:str prd-name))
	     (:a :href (format nil "prddetailsforcust?id=~A" prd-id) 
		 (:img :src  (format nil "~A" prd-image-path) :height "83" :width "100" :alt prd-name " "))
	     (:p (:span :class "label label-info" (cl-who:str (format nil "Rs. ~$ / ~A"  current-price qty-per-unit))))
	     ;; 🚨 NST-PLAIN-EXCERPT + ESCAPE, NEVER A RAW SUBSEQ: product 75's description is authored markup
	     ;; with a YouTube <iframe>, and cutting it at 150 characters shipped `<iframe wid` — an
	     ;; unterminated tag that swallowed the rest of the row, THIS modal's close, the remove button
	     ;; below and the next cart row. See the helper's note in core/dod-bl-utl.lisp.
	     (:p (cl-who:str (cl-who:escape-string (nst-plain-excerpt description 150))))
	     ;; Qty increment and decrement control.
	     (html-range-control "prdqty"  prd-id "1" (max (mod units-in-stock 20) 10) itemqty "1")
	     (:div :class "form-group" 
		   (:input :type "submit"  :class "btn btn-primary" :value "Update"))))))


(defun product-subscribe-html (prd-id) 
  (let* ((productlist (hunchentoot:session-value :login-prd-cache))
	 (product (search-item-in-list 'row-id prd-id  productlist))
	 (prd-image-path (slot-value product 'prd-image-path))
	 (prd-id (slot-value product 'row-id))
	 (prd-name (slot-value product 'prd-name))
	 (upbtn (format nil "up_~A" prd-id))
	 (downbtn (format nil "down_~A" prd-id)))
    
 (cl-who:with-html-output (*standard-output* nil)
   (:div :align "center" :class "row account-wall" 
	 (:div :class "col-sm-12  col-xs-12 col-md-12 col-lg-12"
	       (:div  :class "row" 
		     (:div  :class "col-xs-12" 
			     (:a :href (format nil "prddetailsforcust?id=~A" prd-id) 
				 (:img :src  (format nil "~A" prd-image-path) :height "83" :width "100" :alt prd-name " "))))
			(:form :class "form-oprefadd" :role "form" :method "POST" :action "dodcustaddopfaction"
			    (:div :class "form-group row"  
			          (:input :type "hidden" :id (format nil "product-id~A" prd-id) :name "product-id" :value (format nil "~a" (slot-value product 'row-id))))
				 ; (products-dropdown "product-id"  (hunchentoot:session-value :login-prd-cache)))
				 
				 ;(:div :class "inputQty"
				  ;     (:span :class "up" "up" )
				   ;    (:input :type "text" :maxlength "6" :name "oa_quantity" :class "input-quantity"  :value "1")
				    ;   (:span :class "down" "down"))
				 (:div  :class "inputQty row" 
			     (:div :class "col-xs-4"
				   (:a :class "down btn btn-primary" :id downbtn :onClick "minusbtnclick(this.id);" :href "#" (:i :class "fa-solid fa-minus"))) 
			     (:div :class "form-group col-xs-4" 
				   (:input :class "form-control input-quantity" :readonly "true"  :name "prdqty" :id (format nil "prdqtyfor_~A" prd-id)  :value "1"  :min "1" :max 10  :type "number"))
			     (:div :class "col-xs-4"
				   (:a :class "up btn btn-primary" :id upbtn :onClick "plusbtnclick(this.id);" :href "#" (:span :class "fa-solid fa-plus"))))
				  
			    (:div :class "form-group row" 
				  (:label :class "checkbox-inline" (:input :type "checkbox" :name "subs-mon" :value "Monday" :checked "" "Monday"))
				  (:label :class "checkbox-inline" (:input :type "checkbox" :name "subs-tue" :value "Tuesday" :checked "" "Tuesday"))
				  (:label :class "checkbox-inline" (:input :type "checkbox" :name "subs-wed" :value "Wednesday" :checked "" "Wednesday")))
			    (:div :class "form-group row" 
				  (:label :class "checkbox-inline" (:input :type "checkbox" :name "subs-thu" :value "Thursday" :checked "" "Thursday"))
				  (:label :class "checkbox-inline" (:input :type "checkbox" :name "subs-fri" :value "Friday" :checked "" "Friday"))
				  (:label :class "checkbox-inline" (:input :type "checkbox" :name "subs-sat" :value "Saturday" :checked "" "Saturday"))
				  (:label :class "checkbox-inline"  (:input :type "checkbox" :name "subs-sun"  :value "Sunday" :checked "" "Sunday" )))
			    
			    (:div :class "form-group" 
			    (:input :type "submit"  :class "btn btn-primary" :value "Subscribe"))))))))
			    




(defun display-orddatereqdate-text-widget ()
  (cl-who:with-html-output-to-string (*standard-output* nil)
    (with-html-div-row
      (with-html-div-col-10 
	(:h1 :class "text-center login-title"  "Personal Details & Shipping Address")
	(:div  :class "form-group" (:label :for "orddate" "Order Date" )
	       (:input :class "form-control" :name "orddate" :value (cl-who:str (get-date-string (clsql-sys::get-date))) :type "text"  :readonly T  ))))
      (with-html-div-row
	(with-html-div-col-10 
	  (:div :class "form-group"  (:label :for "reqdate" "Preferred Delivery Date - Click To Change" )
		(:input :class "form-control" :name "reqdate" :id "required-on" :placeholder  (cl-who:str (format nil "~A. Click to change" (get-date-string (clsql::date+ (clsql::get-date) (clsql::make-duration :day 1))))) :type "text" :value (get-date-string (clsql-sys:date+ (clsql-sys:get-date) (clsql-sys:make-duration :day 1)))))))))



(defun display-phone-text-widget (phone tabindex)
  (cl-who:with-html-output-to-string (*standard-output* nil)
    (with-html-div-row
      (with-html-div-col-8
        (:div :class "form-group"
              (:label :for "phone" "Phone")
              (:input :class "form-control"
                      :type "tel"
                      :id "cust-phone"
                      :name "phone"
                      :value phone
                      :placeholder "Mobile Phone (10 digits)"
                      :maxlength "10"
                      :pattern "[0-9]{10}"
                      :tabindex tabindex
                      :required t
                      :oninput "checkExistingAddress(this.value);"))))))

(defun display-saved-addresses-widget ()
  (cl-who:with-html-output-to-string (*standard-output* nil)
    (with-html-div-row
      (with-html-div-col-12
        (:div :id "saved-addresses-section" :style "display:none;"
              (:h5 "Use a saved address:")
              (:div :id "saved-address-tiles"
                    :class "d-flex flex-wrap gap-2"))))))

(defun display-address-consent-widget ()
  (cl-who:with-html-output-to-string (*standard-output* nil)
    (with-html-div-row
      (with-html-div-col-12
        (:div :class "form-check mt-3"
              (:input :type "checkbox"
                      :class "form-check-input"
                      :id "saveaddressconsent"
                      :name "saveaddressconsent"
                      :value "Y")
              (:label :class "form-check-label"
                      :for "saveaddressconsent"
                      "Save this address for future orders?"))))))

(defun display-name&email-widget (name email tabindex)
  (cl-who:with-html-output-to-string (*standard-output* nil)
    (with-html-div-row
      (with-html-div-col-8
	(:div :class "form-group" (:label :for "custname" "Name" )
	      (:input :id "custname" :class "form-control" :type "text" :class "form-control" :name "custname" :value name :placeholder "Name" :tabindex tabindex :required T))))
    (with-html-div-row
      (with-html-div-col-8
	(:div :class "form-group" (:label :for "email" "Email" )
	      (:input :id "email" :class "form-control" :type "email" :class "form-control" :name "email" :value email :placeholder "Email" :data-error "That email address is invalid" :tabindex (+ tabindex 1)))))))

(defun display-shipping&billing-widget (address zipcode city state )
  (let ((charcountid1 (format nil "idchcount~A" (hhub-random-token 3))))
    (cl-who:with-html-output-to-string (*standard-output* nil)
      ;; Row for Shipping and Billing Address. 
      (with-html-div-row
	(with-html-div-col-6
	  (:p "Shipping"))
	(with-html-div-col-6
	  (:p "Billing")
	  (:div :class "form-check"
		(:input :type "checkbox" :id "billsameasshipchecked" :name "billsameasshipchecked" :value  "Y" :onclick "displaybillingaddress();" :tabindex "9"  :checked "true")
		(:label :class "form-check-label" :style "font-size: 0.7rem;" :for "billsameasshipchecked" "&nbsp;&nbsp;Same as Shipping Address"))))
      
      (with-html-div-row
	(with-html-div-col-8
	  (:div :class "form-group" (:label :for "shipaddress" "Shipping Address")
		(:textarea :class "form-control" :id "shipaddress" :name "shipaddress"  :rows "3" :onkeyup (format nil "countChar(~A.id, this, 200)" charcountid1)  :tabindex "5" (cl-who:str (format nil "~A" address))))
	  (:div :id charcountid1 :class "form-group")
	  (:div :class "form-group" (:label :for "shipzipcode" "Confirm Pincode." )
		(:input :class "form-control" :type "text" :class "form-control" :inputmode "numeric" :maxlength "6" :id "shipzipcode" :name "shipzipcode" :value zipcode :placeholder "Pincode" :tabindex "8"  :oninput "this.value=this.value.replace(/[^0-9]/g,'');"))
	  (:div :class "form-group"
		(:span :id "areaname" :class "label label-info" ""))
	  (:div :class "form-group" (:label :for "city" "City" )
		(:input :class "form-control" :type "text" :class "form-control" :name "shipcity" :value city :id "shipcity" :placeholder "City"  :required T))
	  (:div :class "form-group" (:label :for "state" "State" )
		(:input :class "form-control" :type "text" :class "form-control" :name "shipstate" :value state :id "shipstate"  :placeholder "State"  :required T ))
	  (cl-who:str (display-gst-widget))))
      
      (with-html-div-row :id "billingaddressrow" :style "display: none;" 
	(with-html-div-col-8
	  (:div :class "form-group" (:label :for "shipaddress" "Billing Address" )
		(:textarea :class "form-control" :name "billaddress" :id "billaddress" :rows "3"  :tabindex "7"))
	  (:div :class "form-group" (:label :for "zipcode" "Pincode" )
		(:input :class "form-control" :type "text" :class "form-control" :inputmode "numeric" :maxlength "6" :id "billzipcode" :name "billzipcode" :tabindex "8" :placeholder "Pincode" ))
	  (:div :class "form-group" (:label :for "city" "City" )
		(:input :class "form-control" :type "text" :class "form-control" :name "billcity" :id "billcity"  :placeholder "City" ))
	  (:div :class "form-group" (:label :for "state" "State" )
		(:input :class "form-control" :type "text" :class "form-control" :name "billstate" :id "billstate" :placeholder "State" )))))))

(defun display-gst-widget ()
  "The buyer's GST identity. ⚠ IT IS RENDERED ON THE ADDRESS FORM NOW — it used to exist here and be called
   from nowhere, so gstnumber was always NIL and the B2B branch (exclusive delivery tax) was unreachable.
   The fields are VISIBLE by default (the checkbox still hides them on request), and they are PREFILLED
   from the customer's own record, because a registered buyer should not have to retype a GSTIN the
   profile already holds — that value is what makes the cart treat the sale as B2B."
  (let* ((customer (or (hunchentoot:session-value :login-customer)
                       (hunchentoot:session-value :temp-guest-customer)))
         (gstin (or (ignore-errors (slot-value customer 'gstin)) ""))
         (legal (or (ignore-errors (slot-value customer 'legal-name)) "")))
    (cl-who:with-html-output-to-string (*standard-output* nil)
      (with-html-div-row
        (with-html-div-col
          (:h4 "GST (optional, for a registered business)"))
        (with-html-div-col
          (:div :class "form-check"
                (:input :type "checkbox" :id "claimitcchecked" :name "claimitcchecked" :value "claimitcchecked"
                        :onclick "displaygstdetails();")
                (:label :class "form-check-label" :for "claimitcchecked" "&nbsp;&nbsp;GST Invoice"))))
      (with-html-div-row :id "gstdetailsfororder"
        (with-html-div-col
          (:div :class "form-group" (:label :for "gstnumber" "GST Number")
                (:input :class "form-control" :type "text" :name "gstnumber" :value gstin
                        :tabindex "9" :placeholder "GST Number")))
        (with-html-div-col
          (:div :class "form-group" (:label :for "gstorgname" "Organization/Firm/Company Name")
                (:input :class "form-control" :type "text" :name "gstorgname" :value legal
                        :tabindex "10" :placeholder "Org/Firm/Company Name")))))))

(defun display-captcha-widget ()
  (cl-who:with-html-output-to-string (*standard-output* nil) 
    (with-html-div-row :style "display:block;"
      (with-html-div-col
	(:div :class "form-group"
	      (:div :class "g-recaptcha" :required T  :data-sitekey *HHUBRECAPTCHAV2KEY* ))))))

(defun display-terms-widget ()
  (cl-who:with-html-output-to-string (*standard-output* nil) 
    (with-html-div-row :style "display:block;"
      (with-html-div-col
	(:div :class "form-check"
	      (:input :type "checkbox" :name "tnccheck" :value  "tncagreed" :tabindex "11" :required T)
	      (:label :class= "form-check-label" :for "tnccheck" "&nbsp;&nbsp;Agree Terms and Conditions&nbsp;&nbsp;")
	      (:a  :href "/hhub/tnc" (:i :class "fa-solid fa-scale-balanced") "&nbsp;Terms"))))))

;;;;;;; Add order page for Standard customer ;;;;;;;;;;;;
;;;;;;; We are going to use INVERSION OF CONTROL and
;;;;;;; let the caller make the decision of deciding
;;;;;;; whether to call the STANDARD customer function
;;;;;;; or GUEST customer function. Also, we have more choices to make
;;;;;;; 1) Online payment page redirection for Standard Customer
;;;;;;; 2) Read only shopping cart for COD orders,
;;;;;;;  which could be for both Standard & Guest customers.

(defun standard-cust-information-page (customer)
  (let* ((cust-name (if customer (slot-value customer 'name)))
         (cust-phone (if customer (slot-value customer 'phone)))
	 (cust-email (if customer (slot-value customer 'email)))
	 (cust-address (if customer (slot-value customer 'address)))
	 (cust-zipcode (if customer (slot-value customer 'zipcode)))
	 (cust-state (if customer (slot-value customer 'state)))
	 (cust-city (if customer (slot-value customer 'city))))
    (cl-who:with-html-output-to-string (*standard-output* nil)
      (:form :class "form-collectshippingaddress"
             :role "form"
             :id "hhubordcustdetails"
             :method "POST"
             :action "hhubcustshippingmethodspage"
             :data-toggle "validator"
	     (with-html-div-row
               (with-html-div-col-6
                 (:a :role "button"
                     :class "btn btn-lg btn-secondary btn-block"
                     :href "dodcustshopcart" "Previous"))
               (with-html-div-col-6
                 (:input :type "submit"
                         :class "btn btn-lg btn-primary btn-block"
                         :value "Next")))
	     
	     (cl-who:str (display-orddatereqdate-text-widget))
	     (cl-who:str (display-saved-addresses-widget))
             (cl-who:str (display-phone-text-widget cust-phone 1))
             (cl-who:str (display-name&email-widget cust-name cust-email  2))
             (cl-who:str (display-shipping&billing-widget cust-address cust-zipcode cust-city cust-state))
             (cl-who:str (display-address-consent-widget))
             ;;(cl-who:str (display-captcha-widget))
             ;;(cl-who:str (display-terms-widget))
	     (with-html-div-row
	       (:hr))
             (with-html-div-row
               (with-html-div-col-6
                 (:a :role "button"
                     :class "btn btn-lg btn-secondary btn-block"
                     :href "dodcustshopcart" "Previous"))
               (with-html-div-col-6
                 (:input :type "submit"
                         :class "btn btn-lg btn-primary btn-block"
                         :value "Next")))))))



(defun dod-controller-cust-order-shipping-address-page ()
  (let ((cust-type (get-login-customer-type)))
	(with-cust-session-check
	  (with-standard-customer-page-v2  "Add Customer Order"
	    (with-customer-breadcrumb
	      (:li :class "breadcrumb-item" (:a :href "dodcustshopcart" "Cart")))
	    (cl-who:str (cust-information-page cust-type))))))

;;; This function has been separated from the controller function because it is independently testable.

(defun cust-information-page(cust-type)
  ;; We are using a hash table to store the function references to call them later.
  ;; This is a good practice to avoid IF condition.
  (let ((temp-ht (make-hash-table :test 'equal)))
    (setf (gethash "STANDARD"  temp-ht) (list (symbol-function 'standard-cust-information-page) (get-login-customer)))
    (setf (gethash "GUEST" temp-ht) (list (symbol-function 'standard-cust-information-page) (hunchentoot:session-value :temp-guest-customer)))
    (let* ((htentry (gethash cust-type temp-ht))
	   (funcname (nth 0 htentry))
	   (funcparams (nth 1 htentry)))
      (funcall funcname funcparams))))


(defun create-model-for-custaddordersubs ()
  (let ((product-id (hunchentoot:parameter "product-id"))
	(login-cust (hunchentoot:session-value :login-customer))
	(login-cust-comp (hunchentoot:session-value :login-customer-company))
	(prd-qty (parse-integer (hunchentoot:parameter "prdqty")))
	(subs-mon (hunchentoot:parameter "subs-mon"))
	(subs-tue (hunchentoot:parameter "subs-tue"))
	(subs-wed (hunchentoot:parameter "subs-wed"))
	(subs-thu (hunchentoot:parameter "subs-thu"))
	(subs-fri (hunchentoot:parameter "subs-fri"))
	(subs-sat (hunchentoot:parameter "subs-sat"))
	(subs-sun (hunchentoot:parameter "subs-sun"))
	(redirectlocation "/hhub/custsubscriptions"))
    (when (> prd-qty 0) 
	(create-opref login-cust  (select-product-by-id product-id login-cust-comp )  prd-qty  (list subs-mon subs-tue subs-wed subs-thu subs-fri subs-sat subs-sun)  login-cust-comp))
    ;;before returning the newly created subscription list, save it in customer session. 
    (setf (hunchentoot:session-value :login-cusopf-cache) (get-opreflist-for-customer login-cust))
    ;; we are returning nothing here.
    (function (lambda ()
      (values redirectlocation)))))

    
(defun create-widgets-for-custaddordersubs (modelfunc)
  (multiple-value-bind (redirectlocation) (funcall modelfunc)
    (let ((widget1 (function (lambda () redirectlocation))))
      (list widget1))))

      
(defun dod-controller-cust-add-orderpref-action ()
  (with-cust-session-check
    ;; create the model and return back the url to redirect to.
    (let ((uri (with-mvc-redirect-ui #'create-model-for-custaddordersubs #'create-widgets-for-custaddordersubs)))
     (format nil "~A" uri))))
    

  
;; This is products dropdown
(defun  products-dropdown (dropdown-name products)
  (cl-who:with-html-output (*standard-output* nil)
     (cl-who:htm (:select :class "form-control"  :name dropdown-name  
      (loop for prd in products
	 do (if (equal (slot-value prd 'subscribe-flag) "Y")  (cl-who:htm  (:option :value  (slot-value prd 'row-id) (cl-who:str (slot-value prd 'prd-name))))))))))

  
;; This is payment-mode dropdown
(defun  std-cust-payment-mode-dropdown (paymentmode)
  (cl-who:with-html-output (*standard-output* nil)
    (:select :class "form-control"  :name "payment-mode"
	     (if (equal paymentmode "PRE") 
		 (cl-who:htm (:option :value "PRE" (cl-who:str "Prepaid Wallet")))
		 (cl-who:htm (:option :value "COD" (cl-who:str "Cash On Delivery")))))))


;; This is payment-mode dropdown
(defun  guest-cust-payment-mode-dropdown (paymentmode)
  (cl-who:with-html-output (*standard-output* nil)
    (:select :class "form-control"  :name "payment-mode"
	     (if (equal paymentmode "OPY") 
		 (cl-who:htm (:option :value "OPY" (cl-who:str "Online Payment")))
		 (cl-who:htm (:option :value "COD" (cl-who:str "Cash On Delivery")))))))



;; This is customer/vendor  dropdown
(defun customer-vendor-dropdown ()
  (cl-who:with-html-output (*standard-output* nil)
     (cl-who:htm (:select :class "form-control" :id "reg-type"  :name "reg-type"
		   (:option    :value  "CUS" :selected "true"  (cl-who:str "Customer"))
		   (:option :value "VEN" (cl-who:str "Vendor"))))))



;; This is company/tenant name dropdown
(defun company-dropdown (name list)
  (cl-who:with-html-output (*standard-output* nil)
    (cl-who:htm (:select :class "form-control" :placeholder "Group/Apartment"  :name name 
	(loop for company in list 
	     do ( cl-who:htm (:option :value (slot-value company 'row-id) (cl-who:str (slot-value company 'name)))))))))

;;;; LOW WALLET BALANCE FOR SHOPCART ;;;;;
(defun create-model-for-lowwalletbalanceforshopcart ()
  (let* ((odts (hunchentoot:session-value :login-shopping-cart))
	 (vendor-list (get-shopcart-vendorlist odts))
	 (company (get-login-customer-company)) 
	 (wallets (mapcar (lambda (vendor) 
			    (get-cust-wallet-by-vendor  (get-login-customer) vendor company)) vendor-list))
	 (order-items-totals (mapcar (lambda (vendor)
				       (get-order-items-total-for-vendor vendor odts)) vendor-list)))
    (function (lambda ()
      (values wallets order-items-totals)))))

(defun create-widgets-for-lowwalletbalanceforshopcart (modelfunc)
  (multiple-value-bind (wallets order-items-totals) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil)
		       (with-html-div-row
			 (with-html-div-col
			   (:div :class "p-3 mb-2 bg-danger text-white" "Low Wallet Balance")))
		       (list-customer-low-wallet-balance   wallets order-items-totals)
		       (:a :class "btn btn-primary" :role "button" :href "dodcustshopcart" (:i :class "fa-solid fa-cart-shopping") "&nbsp;Modify Cart&nbsp;"))
		     (jscript-displayerror "Low Wallet Balance")))))
      (list widget1))))

(defun dod-controller-low-wallet-balance-for-shopcart ()
  (with-cust-session-check
    (with-mvc-ui-page "Low Wallet Balance" #'create-model-for-lowwalletbalanceforshopcart #'create-widgets-for-lowwalletbalanceforshopcart :role :customer)))
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;; LOW WALLET BALANCE FOR ORDER ITEMS ;;;;;;;;;;;;;;;;;;;;;;;;;
(defun create-model-for-lowwalletbalancefororderitems ()
  (let* ((item-id (hunchentoot:parameter "item-id"))
	 (prd-qty (parse-integer (hunchentoot:parameter "prd-qty")))
	 (odts  (list (get-order-item-by-id item-id)))
	 (vendor-list (get-shopcart-vendorlist odts))
	 (company (get-login-customer-company)) 
	 (wallets (mapcar (lambda (vendor) 
			    (get-cust-wallet-by-vendor  (get-login-customer) vendor company)) vendor-list))
	 (order-items-totals (mapcar (lambda (vendor)
				       (if prd-qty (setf (slot-value (first odts) 'prd-qty) prd-qty))
				       (get-order-items-total-for-vendor vendor odts)) vendor-list)))
    (function (lambda ()
      (values wallets order-items-totals)))))

(defun create-widgets-for-lowwalletbalancefororderitems (modelfunc)
  (multiple-value-bind (wallets order-items-totals) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil)
		       (:div :class "row"
                             (:div :class "col-sm-12 col-xs-12 col-md-12 col-lg-12"
				   (:h3 (:span :class "label label-danger" "Low Wallet Balance."))))
		       (list-customer-low-wallet-balance   wallets order-items-totals))))))
      (list widget1))))

(defun dod-controller-low-wallet-balance-for-orderitems ()
  (with-cust-session-check
    (with-mvc-ui-page "Low Wallet Balance" #'create-model-for-lowwalletbalancefororderitems #'create-widgets-for-lowwalletbalancefororderitems :role :customer)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun dod-controller-cust-login-as-guest ()
  (let ((tenant-id (hunchentoot:parameter "tenant-id")))
    (unless  ( or (null tenant-id) (zerop (length tenant-id)))
      (if (equal (dod-cust-login-as-guest :tenant-id tenant-id) NIL) (hunchentoot:redirect "/hhub/customer-login.html") (hunchentoot:redirect  "/hhub/dodcustindex")))))

(defun dod-controller-cust-login ()
    (let  ( (phone (hunchentoot:parameter "phone"))
	   (password (hunchentoot:parameter "password")))
      (unless (and  ( or (null phone) (zerop (length phone)))
		    (or (null password) (zerop (length password))))
	    (if (equal (dod-cust-login  :phone phone :password password) NIL) (hunchentoot:redirect "/hhub/customer-login.html") (hunchentoot:redirect  "/hhub/dodcustindex")))))

(defun dod-controller-cust-login-otpstep ()
  (let* ((phone  (hunchentoot:parameter "phone"))
	 (context (format nil "hhubcustloginwithotp?phone=~A" phone)))
    ;; Redirect to the OTP page 
    (generateotp&redirect "customer" "login" phone context)))

(defun dod-controller-cust-login-with-otp ()
  (let ((phone (hunchentoot:parameter "phone")))
    (unless (or (null phone) (zerop (length phone)))
      (if (null (dod-cust-login-with-otp  :phone phone))
	  ;; Customer not found — remove the session and redirect to login page
	  (progn
	    (when hunchentoot:*session*
	      (hunchentoot:remove-session hunchentoot:*session*))
	    (hunchentoot:redirect "/hhub/customer-login.html"))
	  ;;else
	  (hunchentoot:redirect  "/hhub/dodcustindex")))))

(defun dod-controller-cust-ordersuccess ()
  (with-cust-session-check 
    (let ((cust-type  (slot-value (get-login-customer) 'cust-type)))
      (with-standard-customer-page-v2
	 "Welcome to Nine Stores - Add Customer Order"
	(:div :class "row"
	      (:div :class "col-sm-12" 
		    (:h1 "Your order has been successfully placed")))
	(:div :class "row"
	      (:div :class "col-sm-4"
		    (:a :class "btn btn-primary" :role "button" :href "/hhub/dodcustindex" "Back To Shopping"  )))
	(:div :class "row"
	     (:div :class "col-sm-4" (:hr) ))
	(when (equal cust-type "STANDARD")
	  (cl-who:htm
	   (:div :class "row"
		 (:div :class "col-sm-6 col-xs-6 col-md-6 col-lg-6"
		       (:a :class "btn btn-primary" :role "button" :href (format nil "dodmyorders") " My Orders Page")))))))))
  
  
(defun send-order-email-guest-customer(order-id email temp-customer products shopcart shipping-cost paymentmode) 
  (let* ((shopcart-total (get-shop-cart-total shopcart))
	 (subject (format nil "Nine Stores order ~A" order-id))
	 (order-disp-str (create-order-email-content products shopcart temp-customer order-id shipping-cost shopcart-total paymentmode)))
    (send-message *NSTSENDORDEREMAILACTOR* (lambda () (values email subject order-disp-str)))))
 ;;(send-order-mail email subject order-disp-str)))
    
  

(defun send-order-sms-guest-customer (order-id phone)
  (declare (ignore order-id phone))
  :documentation "Send an SMS to Guest customer when order is placed.")
  

;;(send-sms-notification phone "HIGHUB" (format nil "[HIGHRISEHUB] Thank You for placing the order. Your order number is ~A and will be processed soon" order-id)))
;; we are not sending any SMS to standard customer as of now for placing an order. This also will be based on settings on the company. Will need to register a SMS template for this. 

(defun send-order-sms-standard-customer(order-id phone)
  (declare (ignore order-id phone))
  :documentation "Send an SMS to Guest customer when order is placed.")

;; (send-sms-notification phone "HIGHUB" (format nil "[HIGHRISEHUB] Thank You for placing the order. Your order number is ~A and will be processed soon" order-id)))
;; we are not sending any SMS to standard customer as of now for placing an order. This also will be based on settings on the company. Will need to register a SMS template for this. 

(defun send-order-email-standard-customer(order-id email products shopcart shipping-cost)
  (declare (ignore order-id email products shopcart shipping-cost))
  :Documentation "We are not sending any email to standard customer Today. We will check his settings and then decide whether to send email or not. Future")

(defun check-all-vendors-wallet-balance(vendor-list wallet-list shopcart)
  :documentation "At least one vendor wallet has low balance, then return nil. Pure function."
  (every #'(lambda (x) (if x T))
	 (mapcar (lambda (vendor wallet)
		   (let ((total (get-order-items-total-for-vendor vendor shopcart)))
		     ;;(logiamhere (format nil "Shopcart total is  ~A. Wallet balance is ~A" total (slot-value wallet 'balance)))
		     (check-wallet-balance total wallet))) vendor-list wallet-list)))

(defun ordertemplatefill (ordertemplate order orderitems orderitemshtmlfunc qrcodepath  currency vendor)
  (function (lambda ()
    (with-slots (name address gstnumber state) vendor
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Vendor Name%" ordertemplate (nst-slot-str vendor 'name)))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Authorised Signatory%" ordertemplate (nst-slot-str vendor 'name)))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Vendor Address%" ordertemplate (nst-slot-str vendor 'address)))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Vendor GST Number%" ordertemplate (nst-slot-str vendor 'gstnumber)))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Place of Supply%" ordertemplate (string-upcase (or (gethash state *NSTGSTSTATECODES-HT*) "")))))

    (with-slots (values  ord-date req-date shipped-date expected-delivery-date ordnum shipaddr shipzipcode shipcity shipstate billaddr billzipcode billcity billstate billsameasship storepickupenabled gstnumber gstorgname order-fulfilled order-amt shipping-cost total-discount total-tax payment-mode comments context-id  status is-converted-to-invoice is-cancelled cancel-reason order-type external-url order-source custname customer company) order
      ;;(setf ordertemplate (cl-ppcre:regex-replace-all "%Invoice Number%" ordertemplate ordnum))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Order Number%" ordertemplate ordnum))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Order Date%" ordertemplate (or (get-date-string ord-date) "")))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Date of Supply%" ordertemplate (or (get-date-string expected-delivery-date) "")))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%State Code%" ordertemplate (or shipstate "")))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Billed To%" ordertemplate (or custname "")))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Shipped To%" ordertemplate (or custname "")))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Billed to Address%" ordertemplate (or billaddr "")))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Shipped to Address%" ordertemplate (or shipaddr "")))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Billed to City%" ordertemplate (or billcity "")))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Shipped to City%" ordertemplate (or shipcity "")))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Billed to GSTIN%" ordertemplate ""))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Shipped to GSTIN%" ordertemplate ""))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Billed to State%" ordertemplate (or billstate "")))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Shipped to State%" ordertemplate (or shipstate "")))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%UPI_IMAGE_URL%" ordertemplate (or qrcodepath "")))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Shipping Charges%" ordertemplate (format nil "~A" shipping-cost)))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Total in Words%" ordertemplate (convert-number-to-words-INR order-amt)))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Add Total With GST%" ordertemplate (format nil "~A" (calculate-order-totalaftertax orderitems))))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Total Value before GST/TAX%" ordertemplate (format nil "~A" (calculate-order-totalbeforetax orderitems))))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Total After Tax & Shipping%" ordertemplate (format nil "~A ~A" (get-currency-html-symbol currency) order-amt)))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Total Tax Amount%" ordertemplate (format nil "~A" (calculate-order-totalgst order orderitems vendor))))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Add CGST%" ordertemplate (format nil "~A" (calculate-order-totalcgst orderitems))))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Add SGST%" ordertemplate (format nil "~A" (calculate-order-totalsgst orderitems))))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Add IGST%" ordertemplate (format nil "~A" (calculate-order-totaligst orderitems))))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Terms and Conditions%" ordertemplate "Terms and Conditions"))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Financial Year%" ordertemplate "NA"))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Company Name%" ordertemplate (nst-slot-str company 'name)))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Bank IFSC Code%" ordertemplate "NA"))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%Bank Account Number%" ordertemplate "NA"))
      (setf ordertemplate (cl-ppcre:regex-replace-all "%GST on Reverse Charge%" ordertemplate "0.00")))
    (setf ordertemplate (cl-ppcre:regex-replace-all "%Order Items Rows%" ordertemplate (funcall orderitemshtmlfunc)))
    ordertemplate)))




(defun ordertemplatefillitemrows (orderitems products)
  (function (lambda ()
    (cl-who:with-html-output-to-string (*standard-output* nil)
	(let ((incr (let ((count 0)) (lambda () (incf count)))))
	  (mapcar (lambda (item product) (cl-who:htm (:tr (:td (cl-who:str (funcall incr))) (display-order-item-row item product))))  orderitems products))))))

(defun display-order-item-row (orderitem product)
  "Generates a single item row using Bootstrap 5.3 grid divs."
  (cl-who:with-html-output (*standard-output* nil)
    (with-slots (prd-qty unit-price disc-rate taxablevalue sgst cgst igst sgstamt cgstamt igstamt totalitemval) orderitem
      (cl-who:htm
       (:div :class "row g-0"
         (:div :class "col-1 col-cell" )
         (:div :class "col-1 col-cell" (cl-who:str (slot-value product 'prd-name)))
         (:div :class "col-1 col-cell" (cl-who:str (slot-value product 'hsn-code)))
         (:div :class "col-1 col-cell" (cl-who:str (format nil "~A/~A" (slot-value product 'qty-per-unit) (slot-value product 'unit-of-measure))))
         (:div :class "col-1 col-cell" (cl-who:str prd-qty))
         (:div :class "col-1 col-cell" (cl-who:str unit-price))
         (:div :class "col-1 col-cell" (cl-who:str disc-rate))
         (:div :class "col-1 col-cell" (cl-who:str taxablevalue))
         (:div :class "col-1 col-cell" (cl-who:str cgstamt))
         (:div :class "col-1 col-cell" (cl-who:str sgstamt))
         (:div :class "col-1 col-cell" (cl-who:str igstamt))
         (:div :class "col-1 col-cell" (cl-who:str totalitemval)))))))


(defun create-model-for-custordercreate ()
  (let* ((params nil)
	 (orderparams-ht (get-cust-order-params))
	 (order-items (gethash "shoppingcart" orderparams-ht))
	 (shopcart-products (gethash "shopcartproducts" orderparams-ht))
	 (shipaddr (gethash "shipaddress" orderparams-ht))
	 (shipzipcode (gethash "shipzipcode" orderparams-ht))
	 (shipcity (gethash "shipcity" orderparams-ht))
	 (shipstate (gethash "shipstate" orderparams-ht))
	 (billaddr (gethash "billaddress" orderparams-ht))
	 (billzipcode (gethash "billzipcode" orderparams-ht))
	 (billcity (gethash "billcity" orderparams-ht))
	 (billstate (gethash "billstate" orderparams-ht))
	 (billsameasship (gethash "billsameasshipchecked" orderparams-ht))
	 (gstnumber (gethash "gstnumber" orderparams-ht))
	 (gstorgname (gethash "gstorgname" orderparams-ht))
	 (order-amt (gethash "shopcart-total" orderparams-ht))
	 (shipping-cost (gethash "shipping-cost" orderparams-ht))
	 (shipping-info (gethash "shipping-info" orderparams-ht))
	 (phone  (gethash "phone" orderparams-ht))
	 (email (gethash "email" orderparams-ht))
	 (order-date (gethash "orddate" orderparams-ht))
	 (request-date (gethash "reqdate" orderparams-ht))
	 (shipped-date (gethash "shipdate" orderparams-ht))
	 (expected-delivery-date (gethash "expected-delivery-date" orderparams-ht))
	 (order-type (gethash "order-type" orderparams-ht))
	 (utrnum (gethash "utrnum" orderparams-ht))
	 (payment-mode (gethash "paymentmode" orderparams-ht))
	 (comments (gethash "comments" orderparams-ht))
	 (orderpickupinstore (gethash "orderpickupinstore" orderparams-ht))
	 (customer (get-login-customer))
	 (company (get-login-customer-company))
	 (customer-name (slot-value customer 'name))
	 (lowwalletbalanceflag nil)
	 (redirectlocation "/hhub/dodcustordsuccess")
	 (order-source (gethash "order-source" orderparams-ht))
	 (total-discount (gethash "total-discount" orderparams-ht))
	 (total-tax (gethash "total-tax" orderparams-ht)))
    ;;(logiamhere (format nil "payment mode is ~A" payment-mode))
    (setf params (acons "uri" (hunchentoot:request-uri*)  params))
    (setf params (acons "company" company  params))
    (with-hhub-transaction "com-hhub-transaction-create-order" params
      (let* ((temp-ht (make-hash-table :test 'equal))
	     (vendor-list (get-shopcart-vendorlist order-items))
	     (wallet-list (mapcar (lambda (vendor) (get-cust-wallet-by-vendor customer vendor company)) vendor-list))
	     (cust-type (slot-value customer 'cust-type))
	     (temp-customer (hunchentoot:session-value :temp-guest-customer)))
	
	;; This function call is not pure. Try to make it pure. 
	;; (guest-email (hunchentoot:session-value :guest-email-address)))
	
	;; If the payment mode is PREPAID, then check whether we have enough balance first. If not, then redirect to the low wallet balance. 
	;; Redirecting to some other place is not a pure function behavior. Is there a better way to handle this? 
	;;(logiamhere (format nil "payment mode is ~A" payment-mode))
	(setf (gethash "PRE" temp-ht) (symbol-function 'check-all-vendors-wallet-balance))
	(let ((func (gethash payment-mode temp-ht)))
	  (when func (unless (funcall (gethash payment-mode temp-ht) vendor-list wallet-list order-items)
		       (setf redirectlocation "/hhub/dodcustlowbalanceshopcart")
		       (setf lowwalletbalanceflag T))))

	(logiamhere (format nil "i am here in order create"))
	;; If everything gets through, create order. 
	(unless lowwalletbalanceflag
	  ;; THE DELIVERY CHARGE BECOMES A TAXED LINE (order/dod-bl-odt.lisp): composite supply, taxed at the
	  ;; principal goods' rate (Section 8). B2B — the buyer gave a GSTIN — is EXCLUSIVE (the charge is
	  ;; pre-tax and the buyer claims the freight's ITC); B2C is INCLUSIVE (the customer pays the charge,
	  ;; tax inside it). The charge then leaves SHIPPING_COST at 0 so nothing counts it twice.
	  (multiple-value-bind (items products amt taxtotal chargeleft)
	      (nst-cart-with-delivery-line order-items shopcart-products order-amt total-tax shipping-cost
					   gstnumber company)
	    (setf order-items items shopcart-products products order-amt amt total-tax taxtotal shipping-cost chargeleft))
	  (let ((order-id (create-order-from-shopcart
			   (function (lambda ()
			     (values order-items shopcart-products shipping-info temp-customer utrnum order-date request-date shipped-date expected-delivery-date shipaddr shipzipcode shipcity shipstate billaddr billzipcode billcity billstate billsameasship orderpickupinstore gstnumber gstorgname order-amt shipping-cost total-discount total-tax payment-mode comments customer order-type  order-source customer-name company))))))
	    (setf (gethash "GUEST-EMAIL" temp-ht) (symbol-function 'send-order-email-guest-customer))
	    (setf (gethash "GUEST-SMS" temp-ht) (symbol-function 'send-order-sms-guest-customer))
	    (setf (gethash "STANDARD-EMAIL" temp-ht) (symbol-function 'send-order-email-standard-customer))
	    (setf (gethash "STANDARD-SMS" temp-ht) (symbol-function 'send-order-sms-standard-customer))
	    ;;(logiamhere (format nil "order id is ~d" order-id))
	    ;; Send order SMS to guest customer if phone is provided. (Phone is required field for Guest customer, hence SMS will always be sent)
	    (when (and (equal cust-type "GUEST") phone) (funcall (gethash (format nil "~A-SMS" cust-type) temp-ht) order-id  phone))
	    ;; Send order email to guest customer if email is provided. 
	    (when (and (equal cust-type "GUEST") (> (length email) 0))  (funcall (gethash (format nil "~A-EMAIL" cust-type) temp-ht) order-id email temp-customer  shopcart-products order-items shipping-cost payment-mode))
	    ;; If STANDARD customer has email, then send order email 
	    (when (and (equal cust-type "STANDARD") (> (length email) 0)) (funcall (gethash (format nil "~A-EMAIL" cust-type) temp-ht) order-id email shopcart-products order-items shipping-cost))
	    ;; If standard customer has phone, then send SMS 
	    (when (and (equal cust-type "STANDARD") phone) (funcall (gethash (format nil "~A-SMS" cust-type) temp-ht) order-id phone))
	    (reset-cust-order-params)
	    (setf (hunchentoot:session-value :login-cusord-cache) (get-orders-for-customer customer))
	    (setf (hunchentoot:session-value :login-shopping-cart ) nil)))
	 (lambda ()
	  (values redirectlocation))))))
	
(defun com-hhub-transaction-create-order ()
  (with-cust-session-check
    (with-mvc-redirect-ui #'create-model-for-custordercreate #'create-widgets-for-genericredirect)))
    

(defun save-cust-order-params (list) 
  (setf (hunchentoot:session-value :customer-clipboard) list))
(defun get-cust-order-params()
  (hunchentoot:session-value :customer-clipboard))
(defun reset-cust-order-params()
  (setf (hunchentoot:session-value :customer-clipboard) nil))

(defun create-model-for-custaddorderotpstep ()
  (let* ((orderparams-ht (get-cust-order-params))
	 (phone  (hunchentoot:parameter "phone"))
	 (context "dodcustshopcartro")
	 (paymentmode (hunchentoot:parameter "paymentmode"))
	 (cust-type (get-login-customer-type))
	 (redirectlocation (format nil "/hhub/~A" context)))

    ;; if payment is made using UPI, then add the utrnum to the order parameters
    (when paymentmode
      (setf (gethash "paymentmode" orderparams-ht) paymentmode))
    (unless paymentmode
      (setf (gethash "paymentmode" orderparams-ht) "COD"))
    ;; Save the order params for further use. 
    (save-cust-order-params orderparams-ht)
    ;; Redirect to the OTP page only for Guest customer. 
    (if (equal cust-type "GUEST")
	(setf redirectlocation (generateotp&redirect "customer" "order" phone context)))
	;;else for standard customer, redirect to final checkout page. 
	(function (lambda ()
	  (values redirectlocation)))))

  
(defun dod-controller-cust-add-order-otpstep ()
  ;; no need to check for customer session as this might be a guest login. 
  (with-cust-session-check
    (with-mvc-redirect-ui #'create-model-for-custaddorderotpstep #'create-widgets-for-genericredirect)))
    
(defun maybe-save-guest-customer (save-address? phone name email fulladdress company)
  "Create a new STANDARD customer only if:
   - Checkbox Save Address? is checked
   - Customer does not already exist
   - Customer not already saved during this checkout session."
  ;; If user did NOT check the checkbox, do nothing.
  (if (not save-address?)
      nil
      ;; ELSE: user wants to save
      (let* ((tenant-id (slot-value company 'row-id))
	     (already-saved (hunchentoot:session-value :customer-saved))
             (saved-instance (hunchentoot:session-value :saved-customer-instance))
             (existing (select-customer-by-phone phone company)))
        (cond
          ;; --- Case 1: Already saved this session ---
          (already-saved
           saved-instance)
          ;; --- Case 2: Customer already exists ---
          (existing
           existing)

          ;; --- Case 3: Create a new customer record ---
          (t
           (let ((customer
                   (make-instance 'dod-cust-profile
                     :name name
                     :address fulladdress
                     :email email
                     :birthdate nil
                     :phone phone
                     :city nil
                     :state nil
                     :zipcode nil
                     :approved-flag "N"
                     :active-flag "Y"
                     :approval-status "PENDING"
                     :tenant-id tenant-id
                     :cust-type "STANDARD"
                     :deleted-state "N")))

             ;; Store into DB
             (clsql:update-records-from-instance customer)
	     ;; Send OTP email or welcome email
             (send-registration-email name email)
             ;; Save in session so we don’t create again in this checkout
             (setf (hunchentoot:session-value :customer-saved) t)
             (setf (hunchentoot:session-value :saved-customer-instance) customer)
             ;; return the instance
             customer))))))


(defun nst-order-gstin-param ()
  "The GSTIN for this order: what the buyer TYPED on the address page, else the one their own record
   holds. ⚠ PREFILLING ALONE IS NOT ENOUGH — a registered buyer who submits the form without retyping
   must still be treated as B2B, and this is the ONE reading of that value the cart uses."
  (let ((typed (hunchentoot:parameter "gstnumber")))
    (if (and typed (plusp (length (string-trim " " typed))))
        (string-trim " " typed)
        (or (ignore-errors (slot-value (get-login-customer) 'gstin))
            (ignore-errors (slot-value (hunchentoot:session-value :temp-guest-customer) 'gstin))))))

(defun create-model-for-custshipmethodspage ()
  (let* ((lstshopcart (hunchentoot:session-value :login-shopping-cart))
	 (cust-type (get-login-customer-type))
	 (vendor-list (get-shopcart-vendorlist lstshopcart))
	 (singlevendor (first vendor-list))
	 (products (hunchentoot:session-value :login-prd-cache))
	 (custname (hunchentoot:parameter "custname"))
	 (shipaddress (hunchentoot:parameter "shipaddress"))
	 (shipzipcode (hunchentoot:parameter "shipzipcode"))
	 (shipcity (hunchentoot:parameter "shipcity"))
	 (shipstate (hunchentoot:parameter "shipstate"))
	 (billaddress (hunchentoot:parameter "billaddress"))
	 (billzipcode (hunchentoot:parameter "billzipcode"))
	 (billcity (hunchentoot:parameter "billcity"))
	 (billstate (hunchentoot:parameter "billstate"))
	 (billsameasshipchecked (hunchentoot:parameter "billsameasshipchecked"))
	 (claimitcchecked (hunchentoot:parameter "claimitcchecked"))
	 (saveaddressconsent (hunchentoot:parameter "saveaddressconsent"))
	 (save-address? (if (equal saveaddressconsent "Y") T NIL))
	 (gstnumber (nst-order-gstin-param))
	 (gstorgname (hunchentoot:parameter "gstorgname"))
	 (phone  (hunchentoot:parameter "phone"))
	 (email (hunchentoot:parameter "email"))
	 (odate  (get-date-from-string (hunchentoot:parameter "orddate")))
	 (reqdate (get-date-from-string (hunchentoot:parameter "reqdate")))
	 (expected-delivery-date (clsql::date+ (clsql::get-date) (clsql::make-duration :day 2)))
	 (comments (if phone (format nil "~A, ~A, ~A, ~A, ~A, ~A" phone email shipaddress shipcity shipstate shipzipcode)))
	 (vstate (slot-value singlevendor 'state))
	 (custcomp (get-login-customer-company))
	 (order-type "SALE")
	 (order-source "ONLINE")
	 (order-cxt (format nil "hhubcustopy~A" (get-universal-time)))
	 (orderparams-ht (make-hash-table :test 'equal))
	 (shopcart-products (mapcar (lambda (odt)
				      (let ((prd-id (slot-value odt 'prd-id)))
					(search-item-in-list 'row-id prd-id products ))) lstshopcart))
	 (gstupdatedshopcart (mapcar (lambda (lineitem itemproduct)
				(update-gst-for-order-lineitem lineitem itemproduct (string-upcase shipstate) (string-upcase vstate))) lstshopcart shopcart-products))
	 (totalbeforetax (calculate-invoice-totalbeforetax lstshopcart))
	 (shopcart-total (calculate-invoice-totalaftertax lstshopcart)) 
	 (vshipping-method (get-shipping-method-for-vendor singlevendor custcomp))
	 (freeshipenabled (slot-value vshipping-method 'freeshipenabled))
	 (storepickupenabled (slot-value vshipping-method 'storepickupenabled))
	 (shiplst (calculate-shipping-cost-for-order vshipping-method shipzipcode shopcart-total lstshopcart shopcart-products singlevendor custcomp))
	 (shipping-cost (nth 0 shiplst))
	 (shipping-options (nth 1 shiplst))
	 ;; the cart's own tax total, from the LINES — the "total-tax" hash key was never filled, so every
	 ;; cart order carried TOTAL_TAX NULL while its lines carried their tax
	 (cart-tax-total (round-to-2-decimal
			  (reduce #'+ lstshopcart :initial-value 0.0
				  :key (lambda (i) (+ (or (slot-value i 'cgstamt) 0)
						      (or (slot-value i 'sgstamt) 0)
						      (or (slot-value i 'igstamt) 0))))))
	 ;; ⚠ BOUND HERE, not left to the SETF below: unbound, SBCL makes TOTAL-TAX a process-global, so two
	 ;; concurrent checkouts would share one customer's tax total and a stale one would outlive the request
	 ;; (the order-create page reads it back out of order params). The delivery-line step re-setf's it.
	 (total-tax cart-tax-total)
	 ;; 🚨 THE GOODS SUBTOTAL, KEPT BEFORE THE DELIVERY LINE IS ADDED TO THE TOTAL. Below, SHOPCART-TOTAL is
	 ;; re-setf'd to AMT — the total WITH the delivery line — and the page then showed that inflated figure as
	 ;; "Cost of Items" *beside* a "Shipping Charges" line for the same money, and tested the free-shipping
	 ;; threshold against it, so a B2B order under the minimum congratulated itself: MEASURED, 2 × product 75
	 ;; = ₹1496.24 of goods, delivery ₹120 → "Cost of Items ₹1616.24 / Shipping ₹120.00 / Total ₹1616.24"
	 ;; with "Congratulations! You qualify for FREE shipping!". The subtotal is what those two jobs need.
	 (goods-subtotal shopcart-total))
    
    ;; if billsameasshipchecked then copy the shipping address into billing address fields
    (multiple-value-bind (billaddress billcity billstate billzipcode)
	(normalize-billing-address (list shipaddress shipcity shipstate shipzipcode billaddress billcity billstate billzipcode billsameasshipchecked))
      (setf (gethash "billaddress" orderparams-ht) billaddress)
      (setf (gethash "billzipcode" orderparams-ht) billzipcode)
      (setf (gethash "billcity" orderparams-ht) billcity)
      (setf (gethash "billstate" orderparams-ht) billstate))
    
    (when (equal cust-type "GUEST") (setf (hunchentoot:session-value :guest-email-address) email))
    ;; 🚨 THE DELIVERY CHARGE IS TAXED HERE — where the money is assembled and the customer is about to see
    ;; it: part of the taxable value (Section 15(2)(c)) and a COMPOSITE SUPPLY at the principal goods' rate
    ;; (Section 8). B2B (the buyer gave a GSTIN) is EXCLUSIVE — the charge is pre-tax and the tax is added;
    ;; B2C is INCLUSIVE — the customer pays the charge, tax inside it. It becomes a LINE (order/dod-bl-odt),
    ;; and SHIPPING_COST drops to 0 so no page and no invoice counts it twice.
    (multiple-value-bind (items products amt taxtotal chargeleft deliverygross)
	(nst-cart-with-delivery-line lstshopcart shopcart-products shopcart-total cart-tax-total
				     shipping-cost gstnumber custcomp)
      (setf lstshopcart items shopcart-products products shipping-cost chargeleft
	    total-tax taxtotal shopcart-total amt
	    totalbeforetax (round-to-2-decimal (- amt taxtotal)))
      ;; the CHARGE is now one of the lines, so SHIPPING_COST is 0 for the arithmetic — but the customer
      ;; must still SEE what delivery costs, and for B2B that is the gross (the charge plus its tax).
      (setf (gethash "delivery-gross" orderparams-ht) deliverygross))
    (setf (gethash "total-tax" orderparams-ht) total-tax)
    (setf (gethash "shoppingcart" orderparams-ht) lstshopcart)
    (setf (gethash "shopcartproducts" orderparams-ht) shopcart-products)
    (setf (gethash "shipaddress" orderparams-ht) shipaddress)
    (setf (gethash "shipzipcode" orderparams-ht) shipzipcode)
    (setf (gethash "shipcity" orderparams-ht) shipcity)
    (setf (gethash "shipstate" orderparams-ht) shipstate)
    (setf (gethash "billsameasshipchecked" orderparams-ht) billsameasshipchecked)
    (setf (gethash "gstnumber" orderparams-ht) gstnumber)
    (setf (gethash "gstorgname" orderparams-ht) gstorgname)
    (setf (gethash "totalbeforetax" orderparams-ht) totalbeforetax)
    (setf (gethash "shopcart-total" orderparams-ht) shopcart-total)
    (setf (gethash "shipping-cost" orderparams-ht) shipping-cost)
    (setf (gethash "shipping-info" orderparams-ht) shipping-options)
    (setf (gethash "phone" orderparams-ht) phone)
    (setf (gethash "email" orderparams-ht) email)
    (setf (gethash "orddate" orderparams-ht) odate)
    (setf (gethash "reqdate" orderparams-ht) reqdate)
    (setf (gethash "expected-delivery-date" orderparams-ht) expected-delivery-date)
    (setf (gethash "order-type" orderparams-ht) order-type)
    (setf (gethash "comments" orderparams-ht) comments)
    (setf (gethash "storepickupenabled" orderparams-ht) storepickupenabled)
    (setf (gethash "shopcartproducts" orderparams-ht) shopcart-products)
    (setf (gethash "order-source" orderparams-ht) order-source)
    (setf (gethash "order-cxt" orderparams-ht) order-cxt)
    (setf (gethash "claimitcchecked" orderparams-ht) claimitcchecked)
    ;; Save the customer order parameters in a hashtable. 
    (save-cust-order-params orderparams-ht)
    ;; update the shopping cart after the GST numbers are updated
    (setf (hunchentoot:session-value :login-shopping-cart) gstupdatedshopcart)
    ;; Save the Guest customer details so that we can use them within the session if required. 
    (when (equal cust-type "GUEST")
      (save-temp-guest-customer custname shipaddress shipcity shipstate shipzipcode phone email custcomp)
      (maybe-save-guest-customer save-address? phone custname email shipaddress custcomp))
    (function (lambda ()
      ;; ⚠ THE FIRST VALUE IS THE GOODS SUBTOTAL, NOT SHOPCART-TOTAL: the page puts it beside a separate
      ;; "Shipping Charges" line, so handing it the post-delivery-line total counted the delivery twice and
      ;; tested the free-shipping threshold against it. The order PARAMS still carry the full total.
      (values goods-subtotal shiplst storepickupenabled singlevendor freeshipenabled custcomp)))))

(defun create-widgets-for-custshipmethodspage (modelfunc)
  ;; ⚠ THE MODEL RETURNS `custcomp`, NOT `company` (its own (values ... custcomp)): binding a different
  ;; name here left it NIL, and display-cust-shipping-costs-widget computes the CURRENCY SYMBOL from it —
  ;; so this page has been rendering its amounts without one. Measured by nst-model-widget-check.lisp.
  (multiple-value-bind (shopcart-total shiplst storepickupenabled singlevendor freeshipenabled custcomp)
      (funcall modelfunc)
    (let* ((widget1 (function (lambda ()
		     (with-customer-breadcrumb
		       (:li :class "breadcrumb-item" (:a :href "dodcustshopcart" "Cart"))
		       (:li :class "breadcrumb-item" (:a :href "dodcustordershipaddrpage" "Address"))))))
	   (previousnextwidget (function (lambda ()
		      (cl-who:with-html-output (*standard-output* nil)
			(with-html-div-row
			  (with-html-div-col-6
			    (:a :role "button" :class "btn btn-lg btn-primary btn-block" :href "dodcustordershipaddrpage" "Previous"))
			  (with-html-div-col-6
			    (:input :type "submit" :class "btn btn-lg btn-primary btn-block checkout-button" :tabindex "13" :value "Next")))))))
	   (widget2 (function (lambda ()
		      (cl-who:with-html-output (*standard-output* nil)
			(with-html-form "form-custshippingmethod" "hhubcustpaymentmethodspage"
			  (funcall previousnextwidget)    
			  (display-cust-shipping-costs-widget shopcart-total shiplst storepickupenabled singlevendor freeshipenabled custcomp)
			  (funcall previousnextwidget)))))))
	  (list widget1 widget2 ))))


(defun dod-controller-cust-shipping-methods-page ()
  (with-cust-session-check
    (with-mvc-ui-page "Customer Shipping Methods" #'create-model-for-custshipmethodspage #'create-widgets-for-custshipmethodspage :role :customer)))


(defun normalize-billing-address (formdata)
  (destructuring-bind (shipaddr shipcity shipstate shipzip billaddr billcity billstate billzip samep)
      formdata
    ;; If same-as-ship checkbox true OR billing missing, override
    (when (or (string= samep "Y")
              (or (null billaddr) (string= billaddr "")
                  (null billcity) (string= billcity "")
                  (null billstate) (string= billstate "")
                  (null billzip) (string= billzip "")))
      (setf billaddr shipaddr
            billcity shipcity
            billstate shipstate
            billzip shipzip))
    ;; Return normalized values
    (values billaddr billcity billstate billzip)))


;; This is a pure function. 
(defun calculate-shipping-cost-for-order (vshipping-method shipzipcode shopcart-total shopping-cart products vendor company)
  (let* ((vshipping-enabled (slot-value vendor 'shipping-enabled))
	 (storepickupenabled (slot-value vshipping-method 'storepickupenabled))
	 (freeshippingenabled (slot-value vshipping-method 'freeshipenabled))
	 (flatrateshipenabled (slot-value vshipping-method 'flatrateshipenabled))
	 (calculated-free-shipping-applies nil)
	 (tablerateshipenabled (slot-value vshipping-method 'tablerateshipenabled))
	 (extshipenabled (slot-value vshipping-method 'extshipenabled))
	 (defaultshipmethod (getdefaultshippingmethod vshipping-method))
	 (freeshipminorderamt (getminorderamt vshipping-method))
	 (vendor-zipcode (slot-value vendor 'zipcode))
	 (total-items (reduce #'+ (mapcar (lambda (item) (slot-value item 'prd-qty)) shopping-cart)))
	 (shipping-options nil)
	 (shipping-cost 0.0)
         (has-pickup-option nil)
         (html-page-to-display nil)
	 (saleproducts-p  (every #'(lambda (x) (if x T))
				 (mapcar (lambda (product)
					   (let ((prd-type (slot-value product 'prd-type)))
					     (equal prd-type "SALE"))) products))))
    ;; 1. Add "Pickup from Store" (if enabled)
    (when (equal storepickupenabled "Y")
      (push (list :method-name "Pickup-from-Store" :cost 0.0 :is-default nil) shipping-options)
      (setf has-pickup-option t)
      (setf shipping-cost 0.0))
     ;; 2. Evaluate "Free Shipping"
    (when (and
	   (equal vshipping-enabled "Y")  
	   (equal freeshippingenabled "Y") 
	   (>= shopcart-total freeshipminorderamt))
      (setf calculated-free-shipping-applies t)
      (push (list :method-name "Free-Shipping" :cost 0.0 :is-default nil) shipping-options)
      (setf shipping-cost 0.0))
    ;; If we have a single service product or number of service products are more than 1 then do not calculate
    ;; shipping cost. Or calculate shipping cost only for SALES products. 
  (logiamhere (format nil "Value of saleproducts-p is ~A. Value of vendor shipping enabled is ~A. Defaultshipmethod is ~A, flatrateshipenabled is ~A" saleproducts-p vshipping-enabled defaultshipmethod flatrateshipenabled))
   ;; --- Step 3: Evaluate Paid Shipping (ONLY if Free Shipping is NOT applicable) ---
  (unless calculated-free-shipping-applies
    ;; Paid shipping is only considered if the vendor enables overall shipping
    ;; and all products are 'SALE' type 
    (when (and (equal vshipping-enabled "Y")
	       saleproducts-p)
      (cond
	;; Flat Rate Shipping (Order/Item Based)
	((and (equal flatrateshipenabled "Y") (equal defaultshipmethod "FRS"))
	 (logiamhere (format nil "I in FRS shipping method determination"))
	 (let ((flatratetype (getflatratetype vshipping-method))
	      (flatrateprice (getflatrateprice vshipping-method)))
	  (cond
	    ((equal flatratetype "ORD") (setf shipping-cost flatrateprice))
	    ((equal flatratetype "ITM") (setf shipping-cost (* flatrateprice total-items)))
	    (t 0.0))
	   (when (> shipping-cost 0.0)
               (push (list :method-name "Standard-Shipping-(Flat-Rate)" :cost shipping-cost :is-default nil) shipping-options))))
	;; Table Rate Shipping (Zone Wise)
	((and (equal tablerateshipenabled "Y") (equal defaultshipmethod "TRS"))
	 (let ((total-weight (calculate-cartitems-weight-kgs shopping-cart products)))
	   (setf shipping-cost (get-shipping-rate-from-table shipzipcode total-weight vendor company))
	   (when (> shipping-cost 0.0)
             (push (list :method-name "Standard-Shipping-(Table-Rate)" :cost shipping-cost :is-default nil) shipping-options))))
	;; External (Third-Party) Shipping
	((and (equal extshipenabled "Y") (equal defaultshipmethod "EXS"))
	 (handler-case 
	     (setf shipping-options (order-shipping-rate-check shopping-cart products shipzipcode vendor-zipcode))
	   (error (condition)
	     (let ((exceptionstr (format nil  "External Shipping Rate Check Error :~A: ~a~%" (mysql-now) condition)))
	       (with-open-file (stream *HHUBBUSINESSFUNCTIONSLOGFILE*
				       :direction :output
				       :if-exists :append
				       :if-does-not-exist :create)
		 (format stream "~A~A" exceptionstr (sb-debug:list-backtrace)))
               ;; return the exception.
               (error 'nst-shipping-error :errstring exceptionstr))))    
	 (setf shipping-cost (if shipping-options (min-item (mapcar (lambda (elem)
								     (nth 9 elem)) shipping-options))
				;; else
				 0.00))
	 (push (list :method-name "Standard-Shipping-(External-Shipping-Partner)" :cost shipping-cost :is-default nil) shipping-options)))))
	 
      
     ;; 4. Handle No Options Available
    (when (null shipping-options)
      (return-from calculate-shipping-cost-for-order
        (list 0.0 nil freeshipminorderamt "+page-no-options-available+")))


  ;; --- Step 5: Determine Default Shipping Option ---
  ;; The rule implies Free Shipping is always the preferred default if applicable.
  ;; Otherwise, the cheapest non-free option.
  (setf shipping-options (determine-default-shipping-option shipping-options calculated-free-shipping-applies))
  ;; 6. Determine html-page-to-display
  (setf html-page-to-display (determine-shipping-html-page shipping-options calculated-free-shipping-applies has-pickup-option))
  ;; return the list of shipping options, cost, and the page to display
  (list shipping-cost shipping-options freeshipminorderamt html-page-to-display)))


(defun determine-default-shipping-option (shipping-options calculated-free-shipping-applies)
  (setf shipping-options (sort shipping-options #'< :key #'(lambda (opt) (getf opt :cost))))
  (let ((default-option nil))
    (cond
      (calculated-free-shipping-applies
       (setf default-option (find-if #'(lambda (opt) (equal (getf opt :method-name) "Free-Shipping")) shipping-options))
         (when default-option
           (setf (getf default-option :is-default) t)))
      (t
       ;; If no free shipping, sort by cost and pick the cheapest (could be pickup or paid)
         (setf shipping-options (sort shipping-options #'< :key #'(lambda (opt) (getf opt :cost))))
         (setf default-option (first shipping-options))
         (when default-option
           (setf (getf default-option :is-default) t))))
    shipping-options))
       

(defun determine-shipping-html-page (shipping-options calculated-free-shipping-applies  has-pickup-option)
  (let ((html-page-to-display nil))
    (cond
      ;; If free shipping applied for the order, show the dedicated free shipping page.
      ;; This takes precedence over all other page determinations.
      (calculated-free-shipping-applies
       (setf html-page-to-display #'render-free-shipping-page))
      ;; Case: Only Pickup is available
      ;; If only Pickup is available (and free shipping didn't apply)
      ((and has-pickup-option
            (null (remove-if-not #'(lambda (opt) (> (getf opt :cost) 0.0)) shipping-options))) ; No paid options
       (setf html-page-to-display  #'render-pickup-only-page))
      ;; All other combinations lead to the standard shipping page
      (t
       (setf html-page-to-display #'render-free-shipping-page)))
    ;; return the html page to display
    html-page-to-display))
    

(defun create-model-for-custshowshopcartreadonly ()
  (let* ((orderparams-ht (get-cust-order-params)) 
	 (customer (get-login-customer))
	 (company (get-login-customer-company))
	 (context-id "")
	 (odts (gethash "shoppingcart" orderparams-ht))
	 (odate (gethash "orddate" orderparams-ht))
	 (reqdate (gethash "reqdate" orderparams-ht))
	 (shipped-date (gethash "shipdate" orderparams-ht))
	 (expected-delivery-date (gethash "expected-delivery-date" orderparams-ht))
	 (shopcart-products (gethash "shopcartproducts" orderparams-ht))
	 (shipaddress (gethash "shipaddress" orderparams-ht))
	 (shipcity (gethash "shipcity" orderparams-ht))
	 (shipstate (gethash "shipstate" orderparams-ht))
	 (shipzipcode (gethash "shipzipcode" orderparams-ht))
	 (billaddress (gethash "billaddress" orderparams-ht))
	 (billzipcode (gethash "billzipcode" orderparams-ht))
	 (billcity (gethash "billcity" orderparams-ht))
	 (billstate (gethash "billstate" orderparams-ht))
	 (billsameasshipchecked (gethash "billsameasshipchecked" orderparams-ht))
	 (claimitcchecked (gethash "claimitcchecked" orderparams-ht))
	 (gstnumber (gethash "gstnumber" orderparams-ht))
	 (gstorgname (gethash "gstorgname" orderparams-ht))
	 (shopcart-total (gethash "shopcart-total" orderparams-ht))
	 ;; ⚠ TWO VALUES, TWO JOBS: SHIPPING-COST is what the TOTAL may add (0 when the delivery is one of the
	 ;; LINES — B2B — and the charge when it is not, B2C); DELIVERY-DISPLAY is what the page and the
	 ;; render-only header object SHOW. One value for both jobs added the delivery twice beside Place Order.
	 (shipping-cost (gethash "shipping-cost" orderparams-ht))
	 (delivery-display (or (gethash "delivery-gross" orderparams-ht) shipping-cost))
	 (orderpickupinstore (gethash "orderpickupinstore" orderparams-ht))
	 (vendoraddress (gethash "vendoraddress" orderparams-ht))
	 (payment-mode (hunchentoot:parameter "paymentmode"))
	 (comments (gethash "comments" orderparams-ht))
	 (utrnum (hunchentoot:parameter "utrnum"))
	 (phone  (gethash "phone" orderparams-ht))
	 (email (gethash "email" orderparams-ht))
	 (custname (slot-value customer 'name))
	 (is-cancelled nil)
	 (cancel-reason nil)
	 (external-url "NIL")
	 (is-converted-to-invoice "NO")
	 ;; S8b AC (d): THIS "000" IS A PRE-CREATION PLACEHOLDER, AND IT IS INERT — the screen is the
	 ;; read-only CART (create-model-for-custshowshopcartreadonly), shown BEFORE any order row
	 ;; exists, so there is no minted number to display yet; the plist feeds createorderobject for
	 ;; RENDERING only and nothing here is ever written to a column. It is deliberately NOT
	 ;; deleted: after S8b every order the funnels create carries a real ORDNUM, and a blank cell
	 ;; on a preview page is worse than an obvious placeholder. Contrast the old failure mode the
	 ;; AC warns about — a placeholder shown NEXT TO a stored number — which cannot happen here
	 ;; because this page has no stored row.
	 (ordnum "000")
	 (order-type (gethash "order-type" orderparams-ht))
	 (order-fulfilled " ")
	 (status "DRAFT")
	 (order-source (gethash "order-source" orderparams-ht))
	 ;; ⚠ WHAT THE CUSTOMER PAYS = the taxed lines + anything still carried as a CHARGE. SHIPPING_COST is
	 ;; 0 when the delivery is one of the lines (the B2B case — it is already in shopcart-total) and the
	 ;; charge when it is not (B2C). Adding the DISPLAY value instead counted the delivery twice, measured.
	 (order-amt (round-to-2-decimal (+ (or (gethash "shipping-cost" orderparams-ht) 0)
					   (or (gethash "shopcart-total" orderparams-ht) 0))))
	 (total-discount (gethash "total-discount" orderparams-ht))
	 (total-tax (gethash "total-tax" orderparams-ht))
	 (order-cxt (format nil "hhubcustopy~A" (get-universal-time)))
	 (company-type (slot-value company 'cmp-type))
	 (vendor-list (get-shopcart-vendorlist odts))
	 (singlevendor (first vendor-list))
	 (vshipping-enabled (slot-value singlevendor 'shipping-enabled))
	 (currency (get-account-currency company))
	 (currsymbol (get-currency-html-symbol (get-account-currency company)))
	 (wallet-id (slot-value (get-cust-wallet-by-vendor customer (first vendor-list) company) 'row-id))
	 (orderheader (createorderobject (function (lambda () (values odate reqdate shipped-date expected-delivery-date ordnum shipaddress shipzipcode shipcity shipstate billaddress billzipcode billcity billstate billsameasshipchecked orderpickupinstore gstnumber gstorgname order-fulfilled order-amt delivery-display total-discount total-tax payment-mode comments context-id  status is-converted-to-invoice is-cancelled cancel-reason order-type external-url order-source custname customer company)))))
	 (ordertemplate (funcall (nst-get-cached-order-template-func :templatenum 2)))  
	 (orderitemshtmlfunc (ordertemplatefillitemrows odts shopcart-products)))

    ;; Order template for the Shopcart Readonly page. 
    (setf ordertemplate (funcall (ordertemplatefill ordertemplate orderheader odts orderitemshtmlfunc NIL currency singlevendor)))

    ;; calculate shopcart total + GST
    (setf shopcart-total (calculate-invoice-totalaftertax odts))
    ;;(logiamhere (format nil "Payment mode is ~A" payment-mode))

    ;; if payment is made using UPI, then add the utrnum to the order parameters
    (when (and (equal payment-mode "UPI") utrnum)
      (setf (gethash "utrnum" orderparams-ht) utrnum)
      (setf (gethash "paymentmode" orderparams-ht) "UPI"))
    
    (when payment-mode
      (setf (gethash "paymentmode" orderparams-ht) payment-mode))
    
    (unless payment-mode
      (setf payment-mode "COD")
      (setf (gethash "paymentmode" orderparams-ht) "COD"))
    
    ;; Save the order params for further use. 
    (save-cust-order-params orderparams-ht)
    ;; return the variables in a function. 
    (function (lambda ()
      (values odate reqdate payment-mode utrnum phone email shipaddress shipcity shipstate shipzipcode billaddress billcity billstate billzipcode billsameasshipchecked claimitcchecked gstnumber gstorgname shopcart-total shipping-cost delivery-display company-type order-cxt wallet-id  orderpickupinstore vendoraddress vshipping-enabled currsymbol ordertemplate )))))

(defun create-widgets-for-custshowshopcartreadonly (modelfunc)
  (multiple-value-bind
   (odate reqdate payment-mode utrnum phone email shipaddress shipcity shipstate shipzipcode billaddress billcity billstate billzipcode billsameasshipchecked claimitcchecked gstnumber gstorgname shopcart-total shipping-cost delivery-display company-type order-cxt wallet-id  orderpickupinstore vendoraddress vshipping-enabled currsymbol ordertemplate )
         (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (with-customer-breadcrumb
		       (:li :class "breadcrumb-item" (:a :href "dodcustshopcart" "Cart"))
		       (:li :class "breadcrumb-item" (:a :href "dodcustordershipaddrpage" "Address"))))))
	 (widget2 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil)
		       (with-html-div-row
			 (with-html-div-col-6
			   (:div :class "place-order-header"
				 (:p (cl-who:str (format nil "Order Date: ~A" (get-date-string odate))))
				 (:p (cl-who:str (format nil "Request Date: ~A" (get-date-string reqdate))))
				 (:p (cl-who:str (format nil "Payment Mode: ~A" payment-mode)))
				 (:p (when (and (equal payment-mode "UPI") utrnum)
				       (cl-who:str (format nil "UTR Number: ~A" utrnum))))
				 (:p (cl-who:str (format nil "Phone: ~A" phone)))
				 ;;If email is given by the guest customer during shopping
				 (when (> (length email) 0)
				   (cl-who:htm
				    (:p (cl-who:str (format nil "Email: ~A" email)))))
				 ;; Shipping address
				 (:p (cl-who:str (format nil "Shipping Address: ~A ~A ~A ~A" shipaddress shipcity shipstate shipzipcode)))
				 ;; billing address
				 (when (not billsameasshipchecked)
				   (cl-who:htm
				    (:p (cl-who:str (format nil "Billing Address: ~A, ~A, ~A, ~A" billaddress billcity billstate billzipcode)))))
		  		 ;; GST Number and Organization
				 (when (and claimitcchecked (> (length gstnumber) 0))
				   (cl-who:htm
				    (:p (cl-who:str (format nil "GST Number: ~A/~A" gstnumber gstorgname)))))))
			 (with-html-div-col-6
			   (:div :class "place-order-details"
				 
				 (:p (cl-who:str (format nil "Sub-total: ~A ~$" currsymbol shopcart-total)))
				 (:p (cl-who:str (format nil "Shipping: ~A ~$" currsymbol delivery-display)))
				 (:hr)
				 (:p (:h2 (:span :class "text-bg-success" (cl-who:str (format nil "Total: ~A ~$" currsymbol  (+ shopcart-total shipping-cost))))))
		  		  
				 (cond
				   ((and (equal payment-mode "OPY") (or (equal company-type "COMMUNITY")
									(equal company-type "BASIC")
									(equal company-type "PROFESSIONAL")))
				    (cl-who:str (make-payment-request-html (format nil "~A" shopcart-total)   (format nil "~A" wallet-id) "live" order-cxt email)))
				   ((and (equal payment-mode "OPY")
					 (equal company-type "TRIAL"))
				    (cl-who:str (make-payment-request-html (format nil "~A" shopcart-total)   (format nil "~A" wallet-id) "test" order-cxt email)))
				   (T (with-html-form-having-submit-event "placeorderform" "dodmyorderaddaction"  
					(:span :class "input-group-btn" (:button :class "btn btn-lg btn-primary btn-block" :type "submit" "Place Order" ))))))))))))
			  
	  (widget3 (function (lambda ()
		      (cl-who:with-html-output (*standard-output* nil)
			(cl-who:str ordertemplate)))))
	  (widget4 (function (lambda ()
		     (if (or (equal orderpickupinstore "Y")  (equal vshipping-enabled "N")) (displaystorepickupwidget vendoraddress))))))
      (list widget1 widget2 widget3 widget4))))



(defun dod-controller-cust-show-shopcart-readonly()
  (with-cust-session-check
    (with-mvc-ui-page "Customer Shopping Cart Final" #'create-model-for-custshowshopcartreadonly #'create-widgets-for-custshowshopcartreadonly :role :customer)))
			   
; This is a pure function. 
(defun get-order-items-total-for-vendor (vendor order-items) 
  (let ((vendor-id (slot-value vendor 'row-id)))
    (round-to-2-decimal (reduce #'+ (remove nil (mapcar (lambda (item)
				      (let ((pricewith-discount (calculate-order-item-cost item))
					    (prd-qty (slot-value item 'prd-qty)))
					(if (equal vendor-id (slot-value item 'vendor-id)) 
					    (* pricewith-discount prd-qty)))) order-items))))))

(defun get-shop-cart-total (order-items)
  (let* ((total (reduce #'+  (mapcar (lambda (item)
				       (let* ((pricewith-discount (calculate-order-item-cost item)) 
					      (prd-qty (slot-value item 'prd-qty)))
					 (* pricewith-discount prd-qty))) order-items))))
    total ))

(defun get-opref-items-total-for-vendor (vendor opref-items) 
 (let ((vendor-id (slot-value vendor 'row-id)))
  (reduce #'+ (remove nil (mapcar (lambda (item) 
				    (let* ((product (get-opf-product item))
					   (vendor (product-vendor product))
					   (prd-qty (slot-value item 'prd-qty))
					   (pricewith-discount (calculate-order-item-cost item)))
				      (if (equal vendor-id (slot-value vendor 'row-id))
					  (* pricewith-discount prd-qty)))) opref-items)))))


(defun filter-order-items-by-vendor (vendor order-items)
  (let ((vendor-id (slot-value vendor 'row-id)))
	(remove nil (mapcar (lambda (item) (if (equal vendor-id (slot-value item 'vendor-id)) item)) order-items))))

(defun filter-opref-items-by-vendor (vendor opref-items)
  (let ((vendor-id (slot-value vendor 'row-id)))
	(remove nil (mapcar (lambda (item) 
			      (let* ((product (get-opf-product item))
				    (vendor (product-vendor product)))
			      (if (equal vendor-id (slot-value vendor 'row-id)) item))) opref-items))))



	
;This is a pure function without any side effects.
(defun get-shopcart-vendorlist (shopcart-items)
(remove-duplicates  (mapcar (lambda (odt) 
	   (select-vendor-by-id (slot-value odt 'vendor-id)))  shopcart-items)
:test #'equal
:key (lambda (vendor) (slot-value vendor 'row-id)))) 

(defun get-opref-vendorlist (opreflist) 
  (remove-duplicates (mapcar (lambda (opref) 
			       (let ((product (get-opf-product opref))) 
				 (product-vendor product))) opreflist) 
		     :test #'equal
		     :key (lambda (vendor) (slot-value vendor 'row-id))))

(defun create-model-for-custupdatecart ()
  (let* ((prd-id (hunchentoot:parameter "prd-id"))
	 (prd-qty (hunchentoot:parameter "prdqty"))
	 (myshopcart (hunchentoot:session-value :login-shopping-cart))
	 (odt (if myshopcart (search-item-in-list  'prd-id (parse-integer prd-id)  myshopcart )))
	 (redirectlocation "/hhub/dodcustshopcart"))
    (setf (slot-value odt 'prd-qty) (parse-integer prd-qty))
    (function (lambda ()
      (values redirectlocation)))))
 
(defun create-widgets-for-custupdatecart (modelfunc)
  (multiple-value-bind (redirectlocation) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     redirectlocation))))
      (list widget1))))

(defun dod-controller-cust-update-cart ()
    :documentation "update the shopping cart by modifying the product quantity"
  (with-cust-session-check
    (let ((uri (with-mvc-redirect-ui #'create-model-for-custupdatecart #'create-widgets-for-custupdatecart)))
      (format nil "~A" uri))))
		 
(defun dod-controller-create-cust-wallet ()
  :documentation "If the customer wallet is not defined, then define it now"
  (let ((vendor (select-vendor-by-id (hunchentoot:parameter "vendor-id"))))
    (if vendor (create-wallet (get-login-customer) vendor (get-login-customer-company)))
    (if vendor (hunchentoot:log-message* :info "Created wallet for vendor ~A" (slot-value vendor 'name)))
    (hunchentoot:redirect (format nil "/hhub/dodcustindex"))))

(defun create-model-for-custaddtocart ()
  (let* ((prd-id (parse-integer (hunchentoot:parameter "prd-id")))
	 (prdqty (parse-integer (hunchentoot:parameter "prdqty")))
	 (productlist (hunchentoot:session-value :login-prd-cache))
	 (myshopcart (hunchentoot:session-value :login-shopping-cart))
	 (product (search-item-in-list 'row-id prd-id productlist))
	 (company (product-company product))
	 (current-price (slot-value product 'current-price))
	 (current-discount (slot-value product 'current-discount))
	 (vendor (product-vendor product))
	 (vendor-id (slot-value vendor 'row-id))
	 (wallet (get-cust-wallet-by-vendor (get-login-customer) vendor company))
	 (odt (create-odtinst-shopcart nil product  prdqty current-price current-discount company))
	 (redirectlocation (format nil "/hhub/hhubcustvendorstore?id=~A" vendor-id)))

    ;;(unless wallet (hunchentoot:redirect (format nil "/hhub/createcustwallet?vendor-id=~A" vendor-id)))
    (unless wallet (setf redirectlocation (format nil "/hhub/createcustwallet?vendor-id=~A" vendor-id)))
    (when (and wallet (> prdqty 0)) 
      (setf (hunchentoot:session-value :login-shopping-cart) (append myshopcart (list odt)))
      (setf (hunchentoot:session-value :login-active-vendor) vendor))
    (function (lambda ()
      (values redirectlocation)))))

(defun create-widgets-for-custaddtocart (modelfunc)
  (multiple-value-bind (redirectlocation) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     redirectlocation))))
      (list widget1))))

(defun dod-controller-cust-add-to-cart ()
  :documentation "This function is responsible for adding the product and product quantity to the shopping cart."
  (with-cust-session-check
    (let ((uri (with-mvc-redirect-ui #'create-model-for-custaddtocart #'create-widgets-for-custaddtocart)))
      (format nil "~A" uri))))


;;;;;;;;;;;;;;;;;;;;;;;;; PRODUCT DETAIL PAGE FOR SHARED PUBLIC VIEW ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(defun create-model-for-prddetailsforguestcustomer ()
  (let* ((parambase64 (hunchentoot:parameter "key"))
	 (param-csv (cl-base64:base64-string-to-string (hunchentoot:url-decode parambase64)))
	 (paramslist (first (cl-csv:read-csv param-csv
					     :skip-first-p T
					     :map-fn #'(lambda (row)
							 row))))
	 (tenant-id (nth 0 paramslist))
	 (prd-id (nth 1 paramslist)))
    ;; login as guest customer. 
    (dod-cust-login-as-guest :tenant-id tenant-id :session-time-limit 300)
    (let* ((lstshopcart (hunchentoot:session-value :login-shopping-cart))
	   (company (hunchentoot:session-value :login-customer-company))
	   (product (select-product-by-id prd-id company))
	   (customer (get-login-customer))
	   (prdinshopcart (prdinlist-p prd-id lstshopcart)))
      (function (lambda ()
	(values product customer prdinshopcart))))))

(defun create-widgets-for-prddetailsforguestcustomer (modelfunc)
  (multiple-value-bind (product customer prdinshopcart) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (product-card-with-details-for-customer product customer prdinshopcart)))))
      (list widget1))))


(defun dod-controller-prd-details-for-guest-customer ()
  (with-mvc-ui-page "Product Details Public" #'create-model-for-prddetailsforguestcustomer #'create-widgets-for-prddetailsforguestcustomer :role :customer))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;; END PRODUCT DETAIL PAGE FOR SHARED PUBLIC VIEW ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun customer-add-to-cart-widget (units-in-stock product product-pricing prd-id prdincart-p numitemsincart)
  :description "Create the HTML required for Add to Cart button"
  (let ((idsubmitevent (format nil "idprdaddtocart~A~A" prd-id (gensym))))
  (cl-who:with-html-output (*standard-output* nil)   
    (with-catch-submit-event idsubmitevent
      (with-html-div-row
	(if  prdincart-p 
	     (cl-who:htm
	      (with-html-div-col-6 :data-bs-toggle "tooltip" :title "Added to Cart"
		(:a :class "btn btn-sm btn-success" :role "button"  :onclick "return false;" :href (format nil "javascript:void(0);")(:i :class "fa-solid fa-check"))))
	     ;; else 
	     (if (and units-in-stock (> units-in-stock 0))
		   (cl-who:htm
		    (with-html-div-col-6 :data-bs-toggle "tooltip" :title "Add to Cart" 
		      (:button  :data-bs-toggle "modal" :data-bs-target (format nil "#producteditqty-modal~A" prd-id)  :href "#"   :class "add-to-cart-btn" :onclick "addtocartclick(this.id);" :id (format nil "btnaddproduct_~A" prd-id) :name (format nil "btnaddproduct~A" prd-id)  "Add to cart&nbsp; " (:i :class "fa-solid fa-plus"))
		      (modal-dialog-v2 (format nil "producteditqty-modal~A" prd-id) (cl-who:str (format nil "Edit Product Quantity - Available: ~A" units-in-stock)) (product-qty-add-html product product-pricing))))
		   ;; else
		   (cl-who:htm
		    (with-html-div-col-6 :data-bs-toggle "tooltip" :title "Out of Stock" 
		      (:h5 (:span :class "label label-danger" "Out Of Stock"))))))
	;; add a buy now button here
	(if (> numitemsincart 0)
	    (cl-who:htm
	     (with-html-div-col-6 :style "align: right;" 
	       (:a :class "btn btn-sm btn-primary " :href "dodcustshopcart" :style "font-weight: bold; font-size: 20px !important;" "Go to Cart " (:i :class "fa-solid fa-cart-shopping") (:span :class "position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" (cl-who:str (format nil "~A" numitemsincart))))))))))))


(defun dod-controller-customer-search-vendor ()
  (with-cust-session-check
    (let* ((company (get-login-customer-company))
	   (search-clause (hunchentoot:parameter "vendorlivesearch"))
	   (vendorlist (if (not (equal "" search-clause)) (select-vendors-by-name search-clause company))))
      (cl-who:with-html-output (*standard-output* nil)
	;;(logiamhere (format nil "I am in vendor search. Result = ~d vendors" (length vendorlist)))
	(cl-who:str (display-vendors-widget vendorlist))))))


(defun create-model-for-customerindexpage ()
  (let* ((lstshopcart (hunchentoot:session-value :login-shopping-cart))
	 (lstcount (length lstshopcart))
	 (lstprodcatg (hunchentoot:session-value :login-prdcatg-cache))
	 (catgcount (length lstprodcatg))
	 (selectedcatg (nth (random catgcount) lstprodcatg))
	 (selectedcatgid (slot-value selectedcatg 'row-id))
	 (selectedcatgname (slot-value selectedcatg 'catg-name))
	 (lstproducts (hunchentoot:session-value :login-prd-cache))
	 (company (get-login-customer-company))
	 (lstvendors (select-vendors-for-company company))
	 (activevendor (hunchentoot:session-value :login-active-vendor))
	 (prdcount (length lstproducts))
	 (first100products (if (> prdcount 100) (subseq lstproducts 0 100))))
    (function (lambda ()
      (values lstshopcart lstproducts lstcount lstprodcatg  selectedcatgid selectedcatgname  lstvendors activevendor prdcount first100products)))))
    	 
(defun create-widgets-for-customerindexpage (modelfunc)
  (multiple-value-bind
	(lstshopcart lstproducts lstcount lstprodcatg  selectedcatgid selectedcatgname  lstvendors activevendor prdcount first100products)
      (funcall modelfunc)
    (let* ((widget1 (function (lambda ()
		     (shopping-cart-widget lstcount "dodcustshopcart"))))
	   (widget2 (function (lambda ()
		      (unless activevendor
			(display-products-carousel 4 (hunchentoot:session-value :login-prd-cache))))))
	   (widget3 (function (lambda ()
		      (unless activevendor
			(cl-who:with-html-output (*standard-output* nil)
			  (:span (:h5 "Top Vendors"))
			  (with-html-search-form "idsearchvendors" "searchvendors" "idvendorlivesearch" "vendorlivesearch" "hhubcustvendorsearch" "onkeyupsearchform1event();" "Vendor Store Search..."
			    (submitsearchform1event-js "#idvendorlivesearch" "#vendorlivesearchresult"))
			  (cl-who:str (display-vendors-widget lstvendors))
			  (:hr)))
		      (when activevendor
			(cl-who:with-html-output (*standard-output* nil)
		       	  (:span (:h5 (cl-who:str (format nil "You are now in ~A Store" (slot-value activevendor 'name)))))
			  (cl-who:str (display-vendors-widget (list activevendor)))
			  (:hr))))))
	   (widget4 (function (lambda ()
		      (ui-list-prod-catg lstprodcatg))))
	   (widget5 (function (lambda ()
		      (display-products-by-category-widget selectedcatgid selectedcatgname))))
	   
	   (widget6 (function (lambda ()
		      (product-search-widget lstcount)
		      (if (> prdcount 100)
			  (cl-who:with-html-output (*standard-output* nil :prologue t :indent t)
			    (cl-who:str (ui-list-customer-products first100products lstshopcart)))
			  ;;else
			  (cl-who:with-html-output (*standard-output* nil :prologue t :indent t)
			    (cl-who:str (ui-list-customer-products lstproducts lstshopcart)))))))
	   (widget7 (function (lambda ()
		      (when activevendor (whatsapp-widget (slot-value activevendor 'phone)))))))
	   (list widget1 widget2 widget3 widget4 widget5 widget6 widget7))))


(defun dod-controller-cust-index ()
  (with-cust-session-check
    (with-mvc-ui-page "Welcome Customer" #'create-model-for-customerindexpage #'create-widgets-for-customerindexpage :role :customer)))

(defun shopping-cart-widget (itemscount target)
  (cl-who:with-html-output (*standard-output* nil) 
    (:a :id "floatingcheckoutbutton" :href target :style "font-weight: bold; font-size: 20px !important;"  (:i :class "fa-solid fa-cart-shopping") (:span :class "position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" (cl-who:str (format nil "~A" itemscount))))))

(defun product-search-widget (itemscount)
  (cl-who:with-html-output (*standard-output* nil) 
    (:br)
    (with-html-div-row
      (with-html-div-col-6
	(with-html-search-form "idsearchproducts" "searchproducts" "idprdlivesearch" "prdlivesearch" "dodsearchproducts" "onkeyupsearchform2event();"  "Search Products..."
	  (submitsearchform2event-js "#idprdlivesearch" "#prdlivesearchresult" )))
      ;; Display the My Cart button.
      (with-html-div-col-6 
	(:a :class "btn btn-lg btn-primary btn-block" :href "dodcustshopcart" :style "font-weight: bold; font-size: 20px !important;" "Buy Now " (:i :class "fa-solid fa-cart-shopping") (:span :class "position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" (cl-who:str (format nil "~A" itemscount))))))))

(defun create-model-for-custprodbycatg()
  (let* ((catg-id (parse-integer (hunchentoot:parameter "id")))
	 (lstshopcart (hunchentoot:session-value :login-shopping-cart))
	 (lstproducts (hunchentoot:session-value :login-prd-cache))
	 (lstprodcatg (hunchentoot:session-value :login-prdcatg-cache))
	 (lstprodbycatg (if lstproducts (filter-products-by-category catg-id lstproducts))))
    (function (lambda()
      (values lstshopcart lstprodcatg lstprodbycatg)))))

(defun create-widgets-for-custprodbycatg (modelfunc)
  (multiple-value-bind (lstshopcart lstprodcatg lstprodbycatg) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (shopping-cart-widget (length lstshopcart) "dodcustshopcart"))))
	  (widget2 (function (lambda ()
		     (product-search-widget (length lstshopcart)))))
	  (widget3 (function (lambda ()
		     (ui-list-prod-catg lstprodcatg))))
	  (widget4 (function (lambda ()
		     (ui-list-customer-products lstprodbycatg lstshopcart)))))
      (list widget1 widget2 widget3 widget4)))) 

(defun dod-controller-customer-products-by-category ()
  :documentation "This function lists the customer products by category"
  (with-cust-session-check
    (with-mvc-ui-page "Products by Category" #'create-model-for-custprodbycatg #'create-widgets-for-custprodbycatg :role :customer)))
    	


(defun create-model-for-custprodbyvendor ()
  (let* ((vendor-id (parse-integer (hunchentoot:parameter "id")))
	 (vendor (select-vendor-by-id vendor-id))
	 (vphone (slot-value vendor 'phone))
	 (vname (slot-value vendor 'name))
	 (lstshopcart (hunchentoot:session-value :login-shopping-cart))
	 (lstproducts (hunchentoot:session-value :login-prd-cache))
	 (lstprodcatg (hunchentoot:session-value :login-prdcatg-cache))
	 (lstprodbyvendor (if lstproducts (filter-products-by-vendor vendor-id lstproducts))))
    (function (lambda ()
      (values vphone vname lstshopcart lstprodcatg lstprodbyvendor)))))
  
(defun create-widgets-for-custprodbyvendor (modelfunc)
  (multiple-value-bind (vphone vname lstshopcart lstprodcatg lstprodbyvendor) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil) 
		       (:span (:h5 (cl-who:str (format nil "You are now in ~A Store" vname))))))))
	  (widget2 (function (lambda ()
		     (shopping-cart-widget (length lstshopcart) "dodcustshopcart"))))
	  (widget3 (function (lambda ()
		     (product-search-widget (length lstshopcart)))))
	  (widget4 (function (lambda ()
		     (ui-list-prod-catg lstprodcatg))))
	  (widget5 (function (lambda ()
		     (ui-list-customer-products lstprodbyvendor lstshopcart))))
	  (widget6 (function (lambda()
		     (whatsapp-widget vphone))))
	  (widget7 (function (lambda ()
		     (cl-who:with-html-output (*standard-output* nil)
		       (with-html-div-row
			 (with-html-div-col-2 "")
			 (with-html-div-col-8
			   (:a :class "btn btn-lg btn-primary btn-block" :href "dodcustshopcart" :style "font-weight: bold; font-size: 20px !important;" "Buy Now " (:i :class "fa-solid fa-cart-shopping") (:span :class "position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" (cl-who:str (format nil "~A" (length lstshopcart))))))
			   (with-html-div-col-2 "")))))))
	  (list widget1 widget2 widget3 widget4 widget5 widget6 widget7))))

(defun dod-controller-customer-products-by-vendor ()
  :documentation "This function lists the customer products by category"
  (with-cust-session-check
    (with-mvc-ui-page "Products by vendor" #'create-model-for-custprodbyvendor #'create-widgets-for-custprodbyvendor :role :customer)))

(defun display-products-by-category-widget (catg-id catg-name)
  :documentation "This function lists the customer products by category"
  (let* ((lstproducts (hunchentoot:session-value :login-prd-cache))
	 (lstshopcart (hunchentoot:session-value :login-shopping-cart))
	 (lstprodbycatg (if lstproducts (filter-products-by-category catg-id lstproducts))))
      (cl-who:with-html-output (*standard-output* nil)
	;;(logiamhere (format nil "display-products-by-category-widget catg-id is ~d. Product count is ~d" catg-id (length lstprodbycatg)))
	(:span (:h5 (cl-who:str (format nil "~A" catg-name))))
	(cl-who:str (ui-list-cust-products-horizontal lstprodbycatg lstshopcart))
	(:hr))))


(defun display-vendors-widget (vendorlist)
  :documentation "This function displays all the vendors for the given customers account"
  (cl-who:with-html-output-to-string (*standard-output* nil :prologue t :indent t)
    (:div :id "vendorlivesearchresult" :class "prd-vendors-container" :style "width: 100%; display:flex; overflow:auto;"
	  ;;(:div :id "vendorlivesearchresult" 
		(with-html-div-row  :style "padding: 30px 20px; display: flex; align-items:center; justify-content:center; flex-wrap: nowrap;"  
		  (mapcar (lambda (vendor)
			    (cl-who:htm (:div :class "vendor-card" (vendor-card vendor)))) vendorlist)))))

(defun create-model-for-custshowshopcart ()
  (let* ((company (get-login-customer-company))
	 (lstshopcart (hunchentoot:session-value :login-shopping-cart))
	 (lstcount (length lstshopcart))
	 (prd-cache (hunchentoot:session-value :login-prd-cache))
	 (total  (get-shop-cart-total lstshopcart))
	 (currsymbol (get-currency-html-symbol (get-account-currency company)))
	 (products (mapcar (lambda (odt)
			     (let ((prd-id (slot-value odt 'prd-id)))
			       (search-item-in-list 'row-id prd-id prd-cache ))) lstshopcart)))
    (function (lambda ()
      (values lstshopcart lstcount  total products currsymbol)))))
      
(defun create-widgets-for-custshowshopcart (modelfunc)
  (multiple-value-bind (lstshopcart lstcount  total products currsymbol) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     (with-customer-breadcrumb))))
	  (widget2 (function (lambda ()
		     (when (> lstcount 0)
		       ;; Need to select the order details instance here instead of product instance. Also, ui-list-shop-cart should be based on order details instances. 
		       ;; This function is responsible for displaying the shopping cart. 
		       (cl-who:with-html-output (*standard-output* nil)
			 (with-html-div-row (:br))
			 (with-html-div-row
			   (:div :class "col-6"
				 (:h6 (cl-who:str (format nil "Shopping Cart - ~A Items" (length products))))))
			 (with-html-div-row
			   (:div :class "col-6" 
				 (cl-who:htm  (:a :class "btn btn-primary" :role "button" :href "/hhub/dodcustindex" "Back To Shopping"  ))))
			 (:hr)
			 (with-html-div-row
			   (with-html-div-col-6
			     (:h4 (:span :class "label label-default" (cl-who:str (format nil "Total = ~A ~$" currsymbol total))))
			     (:h6 (:span :class "label label-default" "Taxes & Shipping charges will be added later.")))
			   (with-html-div-col-6 :style "align: right;" 
			     (:a :class "btn btn-lg btn-primary btn-block" :href "dodcustordershipaddrpage" :style "font-weight: bold; font-size: 20px !important;" "Checkout " (:i :class "fa-solid fa-cart-shopping") (:span :class "position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" (cl-who:str (format nil "~A" lstcount))))))
			 (:hr))))))
	  (widget3 (function (lambda ()
		     (if (> lstcount 0)
			 (cl-who:with-html-output (*standard-output* nil :prologue t :indent t)   
			   (cl-who:str (ui-list-shopcart products lstshopcart)))
			 ;;else
			 (show-empty-shopping-cart)))))
	  (widget4 (function (lambda ()
		     (submitformevent-js "#idcustshoppingcartitems"))))
	  (widget5 (function (lambda ()
		     (when (> lstcount 0)
		       (cl-who:with-html-output (*standard-output* nil) 
			 (with-html-div-row
			   (with-html-div-col-6
			     (cl-who:htm  (:a :class "btn btn-primary" :role "button" :href "/hhub/dodcustindex" "Back To Shopping" )))
			   (with-html-div-col-6 :style "align: right;" 
			     (:a :class "btn btn-lg btn-primary btn-block" :href "dodcustordershipaddrpage" :style "font-weight: bold; font-size: 20px !important;" "Checkout " (:i :class "fa-solid fa-cart-shopping") (:span :class "position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" (cl-who:str (format nil "~A" lstcount))))))))))))
      (list widget1 widget2 widget3 widget4 widget5))))
	    
(defun dod-controller-cust-show-shopcart ()
    :documentation "This is a function to display the shopping cart."
    (with-cust-session-check 
      (with-mvc-ui-page "Customer Shopcart" #'create-model-for-custshowshopcart #'create-widgets-for-custshowshopcart :role :customer)))
     

(defun show-empty-shopping-cart ()
  (cl-who:with-html-output (*standard-output* nil :prologue t :indent t)   
    (with-html-div-row
      (with-html-div-col 
	(:h4 "0 items in shopping cart") 
	(:a :class "btn btn-primary"  :role "button" :href "/hhub/dodcustindex" (:i :class "fa-solid fa-arrow-left"))))))


(defun create-model-for-removeshopcartitem ()
  (let ((action (hunchentoot:parameter "action"))
	(prd-id (parse-integer (hunchentoot:parameter "id")))
	(myshopcart (hunchentoot:session-value :login-shopping-cart))
	(redirectlocation "/hhub/dodcustshopcart"))
    (if (equal action "remitem" ) (setf (hunchentoot:session-value :login-shopping-cart) (remove (search-item-in-list 'prd-id  prd-id  myshopcart  ) myshopcart)))
    (when (= (length (hunchentoot:session-value :login-shopping-cart)) 0)
      (setf (hunchentoot:session-value :login-active-vendor) nil))
    (function (lambda ()
      (values redirectlocation)))))

(defun create-widgets-for-removeshopcartitem (modelfunc)
  (multiple-value-bind (redirectlocation) (funcall modelfunc)
    (let ((widget1 (function (lambda ()
		     redirectlocation))))
      (list widget1))))

(defun dod-controller-remove-shopcart-item ()
    :documentation "This is a function to remove an item from shopping cart."
    (with-cust-session-check
      (let ((uri (with-mvc-redirect-ui #'create-model-for-removeshopcartitem #'create-widgets-for-removeshopcartitem)))
	(format nil "~A" uri))))

(defun dod-cust-login-as-guest (&key tenant-id (session-time-limit 600))
   (handler-case 
	;expression
       (let* ((customer (car (clsql:select 'dod-cust-profile :where [and
			      [= [:phone] "9999999999"]
			      [= [:cust-type] "GUEST"]
			      [= [:tenant-id] tenant-id]
			      [= [:deleted-state] "N"]]
			      :caching nil :flatp t :database *dod-db-instance* )))
	      (customer-id (if customer (slot-value customer 'row-id)))
	      (customer-name (if customer (slot-value customer 'name)))
	      (customer-company (if customer (slot-value customer 'company)))
	      (customer-tenant-id (if customer-company (slot-value customer-company 'row-id)))
	      (customer-company-name (if customer-company (slot-value customer-company 'name)))
	      (customer-company-website (if customer-company (slot-value customer-company 'website)))
	      (company-exturl (if customer-company (slot-value customer-company 'external-url)))
	      (customer-type (if customer (slot-value customer 'cust-type)))
	      (login-shopping-cart '()))

	 (when (and customer
		    (null (hunchentoot:session-value :login-customer-name))) ;; customer should not be logged-in in the first place.
	   (progn
	     (hunchentoot:log-message* :info "Login successful for customer  ~A" customer-name)
	     (hunchentoot:start-session)
	     (setf hunchentoot:*session-max-time* session-time-limit)
	     (setf (hunchentoot:session-value :login-customer ) customer)
	     (setf (hunchentoot:session-value :login-customer-name) customer-name)
	     (setf (hunchentoot:session-value :login-customer-id) customer-id)
	     (setf (hunchentoot:session-value :login-customer-type) customer-type)
	     (setf (hunchentoot:session-value :login-customer-tenant-id) customer-tenant-id)
	     (setf (hunchentoot:session-value :login-customer-company-name) customer-company-name)
	     (setf (hunchentoot:session-value :login-customer-company-website) customer-company-website)
	     (setf (hunchentoot:session-value :login-customer-company) customer-company)
	     (setf (hunchentoot:session-value :login-shopping-cart) login-shopping-cart)
	     ;; There is no need for daily order preference, orders since this is a guest user. 
	     ;; (setf (hunchentoot:session-value :login-cusopf-cache) (get-opreflist-for-customer  customer)) 
	     ;; There is no need to set the orders for customer as it is a guest customer. 
	     ;;(setf (hunchentoot:session-value :login-cusord-cache) (get-orders-for-customer customer))
	     (setf (hunchentoot:session-value :login-prd-cache) (select-products-by-company customer-company))
	     (setf (hunchentoot:session-value :login-prdcatg-cache) (select-prdcatg-by-company customer-company))
	     (unless (equal customer-tenant-id *HHUB-DEMO-TENANT-ID*)
	       (hunchentoot:set-cookie "community-url" :value company-exturl :expires (+ (get-universal-time) 10000000) :path "/")
	       (hunchentoot:set-cookie "community-name" :value customer-company-name :path "/" :expires (+ (get-universal-time) 10000000))))))
     
     ;; Handle this condition
     (clsql:sql-database-data-error (condition)
       (if (equal (clsql:sql-error-error-id condition) 2013 )
	   (progn
	     (nst-db-refresh)
	     ;; (clsql:reconnect :database *dod-db-instance*)
	     (hunchentoot:redirect "/hhub/customer-login.html"))))))
    

(defun dod-cust-login (&key phone password)
  (handler-case 
					;expression
      
      (let* ((customer (car (clsql:select 'dod-cust-profile :where [and
					  [= [:phone] phone]
					  [= [:cust-type] "STANDARD"]
					  [= [:deleted-state] "N"]]
					  :caching nil :flatp t :database *dod-db-instance* )))
	     (pwd (if customer (slot-value customer 'password)))
	     (salt (if customer (slot-value customer 'salt)))
	     (password-verified (if customer  (check-password password salt pwd)))
	     (customer-id (if customer (slot-value customer 'row-id)))
	     (customer-name (if customer (slot-value customer 'name)))
	     (customer-company (if customer (get-company customer)))
	     (customer-tenant-id (if customer-company (slot-value customer-company 'row-id)))
	     (customer-company-name (if customer-company (slot-value customer-company 'name)))
	     (customer-company-website (if customer-company (slot-value customer-company 'website)))
	     (customer-type (if customer (slot-value customer 'cust-type)))
	     (login-shopping-cart '()))

	(unless customer (hunchentoot:redirect "/hhub/customer-login.html"))
	(when (and customer
		 password-verified
		 (null (hunchentoot:session-value :login-customer-name))) ;; customer should not be logged-in in the first place.
	(progn
	  (hunchentoot:log-message* :info "Login successful for customer  ~A" customer-name)
	  (hunchentoot:start-session)
	  (setf hunchentoot:*session-max-time* (* 3600 8))
	  (setf (hunchentoot:session-value :login-customer ) customer)
	  (setf (hunchentoot:session-value :login-customer-name) customer-name)
	  (setf (hunchentoot:session-value :login-customer-id) customer-id)
	  (setf (hunchentoot:session-value :login-customer-type) customer-type)
	  (setf (hunchentoot:session-value :login-customer-tenant-id) customer-tenant-id)
	  (setf (hunchentoot:session-value :login-customer-company-name) customer-company-name)
	  (setf (hunchentoot:session-value :login-customer-company-website) customer-company-website)
	  (setf (hunchentoot:session-value :login-customer-company) customer-company)
	  (setf (hunchentoot:session-value :login-shopping-cart) login-shopping-cart)
	  (setf (hunchentoot:session-value :login-cusopf-cache) (get-opreflist-for-customer  customer)) 
	  (setf (hunchentoot:session-value :login-prd-cache )  (select-products-by-company customer-company))
	  (setf (hunchentoot:session-value :login-prdcatg-cache) (select-prdcatg-by-company customer-company))
	  (setf (hunchentoot:session-value :login-cusord-cache) (get-orders-for-customer customer))
	  (hunchentoot:set-cookie "community-url" :value (format nil "~A/hhub/dascustloginasguest?tenant-id=~A" *siteurl* (get-login-cust-tenant-id)) :expires (+ (get-universal-time) 10000000) :path "/")
	  )))

        ; Handle this condition
   
      (clsql:sql-database-data-error (condition)
	  (if (equal (clsql:sql-error-error-id condition) 2006 ) (progn
								   (nst-db-refresh)
								   ;;(clsql:reconnect :database *dod-db-instance*)
								   (hunchentoot:redirect "/hhub/customer-login.html"))))))

(defun dod-cust-login-with-otp (&key phone)
  (handler-case 
					;expression
      (let* ((customer (car (clsql:select 'dod-cust-profile :where [and
					  [= [:phone] phone]
					  [= [:cust-type] "STANDARD"]
					  [= [:deleted-state] "N"]]
					  :caching nil :flatp t :database *dod-db-instance* )))
	     (customer-id (if customer (slot-value customer 'row-id)))
	     (customer-name (if customer (slot-value customer 'name)))
	     (customer-company (if customer (get-company customer)))
	     (customer-tenant-id (if customer-company (slot-value customer-company 'row-id)))
	     (customer-company-name (if customer-company (slot-value customer-company 'name)))
	     (customer-company-website (if customer-company (slot-value customer-company 'website)))
	     (customer-type (if customer (slot-value customer 'cust-type)))
	     (login-shopping-cart '()))

	(if (null customer) nil)
	(when (and customer
		   (null (hunchentoot:session-value :login-customer-name))) ;; customer should not be logged-in in the first place.
	  (hunchentoot:log-message* :info "Login successful for customer  ~A" customer-name)
	  ;; new session, clean slate. 
	  (hunchentoot:start-session)
	  (setf hunchentoot:*session-max-time* (* 3600 8))
	  (setf (hunchentoot:session-value :login-customer ) customer)
	  (setf (hunchentoot:session-value :login-customer-name) customer-name)
	  (setf (hunchentoot:session-value :login-customer-id) customer-id)
	  (setf (hunchentoot:session-value :login-customer-type) customer-type)
	  (setf (hunchentoot:session-value :login-customer-tenant-id) customer-tenant-id)
	  (setf (hunchentoot:session-value :login-customer-company-name) customer-company-name)
	  (setf (hunchentoot:session-value :login-customer-company-website) customer-company-website)
	  (setf (hunchentoot:session-value :login-customer-company) customer-company)
	  (setf (hunchentoot:session-value :login-shopping-cart) login-shopping-cart)
	  (setf (hunchentoot:session-value :login-cusopf-cache) (get-opreflist-for-customer  customer)) 
	  (setf (hunchentoot:session-value :login-prd-cache )  (select-products-by-company customer-company))
	  (setf (hunchentoot:session-value :login-prdcatg-cache) (select-prdcatg-by-company customer-company))
	  (setf (hunchentoot:session-value :login-cusord-cache) (get-orders-for-customer customer))
	  (hunchentoot:set-cookie "community-url" :value (format nil "~A/hhub/dascustloginasguest?tenant-id=~A" *siteurl* (get-login-cust-tenant-id)) :expires (+ (get-universal-time) 10000000) :path "/")
	  (logiamhere (format nil "for phone ~A, I have reached dod-cust-login-with-otp" phone))
	  T))
    ;; Handle this condition
    (clsql:sql-database-data-error (condition)
      (when (equal (clsql:sql-error-error-id condition) 2006 )
	(nst-db-refresh)
	(hunchentoot:redirect "/hhub/customer-login.html")))))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; CUSTOMER PROFILE dropdown value hash tables — same pattern as the
;;; warehouse dropdowns in nst-ui-warehouse.lisp: one defvar + one init
;;; function per dropdown.  Keys are the enum values stored in
;;; dod_cust_profile (see dod-dal-cus.lisp) mapped to human labels.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defvar customer-businesstype-ht (make-hash-table :test 'equal))
(defvar customer-customertype-ht (make-hash-table :test 'equal))
(defvar customer-gstregistrationtype-ht (make-hash-table :test 'equal))
(defvar customer-kycstatus-ht (make-hash-table :test 'equal))
(defvar customer-paymentterms-ht (make-hash-table :test 'equal))

(defun init-customer-businesstype-ht ()
  (setf (gethash "INDIVIDUAL" customer-businesstype-ht) "Individual")
  (setf (gethash "SOLE_PROPRIETORSHIP" customer-businesstype-ht) "Sole Proprietorship")
  (setf (gethash "PARTNERSHIP" customer-businesstype-ht) "Partnership")
  (setf (gethash "LLP" customer-businesstype-ht) "LLP (Limited Liability Partnership)")
  (setf (gethash "PRIVATE_LIMITED" customer-businesstype-ht) "Private Limited Company")
  (setf (gethash "PUBLIC_LIMITED" customer-businesstype-ht) "Public Limited Company")
  (setf (gethash "TRUST" customer-businesstype-ht) "Trust")
  (setf (gethash "SOCIETY" customer-businesstype-ht) "Society / NGO")
  (setf (gethash "GOVERNMENT" customer-businesstype-ht) "Government / PSU")
  (setf (gethash "OTHER" customer-businesstype-ht) "Other"))

(defun init-customer-customertype-ht ()
  (setf (gethash "B2B" customer-customertype-ht) "B2B (Business to Business)")
  (setf (gethash "B2C" customer-customertype-ht) "B2C (Business to Consumer)"))

(defun init-customer-gstregistrationtype-ht ()
  (setf (gethash "REGULAR" customer-gstregistrationtype-ht) "Regular")
  (setf (gethash "COMPOSITION" customer-gstregistrationtype-ht) "Composition")
  (setf (gethash "SEZ" customer-gstregistrationtype-ht) "SEZ")
  (setf (gethash "CASUAL" customer-gstregistrationtype-ht) "Casual Taxable Person")
  (setf (gethash "ISD" customer-gstregistrationtype-ht) "Input Service Distributor")
  (setf (gethash "UNREGISTERED" customer-gstregistrationtype-ht) "Unregistered"))

(defun init-customer-kycstatus-ht ()
  (setf (gethash "PENDING" customer-kycstatus-ht) "Pending")
  (setf (gethash "SUBMITTED" customer-kycstatus-ht) "Submitted")
  (setf (gethash "UNDER_REVIEW" customer-kycstatus-ht) "Under Review")
  (setf (gethash "VERIFIED" customer-kycstatus-ht) "Verified")
  (setf (gethash "REJECTED" customer-kycstatus-ht) "Rejected")
  (setf (gethash "EXPIRED" customer-kycstatus-ht) "Expired"))

(defun init-customer-paymentterms-ht ()
  (setf (gethash "PREPAID" customer-paymentterms-ht) "Prepaid")
  (setf (gethash "COD" customer-paymentterms-ht) "Cash on Delivery")
  (setf (gethash "CREDIT" customer-paymentterms-ht) "Credit")
  (setf (gethash "NET_15" customer-paymentterms-ht) "Net 15 Days")
  (setf (gethash "NET_30" customer-paymentterms-ht) "Net 30 Days")
  (setf (gethash "NET_45" customer-paymentterms-ht) "Net 45 Days")
  (setf (gethash "NET_60" customer-paymentterms-ht) "Net 60 Days"))

(defun init-customer-profile-data ()
  (init-customer-businesstype-ht)
  (init-customer-customertype-ht)
  (init-customer-gstregistrationtype-ht)
  (init-customer-kycstatus-ht)
  (init-customer-paymentterms-ht))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; CUSTOMER PROFILE (tabbed) — MVC page
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Every slot of dod-cust-profile (dod-dal-cus.lisp), mapped to the
;; %Customer ...% placeholder of the same name in customerprofile.html.
;; Placeholders not present in the template are harmless no-ops (the
;; regex-replace-all simply finds nothing) but keep the map complete.
(defparameter *customer-profile-field-map*
  '((row-id                       . "%Customer ID%")
    (name                         . "%Customer Name%")
    (address                      . "%Customer Address%")
    (phone                        . "%Customer Phone%")
    (email                        . "%Customer Email%")
    (firstname                    . "%Customer First Name%")
    (lastname                     . "%Customer Last Name%")
    (fullname                     . "%Customer Full Name%")
    (salutation                   . "%Customer Salutation%")
    (title                        . "%Customer Title%")
    (birthdate                    . "%Customer Birth Date%")
    (picture-path                 . "%Customer Picture Path%")
    (city                         . "%Customer City%")
    (state                        . "%Customer State%")
    (country                      . "%Customer Country%")
    (zipcode                      . "%Customer Zipcode%")
    (deleted-state                . "%Customer Deleted State%")
    (approved-flag                . "%Customer Approved Flag%")
    (approval-status              . "%Customer Approval Status%")
    (approved-by                  . "%Customer Approved By%")
    (cust-type                    . "%Customer Cust Type%")
    (active-flag                  . "%Customer Active Flag%")
    (email-add-verified           . "%Customer Email Add Verified%")
    (suspend-flag                 . "%Customer Suspend Flag%")
    (upi-id                       . "%Customer UPI ID%")
    (legal-company-name           . "%Customer Legal Company Name%")
    (gst-customer-type            . "%Customer Type%")
    (company-name                 . "%Customer Company Name%")
    (legal-name                   . "%Customer Legal Name%")
    (gstin                        . "%Customer GSTIN%")
    (pan-number                   . "%Customer PAN%")
    (business-type                . "%Customer Business Type%")
    (organization-type            . "%Customer Organization Type%")
    (gst-registration-type        . "%Customer GST Registration Type%")
    (tan-number                   . "%Customer TAN Number%")
    (msme-number                  . "%Customer MSME Number%")
    (is-tax-exempt                . "%Customer Is Tax Exempt%")
    (tax-exemption-cert           . "%Customer Tax Exemption Cert%")
    (business-established-date    . "%Customer Business Established Date%")
    (annual-turnover              . "%Customer Annual Turnover%")
    (employee-count               . "%Customer Employee Count%")
    (industry                     . "%Customer Industry%")
    (credit-limit                 . "%Customer Credit Limit%")
    (payment-terms                . "%Customer Payment Terms%")
    (credit-days                  . "%Customer Credit Days%")
    (primary-contact-name         . "%Customer Primary Contact Name%")
    (primary-contact-phone        . "%Customer Primary Contact Phone%")
    (primary-contact-email        . "%Customer Primary Contact Email%")
    (primary-contact-designation  . "%Customer Primary Contact Designation%")
    (accounts-contact-name        . "%Customer Accounts Contact Name%")
    (accounts-contact-phone       . "%Customer Accounts Contact Phone%")
    (accounts-contact-email       . "%Customer Accounts Contact Email%")
    (bank-account-number          . "%Customer Bank Account Number%")
    (bank-ifsc-code               . "%Customer IFSC Code%")
    (bank-name                    . "%Customer Bank Name%")
    (bank-branch                  . "%Customer Bank Branch%")
    (bank-account-holder-name     . "%Customer Bank Account Holder Name%")
    (registered-address           . "%Customer Registered Address%")
    (billing-address              . "%Customer Billing Address%")
    (shipping-address             . "%Customer Shipping Address%")
    (registered-state             . "%Customer Registered State%")
    (registered-city              . "%Customer Registered City%")
    (registered-zipcode           . "%Customer Registered Zipcode%")
    (kyc-status                   . "%Customer KYC Status%")
    (kyc-verified-date            . "%Customer KYC Verified Date%")
    (kyc-verified-by              . "%Customer KYC Verified By%")
    (kyc-documents                . "%Customer KYC Documents%")
    (blacklisted-vendors          . "%Customer Blacklisted Vendors%")
    (last-order-date              . "%Customer Last Order Date%")
    (total-orders                 . "%Customer Total Orders%")
    (total-spent                  . "%Customer Total Spent%")
    (loyalty-points               . "%Customer Loyalty Points%")
    (tenant-id                    . "%Customer Tenant ID%")))
    

(defun com-nst-transaction-customer-profile-page ()
  (with-cust-session-check
    (with-mvc-ui-page "Update customer profile"
                      #'create-model-for-customer-profile-page
                      #'create-widgets-for-customer-profile-page
      :role :customer)))

(defun create-model-for-customer-profile-page ()
  "Model for the tabbed Update Customer Profile page. Mirrors
   create-model-for-addeditwarehouse: load the cached customerprofile
   template (templatenum 2), extract the marker-delimited form fragment,
   then walk *customer-profile-field-map* replacing every placeholder —
   the five dropdown placeholders get <select> HTML, everything else gets
   the stringified slot value. The subject is the logged-in customer
   ('my profile' page), so unlike the warehouse there is no id parameter
   and no create-vs-edit decision — it is always an update."
  (let* ((action "hhubcustupdateaction")
         (company (get-login-customer-company))
         (ctx (make-domain-ctx :actor "CUSTOMER" :tenant company
                               :channel "ONLINE" :source "CUSTOMER"))
         (customer (fetch 'nst-customer
                          (write-to-string (get-login-customer-id)) ctx))
         (customerprofilepagetempl (funcall (nst-get-cached-customer-template-func :templatenum 2)))
         (form-snippet (extract-html-between-markets
                        customerprofilepagetempl
                        "<!--CUSTOMER_PROFILE_FORM_BEGIN-->"
                        "<!--CUSTOMER_PROFILE_FORM_END-->"))
         (current-prefix (and customer (slot-value customer 'doc-prefix)))
         (document-count (and customer
                               (nst-customer-document-count
                                (slot-value customer 'row-id)
                                (slot-value customer 'tenant-id))))
         (docprefix-ok (hunchentoot:parameter "docprefixok"))
         (docprefix-err (hunchentoot:parameter "docprefixerr")))
    (unless form-snippet
      (error "Could not find the <!--CUSTOMER_PROFILE_FORM_BEGIN--> / <!--CUSTOMER_PROFILE_FORM_END--> markers in the customer profile template."))

    ;; Populate the form fields with the logged-in customer's data.
    (dolist (pair *customer-profile-field-map*)
      (let* ((slot (car pair))
             (placeholder (cdr pair))
             (value (and customer (slot-value customer slot))))
        (cond
          ((equal placeholder "%Customer Business Type%")
           ;; Business type: inject the dropdown, not the raw value.
           (let ((dropdown-html
                   (with-output-to-string (stream)
                     (let ((*standard-output* stream))
                       (with-html-dropdown "businesstype" customer-businesstype-ht value)))))
             (setf form-snippet
                   (cl-ppcre:regex-replace-all placeholder form-snippet dropdown-html))))
          ((equal placeholder "%Customer Type%")
           ;; Customer type (B2B/B2C): inject the dropdown, not the raw value.
           (let ((dropdown-html
                   (with-output-to-string (stream)
                     (let ((*standard-output* stream))
                       (with-html-dropdown "customertype" customer-customertype-ht value)))))
             (setf form-snippet
                   (cl-ppcre:regex-replace-all placeholder form-snippet dropdown-html))))
          ((equal placeholder "%Customer GST Registration Type%")
           ;; GST registration type: inject the dropdown, not the raw value.
           (let ((dropdown-html
                   (with-output-to-string (stream)
                     (let ((*standard-output* stream))
                       (with-html-dropdown "gstregistrationtype" customer-gstregistrationtype-ht value)))))
             (setf form-snippet
                   (cl-ppcre:regex-replace-all placeholder form-snippet dropdown-html))))
          ((equal placeholder "%Customer KYC Status%")
           ;; KYC status: inject the dropdown, not the raw value.
           (let ((dropdown-html
                   (with-output-to-string (stream)
                     (let ((*standard-output* stream))
                       (with-html-dropdown "kycstatus" customer-kycstatus-ht value)))))
             (setf form-snippet
                   (cl-ppcre:regex-replace-all placeholder form-snippet dropdown-html))))
          ((equal placeholder "%Customer Payment Terms%")
           ;; Payment terms: inject the dropdown, not the raw value.
           (let ((dropdown-html
                   (with-output-to-string (stream)
                     (let ((*standard-output* stream))
                       (with-html-dropdown "paymentterms" customer-paymentterms-ht value)))))
             (setf form-snippet
                   (cl-ppcre:regex-replace-all placeholder form-snippet dropdown-html))))
          (t
           ;; All other fields: inject the raw stringified value.
           (setf form-snippet
                 (cl-ppcre:regex-replace-all
                  placeholder
                  form-snippet
                  (if value (princ-to-string value) "")))))))
    ;; Return the cleaned-up form fragment plus the action token so the
    ;; widget layer can wrap it in the <form> without repeating the
    ;; create/edit decision logic.
    (function (lambda ()
      (values form-snippet action current-prefix document-count docprefix-ok docprefix-err)))))

(defun create-widgets-for-customer-profile-page (modelfunc)
  ;; The model hands us the form-content fragment and the action it should
  ;; POST to.  Wrap the fragment with with-html-form-having-submit-event so
  ;; the form submission is wired up via parenscript-generated frontend JS.
  (multiple-value-bind (form-snippet action current-prefix document-count docprefix-ok docprefix-err)
      (funcall modelfunc)
    (let ((widget1 (function (lambda ()
                  (cl-who:with-html-output (*standard-output* nil)
                    (with-html-form-having-submit-event "customerprofileform" action
                      (cl-who:str form-snippet))))))

	  (widget2 (function (lambda ()
		      (cl-who:with-html-output (*standard-output* nil)
			(:script :type "text/javascript"
			         (cl-who:str
			          (parenscript:ps
			            (parenscript:chain ($ "document")
			                           (ready (lambda ()
			                                    (let ((warehouse-form
			                                            (or (parenscript:chain document (get-element-by-id "idcustomerprofileform"))
			                                                (parenscript:chain document (query-selector "form[name=\"customerprofileform\"]")))))
			                                      (enable-tab-aware-form-validation warehouse-form)))))))))))))
      (let ((widget3 (function (lambda ()
		      (cl-who:with-html-output (*standard-output* nil)
			(cl-who:str (render-doc-prefix-change-card
				     :customer current-prefix document-count action docprefix-ok docprefix-err)))))))
        (list widget1 widget2 widget3)))))







