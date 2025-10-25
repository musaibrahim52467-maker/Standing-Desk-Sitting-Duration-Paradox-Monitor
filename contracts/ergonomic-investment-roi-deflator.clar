;; Ergonomic Investment ROI Deflator
;; Tracks standing desk investment and calculates ROI based on actual usage

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-invalid-duration (err u103))
(define-constant err-desk-not-found (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-unauthorized (err u106))

;; Data Variables
(define-data-var total-desks-tracked uint u0)
(define-data-var global-investment-total uint u0)
(define-data-var global-standing-minutes uint u0)

;; Data Maps
(define-map desk-investments
  { owner: principal, desk-id: uint }
  {
    purchase-price: uint,
    purchase-date: uint,
    total-standing-minutes: uint,
    total-sitting-minutes: uint,
    last-updated: uint,
    desk-name: (string-ascii 50)
  }
)

(define-map usage-sessions
  { owner: principal, desk-id: uint, session-id: uint }
  {
    start-time: uint,
    end-time: uint,
    position: (string-ascii 10),
    duration-minutes: uint
  }
)

(define-map user-session-counter
  { owner: principal, desk-id: uint }
  { counter: uint }
)

(define-map user-desk-counter
  { owner: principal }
  { counter: uint }
)

;; Private Functions
(define-private (calculate-roi (investment uint) (standing-minutes uint))
  (if (is-eq standing-minutes u0)
    u0
    (/ (* investment u100) standing-minutes)
  )
)

(define-private (calculate-waste-rate (investment uint) (standing-minutes uint) (sitting-minutes uint))
  (let
    (
      (total-minutes (+ standing-minutes sitting-minutes))
    )
    (if (is-eq total-minutes u0)
      u100
      (/ (* sitting-minutes u100) total-minutes)
    )
  )
)

;; Read Only Functions
(define-read-only (get-desk-info (owner principal) (desk-id uint))
  (ok (map-get? desk-investments { owner: owner, desk-id: desk-id }))
)

(define-read-only (get-desk-roi (owner principal) (desk-id uint))
  (match (map-get? desk-investments { owner: owner, desk-id: desk-id })
    desk-data
    (ok (calculate-roi (get purchase-price desk-data) (get total-standing-minutes desk-data)))
    err-desk-not-found
  )
)

(define-read-only (get-cost-per-standing-minute (owner principal) (desk-id uint))
  (match (map-get? desk-investments { owner: owner, desk-id: desk-id })
    desk-data
    (let
      (
        (standing-mins (get total-standing-minutes desk-data))
        (price (get purchase-price desk-data))
      )
      (if (is-eq standing-mins u0)
        (ok u0)
        (ok (/ price standing-mins))
      )
    )
    err-desk-not-found
  )
)

(define-read-only (get-waste-percentage (owner principal) (desk-id uint))
  (match (map-get? desk-investments { owner: owner, desk-id: desk-id })
    desk-data
    (ok (calculate-waste-rate 
      (get purchase-price desk-data)
      (get total-standing-minutes desk-data)
      (get total-sitting-minutes desk-data)
    ))
    err-desk-not-found
  )
)

(define-read-only (get-usage-session (owner principal) (desk-id uint) (session-id uint))
  (ok (map-get? usage-sessions { owner: owner, desk-id: desk-id, session-id: session-id }))
)

(define-read-only (get-total-desks)
  (ok (var-get total-desks-tracked))
)

(define-read-only (get-global-stats)
  (ok {
    total-investment: (var-get global-investment-total),
    total-standing-minutes: (var-get global-standing-minutes),
    total-desks: (var-get total-desks-tracked)
  })
)

(define-read-only (get-user-desk-count (owner principal))
  (ok (default-to { counter: u0 } (map-get? user-desk-counter { owner: owner })))
)

;; Public Functions
(define-public (register-desk (purchase-price uint) (purchase-date uint) (desk-name (string-ascii 50)))
  (let
    (
      (current-counter (default-to { counter: u0 } (map-get? user-desk-counter { owner: tx-sender })))
      (new-desk-id (+ (get counter current-counter) u1))
    )
    (asserts! (> purchase-price u0) err-invalid-amount)
    (asserts! (> purchase-date u0) err-invalid-duration)
    
    (map-set desk-investments
      { owner: tx-sender, desk-id: new-desk-id }
      {
        purchase-price: purchase-price,
        purchase-date: purchase-date,
        total-standing-minutes: u0,
        total-sitting-minutes: u0,
        last-updated: stacks-block-height,
        desk-name: desk-name
      }
    )
    
    (map-set user-desk-counter
      { owner: tx-sender }
      { counter: new-desk-id }
    )
    
    (var-set total-desks-tracked (+ (var-get total-desks-tracked) u1))
    (var-set global-investment-total (+ (var-get global-investment-total) purchase-price))
    
    (ok new-desk-id)
  )
)

(define-public (log-usage-session (desk-id uint) (start-time uint) (end-time uint) (position (string-ascii 10)))
  (let
    (
      (desk-data (unwrap! (map-get? desk-investments { owner: tx-sender, desk-id: desk-id }) err-desk-not-found))
      (duration (- end-time start-time))
      (session-counter-data (default-to { counter: u0 } (map-get? user-session-counter { owner: tx-sender, desk-id: desk-id })))
      (new-session-id (+ (get counter session-counter-data) u1))
      (is-standing (is-eq position "standing"))
    )
    (asserts! (> end-time start-time) err-invalid-duration)
    (asserts! (> duration u0) err-invalid-duration)
    
    (map-set usage-sessions
      { owner: tx-sender, desk-id: desk-id, session-id: new-session-id }
      {
        start-time: start-time,
        end-time: end-time,
        position: position,
        duration-minutes: duration
      }
    )
    
    (map-set user-session-counter
      { owner: tx-sender, desk-id: desk-id }
      { counter: new-session-id }
    )
    
    (map-set desk-investments
      { owner: tx-sender, desk-id: desk-id }
      (merge desk-data {
        total-standing-minutes: (if is-standing 
          (+ (get total-standing-minutes desk-data) duration)
          (get total-standing-minutes desk-data)
        ),
        total-sitting-minutes: (if is-standing
          (get total-sitting-minutes desk-data)
          (+ (get total-sitting-minutes desk-data) duration)
        ),
        last-updated: stacks-block-height
      })
    )
    
    (if is-standing
      (var-set global-standing-minutes (+ (var-get global-standing-minutes) duration))
      true
    )
    
    (ok new-session-id)
  )
)

(define-public (update-desk-price (desk-id uint) (new-price uint))
  (let
    (
      (desk-data (unwrap! (map-get? desk-investments { owner: tx-sender, desk-id: desk-id }) err-desk-not-found))
      (old-price (get purchase-price desk-data))
    )
    (asserts! (> new-price u0) err-invalid-amount)
    
    (map-set desk-investments
      { owner: tx-sender, desk-id: desk-id }
      (merge desk-data { purchase-price: new-price })
    )
    
    (var-set global-investment-total 
      (+ (- (var-get global-investment-total) old-price) new-price)
    )
    
    (ok true)
  )
)

;; title: ergonomic-investment-roi-deflator
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

