;;; nst-dal-CustomerUser.lisp
;;;
;;; Copyright (c) 2027 Nine Stores. All rights reserved.
;;;
;;; Distributed under the MIT License. See LICENSE file in the project root.

;; -*- mode: common-lisp; coding: utf-8 -*-
(in-package :nstores)


(defclass CustomerUserAdapter (AdapterService)
  ())

(defclass CustomerUserDBService (DBAdapterService)
  ())

(defclass CustomerUserPresenter (PresenterService)
  ())

(defclass CustomerUserService (BusinessService)
  ())
(defclass CustomerUserHTMLView (HTMLView)
  ())

(defclass CustomerUserViewModel (ViewModel)
  ((customer-id
    :initarg :customer-id
    :accessor customer-id)
   (username
    :initarg :username
    :accessor username)
   (password
    :initarg :password
    :accessor password)
   (salt
    :initarg :salt
    :accessor salt)
   (full-name
    :initarg :full-name
    :accessor full-name)
   (email
    :initarg :email
    :accessor email)
   (phone
    :initarg :phone
    :accessor phone)
   (designation
    :initarg :designation
    :accessor designation)
   (department
    :initarg :department
    :accessor department)
   (user-role
    :initarg :user-role
    :accessor user-role)
   (can-create-order
    :initarg :can-create-order
    :accessor can-create-order)
   (can-create-bom
    :initarg :can-create-bom
    :accessor can-create-bom)
   (can-create-pr
    :initarg :can-create-pr
    :accessor can-create-pr)
   (can-approve-pr
    :initarg :can-approve-pr
    :accessor can-approve-pr)
   (can-approve-order
    :initarg :can-approve-order
    :accessor can-approve-order)
   (can-manage-wallet
    :initarg :can-manage-wallet
    :accessor can-manage-wallet)
   (can-view-invoices
    :initarg :can-view-invoices
    :accessor can-view-invoices)
   (can-download-reports
    :initarg :can-download-reports
    :accessor can-download-reports)
   (can-manage-users
    :initarg :can-manage-users
    :accessor can-manage-users)
   (can-manage-company-profile
    :initarg :can-manage-company-profile
    :accessor can-manage-company-profile)
   (order-approval-limit
    :initarg :order-approval-limit
    :accessor order-approval-limit)
   (pr-approval-limit
    :initarg :pr-approval-limit
    :accessor pr-approval-limit)
   (daily-order-limit
    :initarg :daily-order-limit
    :accessor daily-order-limit)
   (monthly-order-limit
    :initarg :monthly-order-limit
    :accessor monthly-order-limit)
   (allowed-vendors
    :initarg :allowed-vendors
    :accessor allowed-vendors)
   (restricted-vendors
    :initarg :restricted-vendors
    :accessor restricted-vendors)
   (allowed-categories
    :initarg :allowed-categories
    :accessor allowed-categories)
   (is-active
    :initarg :is-active
    :accessor is-active)
   (is-primary-user
    :initarg :is-primary-user
    :accessor is-primary-user)
   (email-verified
    :initarg :email-verified
    :accessor email-verified)
   (phone-verified
    :initarg :phone-verified
    :accessor phone-verified)
   (password-reset-token
    :initarg :password-reset-token
    :accessor password-reset-token)
   (password-reset-expiry
    :initarg :password-reset-expiry
    :accessor password-reset-expiry)
   (last-password-change
    :initarg :last-password-change
    :accessor last-password-change)
   (force-password-change
    :initarg :force-password-change
    :accessor force-password-change)
   (last-login-at
    :initarg :last-login-at
    :accessor last-login-at)
   (last-login-ip
    :initarg :last-login-ip
    :accessor last-login-ip)
   (failed-login-attempts
    :initarg :failed-login-attempts
    :accessor failed-login-attempts)

   (company
    :initarg :company
    :accessor company)))

(defclass CustomerUserResponseModel (ResponseModel)
  ((customer-id
    :initarg :customer-id
    :accessor customer-id)
   (username
    :initarg :username
    :accessor username)
   (password
    :initarg :password
    :accessor password)
   (salt
    :initarg :salt
    :accessor salt)
   (full-name
    :initarg :full-name
    :accessor full-name)
   (email
    :initarg :email
    :accessor email)
   (phone
    :initarg :phone
    :accessor phone)
   (designation
    :initarg :designation
    :accessor designation)
   (department
    :initarg :department
    :accessor department)
   (user-role
    :initarg :user-role
    :accessor user-role)
   (can-create-order
    :initarg :can-create-order
    :accessor can-create-order)
   (can-create-bom
    :initarg :can-create-bom
    :accessor can-create-bom)
   (can-create-pr
    :initarg :can-create-pr
    :accessor can-create-pr)
   (can-approve-pr
    :initarg :can-approve-pr
    :accessor can-approve-pr)
   (can-approve-order
    :initarg :can-approve-order
    :accessor can-approve-order)
   (can-manage-wallet
    :initarg :can-manage-wallet
    :accessor can-manage-wallet)
   (can-view-invoices
    :initarg :can-view-invoices
    :accessor can-view-invoices)
   (can-download-reports
    :initarg :can-download-reports
    :accessor can-download-reports)
   (can-manage-users
    :initarg :can-manage-users
    :accessor can-manage-users)
   (can-manage-company-profile
    :initarg :can-manage-company-profile
    :accessor can-manage-company-profile)
   (order-approval-limit
    :initarg :order-approval-limit
    :accessor order-approval-limit)
   (pr-approval-limit
    :initarg :pr-approval-limit
    :accessor pr-approval-limit)
   (daily-order-limit
    :initarg :daily-order-limit
    :accessor daily-order-limit)
   (monthly-order-limit
    :initarg :monthly-order-limit
    :accessor monthly-order-limit)
   (allowed-vendors
    :initarg :allowed-vendors
    :accessor allowed-vendors)
   (restricted-vendors
    :initarg :restricted-vendors
    :accessor restricted-vendors)
   (allowed-categories
    :initarg :allowed-categories
    :accessor allowed-categories)
   (is-active
    :initarg :is-active
    :accessor is-active)
   (is-primary-user
    :initarg :is-primary-user
    :accessor is-primary-user)
   (email-verified
    :initarg :email-verified
    :accessor email-verified)
   (phone-verified
    :initarg :phone-verified
    :accessor phone-verified)
   (password-reset-token
    :initarg :password-reset-token
    :accessor password-reset-token)
   (password-reset-expiry
    :initarg :password-reset-expiry
    :accessor password-reset-expiry)
   (last-password-change
    :initarg :last-password-change
    :accessor last-password-change)
   (force-password-change
    :initarg :force-password-change
    :accessor force-password-change)
   (last-login-at
    :initarg :last-login-at
    :accessor last-login-at)
   (last-login-ip
    :initarg :last-login-ip
    :accessor last-login-ip)
   (failed-login-attempts
    :initarg :failed-login-attempts
    :accessor failed-login-attempts)
  
   (company
    :initarg :company
    :accessor company)))
   

(defclass CustomerUserRequestModel (RequestModel)
  ((customer-id
    :initarg :customer-id
    :accessor customer-id)
   (username
    :initarg :username
    :accessor username)
   (password
    :initarg :password
    :accessor password)
   (salt
    :initarg :salt
    :accessor salt)
   (full-name
    :initarg :full-name
    :accessor full-name)
   (email
    :initarg :email
    :accessor email)
   (phone
    :initarg :phone
    :accessor phone)
   (designation
    :initarg :designation
    :accessor designation)
   (department
    :initarg :department
    :accessor department)
   (user-role
    :initarg :user-role
    :accessor user-role)
   (can-create-order
    :initarg :can-create-order
    :accessor can-create-order)
   (can-create-bom
    :initarg :can-create-bom
    :accessor can-create-bom)
   (can-create-pr
    :initarg :can-create-pr
    :accessor can-create-pr)
   (can-approve-pr
    :initarg :can-approve-pr
    :accessor can-approve-pr)
   (can-approve-order
    :initarg :can-approve-order
    :accessor can-approve-order)
   (can-manage-wallet
    :initarg :can-manage-wallet
    :accessor can-manage-wallet)
   (can-view-invoices
    :initarg :can-view-invoices
    :accessor can-view-invoices)
   (can-download-reports
    :initarg :can-download-reports
    :accessor can-download-reports)
   (can-manage-users
    :initarg :can-manage-users
    :accessor can-manage-users)
   (can-manage-company-profile
    :initarg :can-manage-company-profile
    :accessor can-manage-company-profile)
   (order-approval-limit
    :initarg :order-approval-limit
    :accessor order-approval-limit)
   (pr-approval-limit
    :initarg :pr-approval-limit
    :accessor pr-approval-limit)
   (daily-order-limit
    :initarg :daily-order-limit
    :accessor daily-order-limit)
   (monthly-order-limit
    :initarg :monthly-order-limit
    :accessor monthly-order-limit)
   (allowed-vendors
    :initarg :allowed-vendors
    :accessor allowed-vendors)
   (restricted-vendors
    :initarg :restricted-vendors
    :accessor restricted-vendors)
   (allowed-categories
    :initarg :allowed-categories
    :accessor allowed-categories)
   (is-active
    :initarg :is-active
    :accessor is-active)
   (is-primary-user
    :initarg :is-primary-user
    :accessor is-primary-user)
   (email-verified
    :initarg :email-verified
    :accessor email-verified)
   (phone-verified
    :initarg :phone-verified
    :accessor phone-verified)
   (password-reset-token
    :initarg :password-reset-token
    :accessor password-reset-token)
   (password-reset-expiry
    :initarg :password-reset-expiry
    :accessor password-reset-expiry)
   (last-password-change
    :initarg :last-password-change
    :accessor last-password-change)
   (force-password-change
    :initarg :force-password-change
    :accessor force-password-change)
   (last-login-at
    :initarg :last-login-at
    :accessor last-login-at)
   (last-login-ip
    :initarg :last-login-ip
    :accessor last-login-ip)
   (failed-login-attempts
    :initarg :failed-login-attempts
    :accessor failed-login-attempts)

   (company
    :initarg :company
    :accessor company)))


(defclass CustomerUserSearchRequestModel (CustomerUserRequestModel)
  ())

(defclass CustomerUser (BusinessObject)
  ((row-id)
   (customer-id
    :initarg :customer-id
    :accessor customer-id)
   (username
    :initarg :username
    :accessor username)
   (password
    :initarg :password
    :accessor password)
   (salt
    :initarg :salt
    :accessor salt)
   (full-name
    :initarg :full-name
    :accessor full-name)
   (email
    :initarg :email
    :accessor email)
   (phone
    :initarg :phone
    :accessor phone)
   (designation
    :initarg :designation
    :accessor designation)
   (department
    :initarg :department
    :accessor department)
   (user-role
    :initarg :user-role
    :accessor user-role)
   (can-create-order
    :initarg :can-create-order
    :accessor can-create-order)
   (can-create-bom
    :initarg :can-create-bom
    :accessor can-create-bom)
   (can-create-pr
    :initarg :can-create-pr
    :accessor can-create-pr)
   (can-approve-pr
    :initarg :can-approve-pr
    :accessor can-approve-pr)
   (can-approve-order
    :initarg :can-approve-order
    :accessor can-approve-order)
   (can-manage-wallet
    :initarg :can-manage-wallet
    :accessor can-manage-wallet)
   (can-view-invoices
    :initarg :can-view-invoices
    :accessor can-view-invoices)
   (can-download-reports
    :initarg :can-download-reports
    :accessor can-download-reports)
   (can-manage-users
    :initarg :can-manage-users
    :accessor can-manage-users)
   (can-manage-company-profile
    :initarg :can-manage-company-profile
    :accessor can-manage-company-profile)
   (order-approval-limit
    :initarg :order-approval-limit
    :accessor order-approval-limit)
   (pr-approval-limit
    :initarg :pr-approval-limit
    :accessor pr-approval-limit)
   (daily-order-limit
    :initarg :daily-order-limit
    :accessor daily-order-limit)
   (monthly-order-limit
    :initarg :monthly-order-limit
    :accessor monthly-order-limit)
   (allowed-vendors
    :initarg :allowed-vendors
    :accessor allowed-vendors)
   (restricted-vendors
    :initarg :restricted-vendors
    :accessor restricted-vendors)
   (allowed-categories
    :initarg :allowed-categories
    :accessor allowed-categories)
   (is-active
    :initarg :is-active
    :accessor is-active)
   (is-primary-user
    :initarg :is-primary-user
    :accessor is-primary-user)
   (email-verified
    :initarg :email-verified
    :accessor email-verified)
   (phone-verified
    :initarg :phone-verified
    :accessor phone-verified)
   (password-reset-token
    :initarg :password-reset-token
    :accessor password-reset-token)
   (password-reset-expiry
    :initarg :password-reset-expiry
    :accessor password-reset-expiry)
   (last-password-change
    :initarg :last-password-change
    :accessor last-password-change)
   (force-password-change
    :initarg :force-password-change
    :accessor force-password-change)
   (last-login-at
    :initarg :last-login-at
    :accessor last-login-at)
   (last-login-ip
    :initarg :last-login-ip
    :accessor last-login-ip)
   (failed-login-attempts
    :initarg :failed-login-attempts
    :accessor failed-login-attempts)

   (company
    :initarg :company
    :accessor company)))


(clsql:def-view-class dod-CustomerUser ()
  ((row-id
    :db-kind :key
    :db-constraints :not-null
    :type integer
    :initarg row-id)
   (customer-id
    :initarg :customer-id
    :type (string 20)
    :accessor customer-id)
   (username
    :type (string 20)
    :initarg :username
    :accessor username)
   (password
    :type (string 20)
    :initarg :password
    :accessor password)
   (salt
    :type (string 20)
    :initarg :salt
    :accessor salt)
   (full-name
    :type (string 20)
    :initarg :full-name
    :accessor full-name)
   (email
    :type (string 20)
    :initarg :email
    :accessor email)
   (phone
    :type (string 20)
    :initarg :phone
    :accessor phone)
   (designation
    :type (string 20)
    :initarg :designation
    :accessor designation)
   (department
    :type (string 20)
    :initarg :department
    :accessor department)
   (user-role
    :type (string 20)
    :initarg :user-role
    :accessor user-role)
   (can-create-order
    :type (string 20)
    :initarg :can-create-order
    :accessor can-create-order)
   (can-create-bom
    :type (string 20)
    :initarg :can-create-bom
    :accessor can-create-bom)
   (can-create-pr
    :type (string 20)
    :initarg :can-create-pr
    :accessor can-create-pr)
   (can-approve-pr
    :type (string 20)
    :initarg :can-approve-pr
    :accessor can-approve-pr)
   (can-approve-order
    :type (string 20)
    :initarg :can-approve-order
    :accessor can-approve-order)
   (can-manage-wallet
    :type (string 20)
    :initarg :can-manage-wallet
    :accessor can-manage-wallet)
   (can-view-invoices
    :type (string 20)
    :initarg :can-view-invoices
    :accessor can-view-invoices)
   (can-download-reports
    :type (string 20)
    :initarg :can-download-reports
    :accessor can-download-reports)
   (can-manage-users
    :type (string 20)
    :initarg :can-manage-users
    :accessor can-manage-users)
   (can-manage-company-profile
    :type (string 20)
    :initarg :can-manage-company-profile
    :accessor can-manage-company-profile)
   (order-approval-limit
    :type (string 20)
    :initarg :order-approval-limit
    :accessor order-approval-limit)
   (pr-approval-limit
    :type (string 20)
    :initarg :pr-approval-limit
    :accessor pr-approval-limit)
   (daily-order-limit
    :type (string 20)
    :initarg :daily-order-limit
    :accessor daily-order-limit)
   (monthly-order-limit
    :type (string 20)
    :initarg :monthly-order-limit
    :accessor monthly-order-limit)
   (allowed-vendors
    :type (string 20)
    :initarg :allowed-vendors
    :accessor allowed-vendors)
   (restricted-vendors
    :type (string 20)
    :initarg :restricted-vendors
    :accessor restricted-vendors)
   (allowed-categories
    :type (string 20)
    :initarg :allowed-categories
    :accessor allowed-categories)
   (is-active
    :type (string 20)
    :initarg :is-active
    :accessor is-active)
   (is-primary-user
    :type (string 20)
    :initarg :is-primary-user
    :accessor is-primary-user)
   (email-verified
    :type (string 20)
    :initarg :email-verified
    :accessor email-verified)
   (phone-verified
    :type (string 20)
    :initarg :phone-verified
    :accessor phone-verified)
   (password-reset-token
    :type (string 20)
    :initarg :password-reset-token
    :accessor password-reset-token)
   (password-reset-expiry
    :type (string 20)
    :initarg :password-reset-expiry
    :accessor password-reset-expiry)
   (last-password-change
    :type (string 20)
    :initarg :last-password-change
    :accessor last-password-change)
   (force-password-change
    :type (string 20)
    :initarg :force-password-change
    :accessor force-password-change)
   (last-login-at
    :type (string 20)
    :initarg :last-login-at
    :accessor last-login-at)
   (last-login-ip
    :type (string 20)
    :initarg :last-login-ip
    :accessor last-login-ip)
   (failed-login-attempts
    :type (string 20)
    :initarg :failed-login-attempts
    :accessor failed-login-attempts)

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
  (:BASE-TABLE dod_CustomerUser))

