
;; -*- Mode: LISP; Syntax: COMMON-LISP; Package: CL-USER; Base: 10 -*-
;;; $Header: hhub.asd,v 1.6 2016/06/26 18:31:03 

;;; Copyright (c) 2016-2026, Nine Technologies.  All rights reserved.

;;; Redistribution and use in source and binary forms, with or without
;;; modification, are permitted provided that the following conditions
;;; are met:

;;;   * Redistributions of source code must retain the above copyright
;;;     notice, this list of conditions and the following disclaimer.

;;;   * Redistributions in binary form must reproduce the above
;;;     copyright notice, this list of conditions and the following
;;;     disclaimer in the documentation and/or other materials
;;;     provided with the distribution.

;;; THIS SOFTWARE IS PROVIDED BY THE AUTHOR 'AS IS' AND ANY EXPRESSED
;;; OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
;;; WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
;;; ARE DISCLAIMED.  IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY
;;; DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
;;; DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE
;;; GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
;;; INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY,
;;; WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING
;;; NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
;;; SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

(asdf:defsystem #:nstores
  :serial t
  :description "Nine Stores  is an online marketplace and e-commerce platform."
  :author "Nine Stores <support@ninestores.in>"
  :license "THIS SOFTWARE IS PROVIDED BY THE AUTHOR 'AS IS' AND ANY EXPRESSED
OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
ARE DISCLAIMED.  IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY
DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE
GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY,
WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING
NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS"
  :version "1.1.1"
  
  :components

  ((:file "package/packages")
   (:file "package/compile")
   ;; Core (some are utilities, no strict DAL/BL/UI structure)
   (:file "core/dod-dal-bo")
   (:file "core/dod-dal-pas")
   (:file "core/dod-dal-pol")
   (:file "core/dod-dal-rol")
   (:file "core/dod-bl-bo")
   (:file "core/dod-bl-err")
   (:file "core/dod-bl-pas")
   (:file "core/dod-bl-pol")
   (:file "core/dod-bl-rol")
   (:file "core/dod-bl-sys")
   (:file "core/dod-bl-utl")
   ;; dod-ini-sys holds the globals every later file reads (including the generated
   ;; symbol DAG), so it loads as early as it can: right after dod-bl-utl, whose
   ;; ENCRYPT it calls at load time while building *SITEPASS*.
   (:file "core/dod-ini-sys")
   (:file "core/dod-ui-attr")
   (:file "core/dod-ui-pol")
   (:file "core/dod-ui-rol")
   (:file "core/dod-ui-utl")
   (:file "core/dtrace")
   (:file "core/extkeys")
   (:file "core/nst-mult-logic")
   (:file "core/nst-bl-beltrusys")
   (:file "core/hhub-bl-ent")
   (:file "core/hhublazy")
   (:file "core/memoize")
   (:file "core/nst-bl-act")
   (:file "core/nst-bl-otp")
   (:file "core/nst-sch-mig")
   (:file "core/nst-bl-conflodis")
   (:file "customer/nst-bl-custapi")
   (:file "invoice/nst-bl-invapi")
   (:file "products/nst-bl-prodapi")
   (:file "core/nst-ui-prosymloo")
   (:file "core/nst-bl-funloodat")
   (:file "core/nst-bl-ollama")
   (:file "core/nst-dal-pincodes")
   (:file "core/nst-bl-pincodes")
   (:file "core/nst-bl-adhara")
   (:file "core/nst-bl-conflodis2")   ; Ring-2/3 route-action dispatcher. AFTER adhara: it uses domain-ctx/make-domain-ctx, request->dispatch, domain->response.
   (:file "core/nst-bl-apidefs2")     ; Ring-4 JSON API boundary over the action routes (one /api/v1 dispatcher + register-api-route).
   (:file "core/dod-ui-site")


 ;; Account
   (:file "account/dod-dal-cmp")
   (:file "account/dod-bl-cmp")
   (:file "account/dod-ui-cmp")
   
   ;; Customer
   ;; NOTE: nst-dal-Customer owns the dod-cust-profile / dod-cust-wallet ORM
   ;; view-classes and address classes (relocated from retired dod-dal-cus).
   ;; nst-bl-Customer now also carries the functions of the retired
   ;; dod-bl-cus, and dod-ui-cus calls those — so it must load first.
   (:file "customer/nst-dal-Customer")
   (:file "customer/nst-bl-Customer")
   (:file "customer/nst-bl-cusadmapi")   ; action routes + API bindings for admin customer approval (needs conflodis2 + apidefs2 + nst-bl-Customer).
   (:file "customer/dod-ui-cus")
   (:file "customer/nst-ui-cuswall")
   (:file "customer/nst-ui-prodetpag")
   (:file "customer/nst-ui-Customer")
   ;; Email
   (:file "email/templates/registration")

   ;; Invoice
   (:file "invoice/nst-dal-ihd")
   (:file "invoice/nst-dal-itm")
   (:file "invoice/nst-bl-ihd")
   (:file "invoice/nst-bl-itm")
   (:file "invoice/nst-dal-invh")    ; nst-invh domain class + boundary models (needs adhara).
   (:file "invoice/nst-dal-invitm")  ; nst-invitm domain class + boundary models (needs adhara).
   ;; nst-bl-invh and nst-bl-invitm REFERENCE EACH OTHER: the header's delete! calls
   ;; nst-soft-delete-invoice-items-for-header, and every item verb calls the header's
   ;; select-invoice-header-by-row-id / invh-status-string. Lisp resolves both at run
   ;; time, and listing nst-bl-invh FIRST is what keeps the build down to ONE
   ;; undefined-function style-warning — nst-bl-invh's reference to the one item
   ;; symbol, which is defined in the file compiled immediately after it.
   (:file "invoice/nst-bl-invh")     ; Tier-1 प्रत्यय for nst-invh (needs nst-dal-ihd for the dod-invoice-header view class, adhara, nst-mult-logic).
   (:file "invoice/nst-bl-invitm")   ; Tier-1 प्रत्यय for nst-invitm + the child लोप helper the header's delete! calls (needs nst-dal-itm for the dod-invoice-items view class, adhara, nst-mult-logic).
   ;; Tier-2 action routes (conflodis2). invhapi FIRST: it holds the inv-* param readers
   ;; invitmapi uses. Both depend at RUN time on the Belnap sentinel ferry + delete ack
   ;; defined in warehouse/nst-bl-whsapi.lisp SECTION 4, which this section loads after.
   (:file "invoice/nst-bl-invhapi")   ; Action routes for nst-invh (needs conflodis2 + apidefs2 + nst-bl-invh).
   (:file "invoice/nst-bl-invitmapi") ; Action routes for nst-invitm (needs conflodis2 + apidefs2 + nst-bl-invitm + nst-bl-invhapi).
   (:file "invoice/nst-ui-ihd")
   (:file "invoice/nst-ui-itm")
   ;; CUSTOMER INWARD INVOICE REGISTER (nst-cinv) — REPLACES nst-{dal,bl,ui}-cusinvreg,
   ;; which redefined the same page/model/widget names, so both could not be listed.
   ;; DAL → BL → UI → API; same order in package/compile.lisp.
   (:file "invoice/nst-dal-cusinv")     ; nst-cinv + nst-cinv-itc-summary domain classes, the slotless request model, the two nst-response-model boundaries, and the dod-v-customer-invoice-register view class (needs adhara + clsql).
   (:file "invoice/nst-bl-cusinv")      ; Tier-1 प्रत्यय for nst-cinv: fetch / enumerate / summarize-itc, the line-derived ITC, the reverse ferry and render-json (needs nst-dal-cusinv, nst-bl-invh for the invh-json-* formatters, nst-bl-invitm for the deleted-state rule, adhara, nst-mult-logic).
   (:file "invoice/nst-ui-cusinv")      ; the ^/hhub/nstcustinvoices register and ^/hhub/nstcustinvoicedetails pages (needs nst-bl-cusinv + cl-who + dod-ui-utl).
   (:file "invoice/nst-bl-cusinvapi")   ; action routes + API bindings for nst-cinv (needs conflodis2 + apidefs2 + nst-bl-cusinv). At RUN time it also needs the Belnap sentinel ferry in warehouse/nst-bl-whsapi.lisp SECTION 4, which this section loads AFTER.
   (:file "invoice/templates/invoicesettings")
   
   ;; Order
   (:file "order/dod-dal-odt")
   (:file "order/dod-dal-ord")
   (:file "order/nst-dal-Order")
   (:file "order/nst-dal-OrderItem")
   (:file "order/nst-dal-ordh")     ; adhara island entity + boundary models (reuses dod-order).
   (:file "order/nst-dal-orditm")   ; the line entity + boundary models (reuses dod-order-items).
   (:file "order/nst-dal-vordh")    ; the VENDOR row entity + boundary models (S9). Declares its OWN view class over all 60 columns; the legacy dod-vendor-orders stays untouched.
   (:file "order/dod-bl-odt")
   (:file "order/dod-bl-ord")
   (:file "order/nst-bl-Order")
   (:file "order/nst-bl-OrderItem")
   (:file "order/nst-bl-ordh")      ; Tier-1 प्रत्यय for nst-ordh (?exists + make).
   (:file "order/nst-bl-orditm")   ; Tier-1 प्रत्यय for nst-orditm (the six verbs + the parent proof + the header's लोप helper). AFTER nst-bl-ordh: uses its selector and its status/sort/page helpers.
   (:file "order/nst-bl-vordh")    ; Tier-1 प्रत्यय for the VENDOR ORDER (S10). AFTER nst-bl-ordh, whose shared helpers it reuses rather than copies (sort whitelist, page cap, status string, control-key consumption, If-Match, JSON conventions).
   ;; Tier-2 action routes + Ring-4 bindings for the order: the customer's five header endpoints and
   ;; the two line endpoints. ordhapi FIRST — itemapi reuses its param readers, its sort/page guards
   ;; and its ordnum→row-id resolver. Each binding sits in the file that registers its verb, AFTER
   ;; that registration: register-api-route refuses a binding whose action route is not yet
   ;; registered, at LOAD time, and the refusal aborts the load of the file it is in.
   ;; ⚠ These reach select-product-by-id / get-gstvalues-for-product (Products, below),
   ;; select-vendor-by-id-in-tenant (Vendor, below) and the Belnap sentinel ferry
   ;; (warehouse/nst-bl-whsapi, below) at RUN time only.
   (:file "order/nst-bl-ordhapi")
   (:file "order/nst-bl-orditmapi")
   (:file "order/nst-bl-vordhapi")  ; the VENDOR channel's three routes + bindings (S11). LAST of the order api files: it calls nst-bl-vordh's verbs and nst-bl-ordh's shared helpers.
   (:file "order/dod-ui-odt")
   (:file "order/dod-ui-ord")
   (:file "order/nst-ui-Order")
   (:file "order/nst-ui-OrderItem")

 ;; Payment Gateway
   (:file "paymentgateway/dod-dal-pay")
   (:file "paymentgateway/dod-bl-pay")
   (:file "paymentgateway/dod-ui-pay")
   
   ;; Products
   (:file "products/dod-dal-gst")
   (:file "products/dod-dal-prd")
   (:file "products/dod-bl-gst")
   (:file "products/dod-bl-prd")
   (:file "products/dod-ui-gst")
   (:file "products/dod-ui-prd")
   (:file "products/nst-bl-prdpricing") ; Tier-1 प्रत्यय for nst-prd-pricing (needs dod-dal-prd + dod-bl-prd + adhara).
   (:file "products/nst-bl-prdapi")   ; Route-action verbs + action routes for nst-prd (needs conflodis2 + dod-bl-prd). AFTER prdpricing: route-product-update-pricing calls set-product-pricing and signals prdpricing-validation-error.
   
   ;; Shipping
   (:file "shipping/dod-dal-osh")
   (:file "shipping/dod-bl-osh")
   (:file "shipping/dod-ui-osh")
   
   ;; Stock
   (:file "stock/dod-dal-stk")
   
   ;; Subscription
   (:file "subscription/dod-dal-opf")
   (:file "subscription/dod-bl-opf")
   (:file "subscription/dod-ui-opf")
   
 ;; Sysuser
   (:file "sysuser/dod-dal-sys")
   (:file "sysuser/dod-dal-usr")
   (:file "sysuser/dod-bl-cad")
   (:file "sysuser/dod-bl-usr")
   (:file "sysuser/dod-ui-cad")
   (:file "sysuser/dod-ui-sys")
   (:file "sysuser/dod-ui-usr")
   
   ;; UPI
   (:file "upi/dod-dal-upi")
   (:file "upi/dod-bl-upi")
   (:file "upi/dod-ui-upi")
   
   ;; Vendor
   (:file "vendor/dod-dal-vas")
   (:file "vendor/dod-dal-vad")
   (:file "vendor/dod-dal-ven")
   (:file "vendor/dod-dal-vpm")
   (:file "vendor/nst-dal-vnd")   ; nst-vnd domain class (needs adhara, loaded earlier).
   (:file "vendor/nst-dal-vndvpm"); nst-vnd-vpm domain class + boundary models (needs adhara).
   (:file "vendor/nst-dal-vndshp"); nst-vnd-shp domain class + boundary models (needs adhara).
   (:file "vendor/dod-bl-vas")
   (:file "vendor/dod-bl-vad")
   (:file "vendor/dod-bl-ven")
   (:file "vendor/nst-bl-vnd")    ; Tier-1 प्रत्यय for nst-vnd (needs dod-dal-ven + adhara).
   (:file "vendor/nst-bl-vndapi") ; Route-action verbs + action routes + API bindings for nst-vnd (needs conflodis2 + apidefs2 + nst-bl-vnd).
   (:file "vendor/nst-bl-vndvpm"); Tier-1 प्रत्यय for nst-vnd-vpm (needs dod-dal-vpm + nst-bl-vnd + adhara).
   (:file "vendor/nst-bl-vndvpmapi"); Action routes + API bindings for nst-vnd-vpm (needs conflodis2 + apidefs2 + nst-bl-vndvpm).
   (:file "vendor/nst-bl-vndshp"); Tier-1 प्रत्यय for nst-vnd-shp (needs dod-dal-osh + nst-bl-vnd + adhara).
   (:file "vendor/nst-bl-vndshpapi"); Action routes + API bindings for nst-vnd-shp (needs conflodis2 + apidefs2 + nst-bl-vndshp).
   (:file "vendor/dod-bl-vpm")
   (:file "vendor/dod-ui-vad")
   (:file "vendor/dod-ui-ven")
   
   ;; Warehouse
   (:file "warehouse/nst-dal-warehouse")
   (:file "warehouse/nst-bl-warehouse")
   (:file "warehouse/nst-bl-whsapi")   ; Route-action verbs + action routes for nst-whs (needs conflodis2 + nst-bl-warehouse).
   (:file "warehouse/nst-ui-warehouse")
   
   ;; Web Push Notification
   (:file "webpushnotify/dod-dal-push")
   (:file "webpushnotify/dod-bl-push")
   (:file "webpushnotify/dod-ui-push")
   
   ;; Misc
   (:file "dod-sto-zip")

   ;; Server lifecycle (core). LAST on purpose: start-nst-server registers one effect per
   ;; subsystem, so every loader it calls (dod-ini-sys, dod-bl-sys, dod-dal-sys, pincodes,
   ;; otp) and every init-* it boots (customer, vendor, shipping, warehouse) must already
   ;; be loaded. Wraps start-das/stop-das in core/dod-ini-sys; not yet the live entry point.
   (:file "core/nst-server-context")))

