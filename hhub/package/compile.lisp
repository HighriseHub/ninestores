;;; compile.lisp
;;;
;;; Copyright (c) 2027 Nine Stores. All rights reserved.
;;;
;;; Distributed under the MIT License. See LICENSE file in the project root.

(in-package :cl-user)

;;;; Enhanced Nine Stores Compilation System with Production Hardening
;;;; Features: Logging, Error Tracking, Compile Modes, Clean Target, Summary Reports

  ;;; Configuration
  (defparameter *hhub-root* "/home/ubuntu/ninestores/hhub/"
    "Root directory for Nine Stores project")
  
  (defparameter *hhub-log-dir* (concatenate 'string *hhub-root* "logs/")
    "Directory for compilation logs")
  
  (defparameter *compilation-mode* :production
    "Current compilation mode: :debug or :production")
  
  ;;; Compilation Statistics
  (defstruct compilation-stats
    (start-time 0)
    (end-time 0)
    (total-files 0)
    (compiled 0)
    (skipped 0)
    (failed 0)
    (warnings 0)
    (notes 0)
    (style-warnings 0)
    (failed-files nil)
    (warning-details nil))

  (defvar *last-compilation-stats* nil
    "Statistics struct from the most recent compile-hhub-files run.
     compile-hhub-files deliberately returns zero values so interactive
     callers (SLIME) do not print a raw #S(COMPILATION-STATS ...) on the
     console; inspect the last run here instead.")
  
  ;;; Optimization Settings
  (defun get-optimization-settings (mode)
    "Return optimization settings based on compilation mode"
    (ecase mode
      (:debug
       '(optimize (speed 0) (safety 3) (debug 3) (space 0)))
      (:production
       '(optimize (speed 3) (safety 1) (debug 1) (space 0)))))
  
  ;;; Logging Utilities
  (defun ensure-log-directory ()
    "Ensure log directory exists"
    (ensure-directories-exist *hhub-log-dir*))
  
  (defun get-log-filepath ()
    "Generate timestamped log file path"
    (ensure-log-directory)
    (multiple-value-bind (sec min hour date month year)
        (get-decoded-time)
      (format nil "~Acompilation-~4,'0D~2,'0D~2,'0D-~2,'0D~2,'0D~2,'0D.log"
              *hhub-log-dir* year month date hour min sec)))
  
  (defvar *log-stream* nil
    "Current log file stream")
  
  (defun log-message (level message &rest args)
    "Log message to both console and log file"
    (let ((formatted-msg (apply #'format nil message args))
          (timestamp (multiple-value-bind (sec min hour date month year)
                         (get-decoded-time)
                       (format nil "~4,'0D-~2,'0D-~2,'0D ~2,'0D:~2,'0D:~2,'0D"
                               year month date hour min sec))))
      (let ((log-line (format nil "[~A] [~A] ~A" timestamp level formatted-msg)))
        ;; Print to console
        (format t "~A~%" log-line)
        ;; Write to log file
        (when *log-stream*
          (format *log-stream* "~A~%" log-line)
          (force-output *log-stream*)))))
  
  ;;; Warning and Note Capture
  (defvar *captured-warnings* nil
    "List to capture compilation warnings and notes")
  
  (defun compiler-note-handler (condition)
    "Custom handler to capture compiler notes (optimization hints)"
    (let ((note-text (format nil "~A" condition)))
      (push (list :note note-text) *captured-warnings*)
      (log-message "NOTE" "~A" note-text))
    ;; Don't muffle - let it continue normally
    nil)
  
  (defun style-warning-handler (condition)
    "Custom handler to capture style warnings"
    (let ((warning-text (format nil "~A" condition)))
      (push (list :style-warning warning-text) *captured-warnings*)
      (log-message "STYLE-WARNING" "~A" warning-text))
    ;; Don't muffle - let SLIME/interactive compilation see it
    nil)
  
  (defun warning-handler (condition)
    "Custom handler to capture regular warnings"
    (let ((warning-text (format nil "~A" condition)))
      (push (list :warning warning-text) *captured-warnings*)
      (log-message "WARNING" "~A" warning-text))
    ;; Don't muffle - let SLIME/interactive compilation see it
    nil)
  
  ;;; File List Definition
  (defun get-hhub-file-list ()
    "Return the ordered list of files to compile"
    (list 
     "package/packages.lisp"
     ;; Files must be compiled in this order dal, bl, ui, other. 
     ;; Core Data Access Layer
     "core/dod-dal-pas.lisp"
     "core/dod-dal-pol.lisp"
     "core/dod-dal-rol.lisp"
     "core/dod-dal-bo.lisp"
     
     ;; Core Business Layer
     "core/dod-bl-err.lisp"
     "core/dod-bl-sys.lisp"
     "core/dod-bl-bo.lisp"
     "core/dod-bl-rol.lisp"
     "core/dod-bl-pas.lisp"
     "core/dod-bl-utl.lisp"
     ;; dod-ini-sys holds the globals every later file reads (including the generated
     ;; symbol DAG), so it compiles/loads as early as it can: right after dod-bl-utl,
     ;; whose ENCRYPT it calls at load time while building *SITEPASS*.
     "core/dod-ini-sys.lisp"
     "core/dod-bl-pol.lisp"
     "core/hhublazy.lisp"
     "core/memoize.lisp"
     "core/dtrace.lisp"
     "core/extkeys.lisp"
     "core/nst-bl-act.lisp" ;; Actor Model Implementation
     "core/nst-bl-otp.lisp"
     ;; The migration FRAMEWORK: *migrations*, apply-migrations, the seed helpers.
     ;; LOADING IT RUNS NOTHING (every top-level form is in-package/defparameter/defun), and the
     ;; migration BODIES stay out of both this list and nstores.asd — installation/upgrades/*.lisp,
     ;; loaded only inside apply-migrations by load-upgrade-files. Being absent here was what let the
     ;; image's registry go stale while the functions on disk stayed current (trap 10), so a newly
     ;; registered version was never queued, never refused and never reported.
     "core/nst-sch-mig.lisp"
     "core/nst-mult-logic.lisp"
     "core/nst-bl-beltrusys.lisp" ;; Belnap 4 valued truth system; Syatvad in Jainism. 
     "core/nst-bl-conflodis.lisp" ;; Context Flow Dispatcher.
     "core/hhub-bl-ent.lisp"
     "core/nst-bl-funloodat.lisp" ;; Function lookup data. 
     "core/nst-ui-prosymloo.lisp" ;; Project symbol lookup. 
     "core/nst-bl-ollama.lisp" ;; Ollama LLM and its associated models to generate response. 
     "core/nst-dal-pincodes.lisp" 
     "core/nst-bl-pincodes.lisp" ;; All India pincodes
     "core/nst-bl-adhara.lisp"
     "core/nst-bl-conflodis2.lisp" ;; Ring-2/3 route-action dispatcher. AFTER adhara: it uses domain-ctx/make-domain-ctx, request->dispatch, domain->response.
     "core/nst-bl-apidefs2.lisp" ;; Ring-4 JSON API boundary over the action routes (one /api/v1 dispatcher + register-api-route).
     ;; Core UI Layer
     "core/dod-ui-site.lisp"
     "core/dod-ui-attr.lisp"
     "core/dod-ui-utl.lisp"
     "core/dod-ui-pol.lisp"
     "core/dod-ui-rol.lisp"
     
     ;; Orders Data Access Layer
     "order/dod-dal-odt.lisp"
     "order/dod-dal-otk.lisp"
     "order/dod-dal-ord.lisp"
     "order/nst-dal-Order.lisp"
     "order/nst-dal-OrderItem.lisp"
     ;; The adhara island entities (orders batch). AFTER the two files above, because
     ;; they reuse those ORM view classes rather than declaring new ones (D7).
     "order/nst-dal-ordh.lisp"
     "order/nst-dal-orditm.lisp"
     ;; The VENDOR channel's island (S9). Unlike the two above it DECLARES ITS OWN view class
     ;; over all 60 DOD_VENDOR_ORDERS columns (the legacy dod-vendor-orders covers 26), so it
     ;; does not depend on order/dod-dal-ord.lisp — but it sits here with its siblings.
     "order/nst-dal-vordh.lisp"
     
     ;; Orders Business Layer
     "order/dod-bl-odt.lisp"
     "order/dod-bl-ord.lisp"
     "order/nst-bl-Order.lisp"
     "order/nst-bl-OrderItem.lisp"
     ;; Orders UI Layer. 
     "order/dod-ui-ord.lisp"
     "order/dod-ui-odt.lisp"
     "order/nst-ui-Order.lisp"
     "order/nst-ui-OrderItem.lisp"
     
     ;; Subscription
     "subscription/dod-dal-opf.lisp"
     "subscription/dod-bl-opf.lisp"
     "subscription/dod-ui-opf.lisp"
     
     ;; Account
     "account/dod-dal-cmp.lisp"
     "account/dod-bl-cmp.lisp"
     "account/dod-ui-cmp.lisp"
     
     ;; Customer
     "customer/nst-dal-Customer.lisp"
     "customer/nst-bl-Customer.lisp"
     "customer/nst-bl-cusadmapi.lisp"
     ;;
     ;; ⚠ THE TWO ORDER-ADHARA FILES ARE HERE, NOT IN THE ORDER BLOCK ABOVE, AND THE REASON IS
     ;; MEASURED (S7): nst-bl-ordh.lisp calls nst-select-customer-by-id (the document prefix is
     ;; the CUSTOMER's), which is defined in nst-bl-Customer.lisp — so compiling the order
     ;; files in the Orders section emitted an undefined-function STYLE-WARNING that a cold
     ;; build would carry forever, and S7's acceptance criterion is that the mutually-referencing
     ;; header/line pair costs AT MOST ONE expected warning (the header's call to the line file's
     ;; लोप helper, resolved at run time). This also makes the driver's order agree with
     ;; nstores.asd, which has always listed the customer files first.
     ;; Tier-1 प्रत्यय for the order header (orders batch): ?exists + make, the copy
     ;; ferries, and the tenant-scoped select helpers. Needs core/nst-bl-adhara,
     ;; core/nst-mult-logic, order/nst-dal-Order (the ORM class it reuses) and
     ;; order/nst-dal-ordh (the entity), all earlier in this list.
     "order/nst-bl-ordh.lisp"
     ;; Tier-1 प्रत्यय for the ORDER LINE (S7): the six verbs, the parent proof every one of
     ;; them runs, and the लोप helper the header's delete! calls. AFTER nst-bl-ordh.lisp,
     ;; whose selector and status/whitelist helpers it uses — and the mutual reference back
     ;; (the header's delete! calls this file's helper) is resolved at run time, which is the
     ;; one expected undefined-function style-warning in the build.
     "order/nst-bl-orditm.lisp"
     ;; Tier-1 प्रत्यय for the VENDOR ORDER (S10): the six verbs over nst-vordh, the copy ferries and
     ;; the vendor-scoped selectors. AFTER nst-bl-ordh.lisp, and that is a real dependency rather
     ;; than tidiness — it REUSES the header's shared helpers (nst-ordh-sort-column with its own
     ;; whitelist, nst-ordh-page-limit, nst-ordh-status-string, nst-ordh-internal-channel-p,
     ;; nst-ordh-consume-control-key, nst-order-header-if-match-refusal, nst-ordh-json-flag/-date)
     ;; rather than growing second copies that could disagree with them.
     "order/nst-bl-vordh.lisp"
     ;; THE TWO ORDER API FILES FOLLOW, AND THEY BELONG TO THIS BLOCK FOR THE REASON THE COMMENT
     ;; ABOVE GIVES (S7): they are Tier-2 routes onto the verbs in nst-bl-ordh/nst-bl-orditm, which
     ;; this list places here, so keeping the four order files adjacent keeps ONE rationale in one
     ;; place. ordhapi comes FIRST because orditmapi reuses its param readers, its sort/page guards
     ;; and its ordnum→row-id resolver; itemapi registers route-orditm-* and then binds its two
     ;; paths, and that ORDER INSIDE THE FILE is a load-order requirement rather than tidiness
     ;; (register-api-route refuses a binding whose action route is not registered yet — see the
     ;; note at the end of nst-bl-ordhapi.lisp SECTION 6).
     ;; ⚠ EXPECTED cross-file style warning: these two call select-product-by-id and
     ;; get-gstvalues-for-product, which live in the Products block BELOW this one in both lists, and
     ;; select-vendor-by-id-in-tenant, which lives in the Vendor block — resolved at load time, the
     ;; same way the header's call to the item file's लोप helper is.
     "order/nst-bl-ordhapi.lisp"
     "order/nst-bl-orditmapi.lisp"
     ;; S11: the VENDOR channel's three routes and their bindings. LAST of the order api files because
     ;; it binds the vendor paths and calls both nst-bl-vordh (its verbs) and nst-bl-ordh (the shared
     ;; param/sort/page/If-Match helpers it reuses instead of copying).
     "order/nst-bl-vordhapi.lisp"
     
     "customer/dod-ui-cus.lisp"
     "customer/nst-ui-Customer.lisp"
     "customer/nst-ui-cuswall.lisp"
     "customer/nst-ui-prodetpag.lisp"
     "customer/nst-bl-custapi.lisp"
     
     ;; Products
     "products/dod-dal-prd.lisp"
     "products/dod-bl-prd.lisp"
     "products/dod-ui-prd.lisp"
     "products/dod-dal-gst.lisp"
     "products/dod-bl-gst.lisp"
     "products/dod-ui-gst.lisp"
     "products/nst-bl-prodapi.lisp"
     "products/nst-bl-prdpricing.lisp" ;; Tier-1 प्रत्यय for nst-prd-pricing (needs dod-dal-prd + dod-bl-prd + adhara).
     "products/nst-bl-prdapi.lisp"     ;; Route-action verbs + action routes for nst-prd (needs conflodis2 + dod-bl-prd). AFTER prdpricing: route-product-update-pricing calls set-product-pricing and signals prdpricing-validation-error.
     
     ;; Sysuser
     "sysuser/dod-dal-usr.lisp"
     "sysuser/dod-dal-sys.lisp"
     "sysuser/dod-bl-usr.lisp"
     "sysuser/dod-bl-cad.lisp"
     "sysuser/dod-ui-cad.lisp"
     "sysuser/dod-ui-sys.lisp"
     "sysuser/dod-ui-usr.lisp"
     
     ;; Payment Gateway
     "paymentgateway/dod-dal-pay.lisp"
     "paymentgateway/dod-bl-pay.lisp"
     "paymentgateway/dod-ui-pay.lisp"
     
     ;; Upi
     "upi/dod-dal-upi.lisp"
     "upi/dod-bl-upi.lisp"
     "upi/dod-ui-upi.lisp"
     
     ;; Vendor
     "vendor/dod-dal-vas.lisp"
     "vendor/dod-dal-vad.lisp"
     "vendor/dod-dal-ven.lisp"
     "vendor/nst-dal-vnd.lisp"     ;; nst-vnd domain class (needs adhara, loaded earlier).
     "vendor/nst-dal-vndvpm.lisp"  ;; nst-vnd-vpm domain class + boundary models (needs adhara).
     "vendor/nst-dal-vndshp.lisp"  ;; nst-vnd-shp domain class + boundary models (needs adhara).
     "vendor/dod-bl-vad.lisp"
     "vendor/dod-bl-ven.lisp"
     "vendor/nst-bl-vnd.lisp"      ;; Tier-1 प्रत्यय for nst-vnd (needs dod-dal-ven + adhara).
     "vendor/nst-bl-vndapi.lisp"   ;; Route-action verbs + action routes + API bindings for nst-vnd.
     "vendor/dod-bl-vas.lisp"
     "vendor/dod-ui-vad.lisp"
     "vendor/dod-ui-ven.lisp"
     "vendor/dod-dal-vpm.lisp"
     "vendor/dod-bl-vpm.lisp"
     "vendor/nst-bl-vndvpm.lisp"   ;; Tier-1 प्रत्यय for nst-vnd-vpm (needs dod-dal-vpm + nst-bl-vnd).
     "vendor/nst-bl-vndvpmapi.lisp";; Action routes + API bindings for nst-vnd-vpm.
     "vendor/nst-bl-vndshp.lisp"   ;; Tier-1 प्रत्यय for nst-vnd-shp (needs dod-dal-osh + nst-bl-vnd).
     "vendor/nst-bl-vndshpapi.lisp";; Action routes + API bindings for nst-vnd-shp.
     
     ;; Webpushnotify
     "webpushnotify/dod-dal-push.lisp"
     "webpushnotify/dod-bl-push.lisp"
     "webpushnotify/dod-ui-push.lisp"
     
     ;; email
     "email/templates/registration.lisp"
     
     ;; Shipping
     "shipping/dod-dal-osh.lisp"
     "shipping/dod-bl-osh.lisp"
     "shipping/dod-ui-osh.lisp"
     
     ;; Warehouse
     "warehouse/nst-dal-warehouse.lisp"
     "warehouse/nst-bl-warehouse.lisp"
     "warehouse/nst-bl-whsapi.lisp" ;; Route-action verbs + action routes for nst-whs (needs conflodis2 + nst-bl-warehouse).
     "warehouse/nst-ui-warehouse.lisp"
     
     ;; Invoices
     "invoice/templates/invoicesettings.lisp"
     "invoice/nst-dal-ihd.lisp"
     "invoice/nst-bl-ihd.lisp"
     "invoice/nst-ui-ihd.lisp"
     "invoice/nst-dal-itm.lisp"
     "invoice/nst-bl-itm.lisp"
     "invoice/nst-ui-itm.lisp"
     "invoice/nst-bl-gstr1.lisp"
     "invoice/nst-bl-invapi.lisp"
     ;; NST grammar invoice files (2026-09-25). These are listed in nstores.asd too, and
     ;; BOTH lists must stay in sync — this one is hand-maintained, so a new file added
     ;; only to the asd is compiled by ASDF (and therefore by the running server) while
     ;; compile-production silently skips it. Order is the asd's order: the DAL classes
     ;; first, then a BL file for each entity, then the Tier-2/Tier-3 files. nst-bl-invh
     ;; precedes nst-bl-invitm because the two reference each other (the header's delete!
     ;; soft-deletes the lines) and that order leaves one undefined-function style
     ;; warning instead of several; nst-bl-invhapi precedes nst-bl-invitmapi for the
     ;; inv-* param readers it holds.
     "invoice/nst-dal-invh.lisp"
     "invoice/nst-dal-invitm.lisp"
     "invoice/nst-bl-invh.lisp"
     "invoice/nst-bl-invitm.lisp"
     "invoice/nst-bl-invhapi.lisp"
     "invoice/nst-bl-invitmapi.lisp"
     ;; CUSTOMER INWARD INVOICE REGISTER (nst-cinv) — DAL → BL → UI → API, API last
     ;; (register-api-route needs its action route registered first), placed after the
     ;; NST invoice files whose helpers it reuses. Keep in sync with nstores.asd.
     "invoice/nst-dal-cusinv.lisp"
     "invoice/nst-bl-cusinv.lisp"
     "invoice/nst-ui-cusinv.lisp"
     "invoice/nst-bl-cusinvapi.lisp"
     
     ;; Server lifecycle (core). Deliberately LAST of the production files: 
     ;; start-nst-server registers one effect per subsystem, so every loader it calls 
     ;; (dod-ini-sys, dod-bl-sys, dod-dal-sys, pincodes, otp) and every init-* it boots 
     ;; (customer, vendor, shipping, warehouse) must already be compiled and loaded.
     "core/nst-server-context.lisp"
     
     ;; UNIT TESTS
     "test/hhub-tst-upi.lisp"
     "test/hhub-tst-cus.lisp"
     "test/hhub-tst-webpush.lisp"
     "test/hhub-tst-sms.lisp"
     "test/nst-tst-warehouse.lisp"
     "test/hhub-tst-vpm.lisp"
     "test/nst-tst-mult-logic.lisp"))
  
  ;;; Core Compilation Functions
  (defun compile-single-file (file stats &optional optimize-code)
    "Compile a single file with error and warning handling"
    (let* ((fullpath (concatenate 'string *hhub-root* file))
           (fasl-path (compile-file-pathname fullpath))
           (*captured-warnings* nil))
      
      ;; Incremental: don't RECOMPILE when the fasl is newer than its source.
      ;; clean-and-compile deletes every fasl first, so it always rebuilds.
      ;;
      ;; 🚨 BUT STILL LOAD IT. This branch used to return without loading, which
      ;; made "skipped" mean "not compiled AND NOT LOADED" -- so a run could leave the
      ;; image running an older definition of a file it had just called "up to date".
      ;; That is not hypothetical: it produced
      ;;
      ;;     Unknown &KEY argument: :RESPONSE-FORMAT
      ;;       (REGISTER-API-ROUTE ... :RESPONSE-FORMAT :CSV ...)
      ;;
      ;; when nst-bl-prdapi.fasl was loaded into an image whose register-api-route
      ;; still came from the previous version of nst-bl-apidefs2 -- whose own fasl was
      ;; NEWER THAN ITS SOURCE and therefore skipped, and therefore never loaded.
      ;;
      ;; The fix is one word of intent: the compilation is what "up to date" applies
      ;; to, not the loading. A skip now loads the existing fasl, so the image always
      ;; ends the run consistent with the tree, which is the property the whole
      ;; incremental optimisation has to preserve to be worth having.
      (when (and (probe-file fasl-path)
                 (probe-file fullpath)
                 (> (file-write-date fasl-path) (file-write-date fullpath)))
        (log-message "INFO" "Up to date, loading without recompiling: ~A" file)
        (load fasl-path)
        (incf (compilation-stats-skipped stats))
        (return-from compile-single-file t))
      
      (log-message "INFO" "Processing: ~A" file)
      
      ;; Delete old .fasl
      (when (probe-file fasl-path)
        (log-message "DEBUG" "Deleting old .fasl: ~A" fasl-path)
        (delete-file fasl-path))
      
      ;; Compile with error handling and warning capture
      (handler-case
          (handler-bind ((warning #'warning-handler)
                         #+sbcl (sb-ext:compiler-note #'compiler-note-handler)
                         #+sbcl (style-warning #'style-warning-handler))
            (let ((start-time (get-internal-real-time)))
              
              (log-message "INFO" "Compiling: ~A" fullpath)
              
              ;; Only apply optimization if explicitly requested
              ;; Note: proclaim is global, so this affects the session
              ;; Use with caution in interactive environments
              (when optimize-code
                (proclaim (get-optimization-settings *compilation-mode*)))
              
              (compile-file fullpath)
              
              (let ((compile-time (/ (- (get-internal-real-time) start-time)
                                    internal-time-units-per-second)))
                (log-message "INFO" "Compiled in ~,2F seconds" compile-time))
              
              ;; Load the compiled file
              (log-message "INFO" "Loading: ~A" fasl-path)
              (load fasl-path)
              
              (incf (compilation-stats-compiled stats))
              
              ;; Track warnings and notes by type
              (when *captured-warnings*
                (let ((note-count 0)
                      (style-warning-count 0)
                      (warning-count 0))
                  (dolist (msg *captured-warnings*)
                    (case (first msg)
                      (:note (incf note-count))
                      (:style-warning (incf style-warning-count))
                      (:warning (incf warning-count))))
                  (incf (compilation-stats-notes stats) note-count)
                  (incf (compilation-stats-style-warnings stats) style-warning-count)
                  (incf (compilation-stats-warnings stats) warning-count)
                  (push (cons file *captured-warnings*) 
                        (compilation-stats-warning-details stats))))))
        
        (error (e)
          (incf (compilation-stats-failed stats))
          (push file (compilation-stats-failed-files stats))
          (log-message "ERROR" "COMPILATION FAILED for ~A: ~A" file e)
          nil))))
  
  ;;; Main Compilation Function
  (defun compile-hhub-files (&key (mode :production) (clean nil) (optimize-code nil))
    "Compile all Nine Stores files with comprehensive logging and error tracking
     
     Arguments:
       :mode - :debug or :production (default :production)
       :clean - if T, clean all FASL files before compiling
       :optimize-code - if T, apply optimization settings (default nil to preserve SLIME compatibility)"
    
    (setf *compilation-mode* mode)
    (let* ((log-file (get-log-filepath))
           (stats (make-compilation-stats
                   :start-time (get-internal-real-time)
                   :total-files (length (get-hhub-file-list)))))
      
      (unwind-protect
           (progn
             ;; Open log file
             (setf *log-stream* (open log-file 
                                     :direction :output
                                     :if-exists :supersede
                                     :if-does-not-exist :create))
             
             (log-message "INFO" "========================================")
             (log-message "INFO" "Nine Stores Compilation Started")
             (log-message "INFO" "Mode: ~A" mode)
             (when optimize-code
               (log-message "WARNING" "Custom optimization enabled - affects entire Lisp session")
               (log-message "INFO" "Optimization: ~A" (get-optimization-settings mode)))
             (log-message "INFO" "Log File: ~A" log-file)
             (log-message "INFO" "========================================")
             
             ;; Clean if requested
             (when clean
               (log-message "INFO" "Cleaning FASL files...")
               (clean-hhub-fasl-files))
             
             ;; Compile all files
             (dolist (file (get-hhub-file-list))
               (compile-single-file file stats optimize-code))
             
             (setf (compilation-stats-end-time stats) (get-internal-real-time))
             
             ;; Print summary
             (print-compilation-summary stats log-file))
        
        ;; Cleanup: close log file
        (when *log-stream*
          (close *log-stream*)
          (setf *log-stream* nil)))
      
      ;; Publish the stats, then return ZERO values: the REPL prints the
      ;; primary value, so returning the struct would echo a raw
      ;; #S(COMPILATION-STATS ...) onto the console. Inspect the run via
      ;; *last-compilation-stats* instead.
      (setf *last-compilation-stats* stats)
      (values)))
  
  ;;; Summary Report
  (defun print-compilation-summary (stats log-file)
    "Print comprehensive compilation summary"
    (let* ((duration (/ (- (compilation-stats-end-time stats)
                          (compilation-stats-start-time stats))
                       internal-time-units-per-second))
           (success-rate (* 100 (/ (compilation-stats-compiled stats)
                                  (float (compilation-stats-total-files stats))))))
      
      (log-message "INFO" "========================================")
      (log-message "INFO" "COMPILATION SUMMARY")
      (log-message "INFO" "========================================")
      (log-message "INFO" "Total Files:       ~D" (compilation-stats-total-files stats))
      (log-message "INFO" "Compiled:          ~D" (compilation-stats-compiled stats))
      (log-message "INFO" "Failed:            ~D" (compilation-stats-failed stats))
      (log-message "INFO" "Warnings:          ~D" (compilation-stats-warnings stats))
      (log-message "INFO" "Style Warnings:    ~D" (compilation-stats-style-warnings stats))
      (log-message "INFO" "Compiler Notes:    ~D" (compilation-stats-notes stats))
      (log-message "INFO" "Duration:          ~,2F seconds" duration)
      (log-message "INFO" "Success Rate:      ~,1F%" success-rate)
      (log-message "INFO" "========================================")
      
      ;; List failed files
      (when (compilation-stats-failed-files stats)
        (log-message "ERROR" "FAILED FILES:")
        (dolist (file (reverse (compilation-stats-failed-files stats)))
          (log-message "ERROR" "  - ~A" file)))
      
      ;; Summary of warnings
      (when (compilation-stats-warning-details stats)
        (log-message "INFO" "")
        (log-message "INFO" "FILES WITH ISSUES: ~D" 
                    (length (compilation-stats-warning-details stats)))
        (dolist (item (reverse (compilation-stats-warning-details stats)))
          (let ((file (car item))
                (messages (cdr item))
                (note-count 0)
                (style-count 0)
                (warn-count 0))
            (dolist (msg messages)
              (case (first msg)
                (:note (incf note-count))
                (:style-warning (incf style-count))
                (:warning (incf warn-count))))
            (log-message "INFO" "  ~A" file)
            (when (> warn-count 0)
              (log-message "INFO" "    - ~D warning~:P" warn-count))
            (when (> style-count 0)
              (log-message "INFO" "    - ~D style warning~:P" style-count))
            (when (> note-count 0)
              (log-message "INFO" "    - ~D compiler note~:P" note-count)))))
      
      (log-message "INFO" "")
      (log-message "INFO" "Full log available at: ~A" log-file)
      (log-message "INFO" "========================================")))
  
  ;;; Clean Target
  (defun clean-hhub-fasl-files ()
    "Delete all compiled FASL files"
    (let ((deleted-count 0)
          (failed-count 0))
      
      (log-message "INFO" "Starting FASL cleanup...")
      
      (dolist (file (get-hhub-file-list))
        (let* ((fullpath (concatenate 'string *hhub-root* file))
               (fasl-path (compile-file-pathname fullpath)))
          
          (when (probe-file fasl-path)
            (handler-case
                (progn
                  (delete-file fasl-path)
                  (incf deleted-count)
                  (log-message "DEBUG" "Deleted: ~A" fasl-path))
              (error (e)
                (incf failed-count)
                (log-message "ERROR" "Failed to delete ~A: ~A" fasl-path e))))))
      
      (log-message "INFO" "Cleanup complete: ~D deleted, ~D failed" 
                  deleted-count failed-count)
      (values deleted-count failed-count)))
  
  ;;; Convenience Functions
  (defun compile-debug (&optional (optimize nil))
    "Compile in debug mode with full safety checks
     Set optimize to T to apply debug optimization settings"
    (compile-hhub-files :mode :debug :optimize-code optimize))
  
  (defun compile-production (&optional (optimize nil))
    "Compile in production mode
     Set optimize to T to apply production optimization settings"
    (compile-hhub-files :mode :production :optimize-code optimize))
  
  (defun clean-and-compile (&key (mode :production) (optimize nil))
    "Clean all FASL files and recompile everything"
    (compile-hhub-files :mode mode :clean t :optimize-code optimize))
  
;;;; Usage Examples:
;;;;
;;;; RECOMMENDED - Safe for SLIME (no optimization changes):
;;;;   (compile-production)
;;;;   (compile-debug)
;;;;   (clean-and-compile)
;;;;
;;;; FOR BATCH BUILDS ONLY - Not in SLIME (pollutes session):
;;;;   (compile-production t)
;;;;   (compile-hhub-files :mode :production :optimize-code t)
;;;;
;;;;   Why? Because proclaim is GLOBAL in Common Lisp and cannot
;;;;   be undone. It will affect all subsequent compilations in
;;;;   your SLIME session.
;;;;

;;;; BEST PRACTICE:
;;;; - Use (compile-production) in SLIME for development
;;;; - Use batch script with :optimize-code t for deployment builds
;;;; - Never use :optimize-code t in interactive SLIME sessions


  
