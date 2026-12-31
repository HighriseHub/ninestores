;;; nst-dal-CustomerUserActivity.lisp
;;;
;;; Copyright (c) 2027 Nine Stores. All rights reserved.
;;;
;;; Distributed under the MIT License. See LICENSE file in the project root.

;; -*- mode: common-lisp; coding: utf-8 -*-
(in-package :nstores)


(defclass CustomerUserActivityAdapter (AdapterService)
  ())

(defclass CustomerUserActivityDBService (DBAdapterService)
  ())

(defclass CustomerUserActivityPresenter (PresenterService)
  ())

(defclass CustomerUserActivityService (BusinessService)
  ())
(defclass CustomerUserActivityHTMLView (HTMLView)
  ())

(defclass CustomerUserActivityViewModel (ViewModel)
  ((user-id
    :initarg :user-id
    :accessor user-id)
   (customer-id
    :initarg :customer-id
    :accessor customer-id)
   (activity-type
    :initarg :activity-type
    :accessor activity-type)
   (activity-description
    :initarg :activity-description
    :accessor activity-description)
   (reference-id
    :initarg :reference-id
    :accessor reference-id)
   (ip-address
    :initarg :ip-address
    :accessor ip-address)
   (user-agent
    :initarg :user-agent
    :accessor user-agent)
   (created-at
    :initarg :created-at
    :accessor created-at)
   (tenant-id
    :initarg :tenant-id
    :accessor tenant-id)
   (%9%
    :initarg :%9%
    :accessor %9%)
   (%10%
    :initarg :%10%
    :accessor %10%)
   (%11%
    :initarg :%11%
    :accessor %11%)
   (%12%
    :initarg :%12%
    :accessor %12%)
   (%13%
    :initarg :%13%
    :accessor %13%)
   (%14%
    :initarg :%14%
    :accessor %14%)
   (%15%
    :initarg :%15%
    :accessor %15%)
   (%16%
    :initarg :%16%
    :accessor %16%)
   (%17%
    :initarg :%17%
    :accessor %17%)
   (%18%
    :initarg :%18%
    :accessor %18%)
   (%19%
    :initarg :%19%
    :accessor %19%)
   (%20%
    :initarg :%20%
    :accessor %20%)
   (%21%
    :initarg :%21%
    :accessor %21%)
   (%22%
    :initarg :%22%
    :accessor %22%)
   (%23%
    :initarg :%23%
    :accessor %23%)
   (%24%
    :initarg :%24%
    :accessor %24%)
   (%25%
    :initarg :%25%
    :accessor %25%)
   (%26%
    :initarg :%26%
    :accessor %26%)
   (%27%
    :initarg :%27%
    :accessor %27%)
   (%28%
    :initarg :%28%
    :accessor %28%)
   (%29%
    :initarg :%29%
    :accessor %29%)
   (%30%
    :initarg :%30%
    :accessor %30%)
   (%31%
    :initarg :%31%
    :accessor %31%)
   (%32%
    :initarg :%32%
    :accessor %32%)
   (%33%
    :initarg :%33%
    :accessor %33%)
   (%34%
    :initarg :%34%
    :accessor %34%)
   (%35%
    :initarg :%35%
    :accessor %35%)
   (%36%
    :initarg :%36%
    :accessor %36%)
   (%37%
    :initarg :%37%
    :accessor %37%)

   (company
    :initarg :company
    :accessor company)))

(defclass CustomerUserActivityResponseModel (ResponseModel)
  ((user-id
    :initarg :user-id
    :accessor user-id)
   (customer-id
    :initarg :customer-id
    :accessor customer-id)
   (activity-type
    :initarg :activity-type
    :accessor activity-type)
   (activity-description
    :initarg :activity-description
    :accessor activity-description)
   (reference-id
    :initarg :reference-id
    :accessor reference-id)
   (ip-address
    :initarg :ip-address
    :accessor ip-address)
   (user-agent
    :initarg :user-agent
    :accessor user-agent)
   (created-at
    :initarg :created-at
    :accessor created-at)
   (tenant-id
    :initarg :tenant-id
    :accessor tenant-id)
   (%9%
    :initarg :%9%
    :accessor %9%)
   (%10%
    :initarg :%10%
    :accessor %10%)
   (%11%
    :initarg :%11%
    :accessor %11%)
   (%12%
    :initarg :%12%
    :accessor %12%)
   (%13%
    :initarg :%13%
    :accessor %13%)
   (%14%
    :initarg :%14%
    :accessor %14%)
   (%15%
    :initarg :%15%
    :accessor %15%)
   (%16%
    :initarg :%16%
    :accessor %16%)
   (%17%
    :initarg :%17%
    :accessor %17%)
   (%18%
    :initarg :%18%
    :accessor %18%)
   (%19%
    :initarg :%19%
    :accessor %19%)
   (%20%
    :initarg :%20%
    :accessor %20%)
   (%21%
    :initarg :%21%
    :accessor %21%)
   (%22%
    :initarg :%22%
    :accessor %22%)
   (%23%
    :initarg :%23%
    :accessor %23%)
   (%24%
    :initarg :%24%
    :accessor %24%)
   (%25%
    :initarg :%25%
    :accessor %25%)
   (%26%
    :initarg :%26%
    :accessor %26%)
   (%27%
    :initarg :%27%
    :accessor %27%)
   (%28%
    :initarg :%28%
    :accessor %28%)
   (%29%
    :initarg :%29%
    :accessor %29%)
   (%30%
    :initarg :%30%
    :accessor %30%)
   (%31%
    :initarg :%31%
    :accessor %31%)
   (%32%
    :initarg :%32%
    :accessor %32%)
   (%33%
    :initarg :%33%
    :accessor %33%)
   (%34%
    :initarg :%34%
    :accessor %34%)
   (%35%
    :initarg :%35%
    :accessor %35%)
   (%36%
    :initarg :%36%
    :accessor %36%)
   (%37%
    :initarg :%37%
    :accessor %37%)
  
   (company
    :initarg :company
    :accessor company)))
   

(defclass CustomerUserActivityRequestModel (RequestModel)
  ((user-id
    :initarg :user-id
    :accessor user-id)
   (customer-id
    :initarg :customer-id
    :accessor customer-id)
   (activity-type
    :initarg :activity-type
    :accessor activity-type)
   (activity-description
    :initarg :activity-description
    :accessor activity-description)
   (reference-id
    :initarg :reference-id
    :accessor reference-id)
   (ip-address
    :initarg :ip-address
    :accessor ip-address)
   (user-agent
    :initarg :user-agent
    :accessor user-agent)
   (created-at
    :initarg :created-at
    :accessor created-at)
   (tenant-id
    :initarg :tenant-id
    :accessor tenant-id)
   (%9%
    :initarg :%9%
    :accessor %9%)
   (%10%
    :initarg :%10%
    :accessor %10%)
   (%11%
    :initarg :%11%
    :accessor %11%)
   (%12%
    :initarg :%12%
    :accessor %12%)
   (%13%
    :initarg :%13%
    :accessor %13%)
   (%14%
    :initarg :%14%
    :accessor %14%)
   (%15%
    :initarg :%15%
    :accessor %15%)
   (%16%
    :initarg :%16%
    :accessor %16%)
   (%17%
    :initarg :%17%
    :accessor %17%)
   (%18%
    :initarg :%18%
    :accessor %18%)
   (%19%
    :initarg :%19%
    :accessor %19%)
   (%20%
    :initarg :%20%
    :accessor %20%)
   (%21%
    :initarg :%21%
    :accessor %21%)
   (%22%
    :initarg :%22%
    :accessor %22%)
   (%23%
    :initarg :%23%
    :accessor %23%)
   (%24%
    :initarg :%24%
    :accessor %24%)
   (%25%
    :initarg :%25%
    :accessor %25%)
   (%26%
    :initarg :%26%
    :accessor %26%)
   (%27%
    :initarg :%27%
    :accessor %27%)
   (%28%
    :initarg :%28%
    :accessor %28%)
   (%29%
    :initarg :%29%
    :accessor %29%)
   (%30%
    :initarg :%30%
    :accessor %30%)
   (%31%
    :initarg :%31%
    :accessor %31%)
   (%32%
    :initarg :%32%
    :accessor %32%)
   (%33%
    :initarg :%33%
    :accessor %33%)
   (%34%
    :initarg :%34%
    :accessor %34%)
   (%35%
    :initarg :%35%
    :accessor %35%)
   (%36%
    :initarg :%36%
    :accessor %36%)
   (%37%
    :initarg :%37%
    :accessor %37%)

   (company
    :initarg :company
    :accessor company)))


(defclass CustomerUserActivitySearchRequestModel (CustomerUserActivityRequestModel)
  ())

(defclass CustomerUserActivity (BusinessObject)
  ((row-id)
   (user-id
    :initarg :user-id
    :accessor user-id)
   (customer-id
    :initarg :customer-id
    :accessor customer-id)
   (activity-type
    :initarg :activity-type
    :accessor activity-type)
   (activity-description
    :initarg :activity-description
    :accessor activity-description)
   (reference-id
    :initarg :reference-id
    :accessor reference-id)
   (ip-address
    :initarg :ip-address
    :accessor ip-address)
   (user-agent
    :initarg :user-agent
    :accessor user-agent)
   (created-at
    :initarg :created-at
    :accessor created-at)
   (tenant-id
    :initarg :tenant-id
    :accessor tenant-id)
   (%9%
    :initarg :%9%
    :accessor %9%)
   (%10%
    :initarg :%10%
    :accessor %10%)
   (%11%
    :initarg :%11%
    :accessor %11%)
   (%12%
    :initarg :%12%
    :accessor %12%)
   (%13%
    :initarg :%13%
    :accessor %13%)
   (%14%
    :initarg :%14%
    :accessor %14%)
   (%15%
    :initarg :%15%
    :accessor %15%)
   (%16%
    :initarg :%16%
    :accessor %16%)
   (%17%
    :initarg :%17%
    :accessor %17%)
   (%18%
    :initarg :%18%
    :accessor %18%)
   (%19%
    :initarg :%19%
    :accessor %19%)
   (%20%
    :initarg :%20%
    :accessor %20%)
   (%21%
    :initarg :%21%
    :accessor %21%)
   (%22%
    :initarg :%22%
    :accessor %22%)
   (%23%
    :initarg :%23%
    :accessor %23%)
   (%24%
    :initarg :%24%
    :accessor %24%)
   (%25%
    :initarg :%25%
    :accessor %25%)
   (%26%
    :initarg :%26%
    :accessor %26%)
   (%27%
    :initarg :%27%
    :accessor %27%)
   (%28%
    :initarg :%28%
    :accessor %28%)
   (%29%
    :initarg :%29%
    :accessor %29%)
   (%30%
    :initarg :%30%
    :accessor %30%)
   (%31%
    :initarg :%31%
    :accessor %31%)
   (%32%
    :initarg :%32%
    :accessor %32%)
   (%33%
    :initarg :%33%
    :accessor %33%)
   (%34%
    :initarg :%34%
    :accessor %34%)
   (%35%
    :initarg :%35%
    :accessor %35%)
   (%36%
    :initarg :%36%
    :accessor %36%)
   (%37%
    :initarg :%37%
    :accessor %37%)

   (company
    :initarg :company
    :accessor company)))


(clsql:def-view-class dod-CustomerUserActivity ()
  ((row-id
    :db-kind :key
    :db-constraints :not-null
    :type integer
    :initarg row-id)
   (user-id
    :initarg :user-id
    :type (string 20)
    :accessor user-id)
   (customer-id
    :type (string 20)
    :initarg :customer-id
    :accessor customer-id)
   (activity-type
    :type (string 20)
    :initarg :activity-type
    :accessor activity-type)
   (activity-description
    :type (string 20)
    :initarg :activity-description
    :accessor activity-description)
   (reference-id
    :type (string 20)
    :initarg :reference-id
    :accessor reference-id)
   (ip-address
    :type (string 20)
    :initarg :ip-address
    :accessor ip-address)
   (user-agent
    :type (string 20)
    :initarg :user-agent
    :accessor user-agent)
   (created-at
    :type (string 20)
    :initarg :created-at
    :accessor created-at)
   (tenant-id
    :type (string 20)
    :initarg :tenant-id
    :accessor tenant-id)
   (%9%
    :type (string 20)
    :initarg :%9%
    :accessor %9%)
   (%10%
    :type (string 20)
    :initarg :%10%
    :accessor %10%)
   (%11%
    :type (string 20)
    :initarg :%11%
    :accessor %11%)
   (%12%
    :type (string 20)
    :initarg :%12%
    :accessor %12%)
   (%13%
    :type (string 20)
    :initarg :%13%
    :accessor %13%)
   (%14%
    :type (string 20)
    :initarg :%14%
    :accessor %14%)
   (%15%
    :type (string 20)
    :initarg :%15%
    :accessor %15%)
   (%16%
    :type (string 20)
    :initarg :%16%
    :accessor %16%)
   (%17%
    :type (string 20)
    :initarg :%17%
    :accessor %17%)
   (%18%
    :type (string 20)
    :initarg :%18%
    :accessor %18%)
   (%19%
    :type (string 20)
    :initarg :%19%
    :accessor %19%)
   (%20%
    :type (string 20)
    :initarg :%20%
    :accessor %20%)
   (%21%
    :type (string 20)
    :initarg :%21%
    :accessor %21%)
   (%22%
    :type (string 20)
    :initarg :%22%
    :accessor %22%)
   (%23%
    :type (string 20)
    :initarg :%23%
    :accessor %23%)
   (%24%
    :type (string 20)
    :initarg :%24%
    :accessor %24%)
   (%25%
    :type (string 20)
    :initarg :%25%
    :accessor %25%)
   (%26%
    :type (string 20)
    :initarg :%26%
    :accessor %26%)
   (%27%
    :type (string 20)
    :initarg :%27%
    :accessor %27%)
   (%28%
    :type (string 20)
    :initarg :%28%
    :accessor %28%)
   (%29%
    :type (string 20)
    :initarg :%29%
    :accessor %29%)
   (%30%
    :type (string 20)
    :initarg :%30%
    :accessor %30%)
   (%31%
    :type (string 20)
    :initarg :%31%
    :accessor %31%)
   (%32%
    :type (string 20)
    :initarg :%32%
    :accessor %32%)
   (%33%
    :type (string 20)
    :initarg :%33%
    :accessor %33%)
   (%34%
    :type (string 20)
    :initarg :%34%
    :accessor %34%)
   (%35%
    :type (string 20)
    :initarg :%35%
    :accessor %35%)
   (%36%
    :type (string 20)
    :initarg :%36%
    :accessor %36%)
   (%37%
    :type (string 20)
    :initarg :%37%
    :accessor %37%)

   (deleted-state
    :type (string 1)
    :void-value "N"
    :initarg :deleted-state) 
  (tenant-id
    :type integer
    :initarg :tenant-id)
   (COMPANY
    :ACCESSOR get-company
    :DB-KIND :JOIN
    :DB-INFO (:JOIN-CLASS dod-company
	                  :HOME-KEY tenant-id
                          :FOREIGN-KEY row-id
                          :SET NIL)))
  (:BASE-TABLE dod_CustomerUserActivity))

