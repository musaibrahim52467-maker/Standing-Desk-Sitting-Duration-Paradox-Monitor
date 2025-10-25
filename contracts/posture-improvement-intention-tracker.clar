;; Posture Improvement Intention Tracker
;; Records daily promises and tracks the gap between intention and action

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-already-logged (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-invalid-date (err u205))

;; Data Variables
(define-data-var total-intentions uint u0)
(define-data-var total-actions uint u0)
(define-data-var total-users uint u0)

;; Data Maps
(define-map user-intentions
  { user: principal, intention-id: uint }
  {
    date-logged: uint,
    intention-text: (string-utf8 200),
    target-date: uint,
    category: (string-ascii 30),
    priority: uint,
    fulfilled: bool,
    fulfillment-date: (optional uint)
  }
)

(define-map daily-commitments
  { user: principal, date: uint }
  {
    commitment: (string-utf8 150),
    reason-for-delay: (string-utf8 150),
    postpone-count: uint,
    eventually-completed: bool
  }
)

(define-map user-stats
  { user: principal }
  {
    total-intentions: uint,
    fulfilled-intentions: uint,
    current-streak: uint,
    longest-streak: uint,
    total-postponements: uint,
    last-activity: uint
  }
)

(define-map postponement-reasons
  { user: principal, reason-id: uint }
  {
    date: uint,
    reason: (string-utf8 200),
    frequency: uint
  }
)

(define-map user-intention-counter
  { user: principal }
  { counter: uint }
)

(define-map user-reason-counter
  { user: principal }
  { counter: uint }
)

(define-map registered-users
  { user: principal }
  { registered: bool, registration-date: uint }
)

;; Private Functions
(define-private (calculate-success-rate (total uint) (fulfilled uint))
  (if (is-eq total u0)
    u0
    (/ (* fulfilled u100) total)
  )
)

(define-private (update-streak (user principal) (completed bool))
  (let
    (
      (stats (default-to 
        { total-intentions: u0, fulfilled-intentions: u0, current-streak: u0, 
          longest-streak: u0, total-postponements: u0, last-activity: u0 }
        (map-get? user-stats { user: user })
      ))
      (new-streak (if completed (+ (get current-streak stats) u1) u0))
      (new-longest (if (> new-streak (get longest-streak stats)) new-streak (get longest-streak stats)))
    )
    (map-set user-stats
      { user: user }
      (merge stats {
        current-streak: new-streak,
        longest-streak: new-longest,
        last-activity: stacks-block-height
      })
    )
  )
)

;; Read Only Functions
(define-read-only (get-intention (user principal) (intention-id uint))
  (ok (map-get? user-intentions { user: user, intention-id: intention-id }))
)

(define-read-only (get-daily-commitment (user principal) (date uint))
  (ok (map-get? daily-commitments { user: user, date: date }))
)

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-stats { user: user }))
)

(define-read-only (get-success-rate (user principal))
  (match (map-get? user-stats { user: user })
    stats
    (ok (calculate-success-rate (get total-intentions stats) (get fulfilled-intentions stats)))
    (ok u0)
  )
)

(define-read-only (get-postponement-reason (user principal) (reason-id uint))
  (ok (map-get? postponement-reasons { user: user, reason-id: reason-id }))
)

(define-read-only (get-global-stats)
  (ok {
    total-intentions: (var-get total-intentions),
    total-actions: (var-get total-actions),
    total-users: (var-get total-users),
    global-completion-rate: (calculate-success-rate (var-get total-intentions) (var-get total-actions))
  })
)

(define-read-only (get-intention-gap (user principal))
  (match (map-get? user-stats { user: user })
    stats
    (ok (- (get total-intentions stats) (get fulfilled-intentions stats)))
    (ok u0)
  )
)

(define-read-only (is-user-registered (user principal))
  (ok (is-some (map-get? registered-users { user: user })))
)

;; Public Functions
(define-public (register-user)
  (let
    (
      (existing (map-get? registered-users { user: tx-sender }))
    )
    (asserts! (is-none existing) err-already-logged)
    
    (map-set registered-users
      { user: tx-sender }
      { registered: true, registration-date: stacks-block-height }
    )
    
    (map-set user-stats
      { user: tx-sender }
      {
        total-intentions: u0,
        fulfilled-intentions: u0,
        current-streak: u0,
        longest-streak: u0,
        total-postponements: u0,
        last-activity: stacks-block-height
      }
    )
    
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

(define-public (log-intention (intention-text (string-utf8 200)) (target-date uint) (category (string-ascii 30)) (priority uint))
  (let
    (
      (counter-data (default-to { counter: u0 } (map-get? user-intention-counter { user: tx-sender })))
      (new-intention-id (+ (get counter counter-data) u1))
      (stats (default-to 
        { total-intentions: u0, fulfilled-intentions: u0, current-streak: u0, 
          longest-streak: u0, total-postponements: u0, last-activity: u0 }
        (map-get? user-stats { user: tx-sender })
      ))
    )
    (asserts! (> target-date stacks-block-height) err-invalid-date)
    (asserts! (<= priority u10) err-invalid-input)
    
    (map-set user-intentions
      { user: tx-sender, intention-id: new-intention-id }
      {
        date-logged: stacks-block-height,
        intention-text: intention-text,
        target-date: target-date,
        category: category,
        priority: priority,
        fulfilled: false,
        fulfillment-date: none
      }
    )
    
    (map-set user-intention-counter
      { user: tx-sender }
      { counter: new-intention-id }
    )
    
    (map-set user-stats
      { user: tx-sender }
      (merge stats {
        total-intentions: (+ (get total-intentions stats) u1),
        last-activity: stacks-block-height
      })
    )
    
    (var-set total-intentions (+ (var-get total-intentions) u1))
    (ok new-intention-id)
  )
)

(define-public (fulfill-intention (intention-id uint))
  (let
    (
      (intention (unwrap! (map-get? user-intentions { user: tx-sender, intention-id: intention-id }) err-not-found))
      (stats (unwrap! (map-get? user-stats { user: tx-sender }) err-not-found))
    )
    (asserts! (not (get fulfilled intention)) err-already-logged)
    
    (map-set user-intentions
      { user: tx-sender, intention-id: intention-id }
      (merge intention {
        fulfilled: true,
        fulfillment-date: (some stacks-block-height)
      })
    )
    
    (map-set user-stats
      { user: tx-sender }
      (merge stats {
        fulfilled-intentions: (+ (get fulfilled-intentions stats) u1),
        last-activity: stacks-block-height
      })
    )
    
    (update-streak tx-sender true)
    (var-set total-actions (+ (var-get total-actions) u1))
    (ok true)
  )
)

(define-public (log-daily-commitment (date uint) (commitment (string-utf8 150)))
  (begin
    (asserts! (>= date stacks-block-height) err-invalid-date)
    
    (map-set daily-commitments
      { user: tx-sender, date: date }
      {
        commitment: commitment,
        reason-for-delay: u"",
        postpone-count: u0,
        eventually-completed: false
      }
    )
    
    (ok true)
  )
)

(define-public (postpone-commitment (date uint) (reason (string-utf8 150)))
  (let
    (
      (commitment-data (unwrap! (map-get? daily-commitments { user: tx-sender, date: date }) err-not-found))
      (stats (unwrap! (map-get? user-stats { user: tx-sender }) err-not-found))
      (reason-counter (default-to { counter: u0 } (map-get? user-reason-counter { user: tx-sender })))
      (new-reason-id (+ (get counter reason-counter) u1))
    )
    (map-set daily-commitments
      { user: tx-sender, date: date }
      (merge commitment-data {
        reason-for-delay: reason,
        postpone-count: (+ (get postpone-count commitment-data) u1)
      })
    )
    
    (map-set postponement-reasons
      { user: tx-sender, reason-id: new-reason-id }
      {
        date: stacks-block-height,
        reason: reason,
        frequency: u1
      }
    )
    
    (map-set user-reason-counter
      { user: tx-sender }
      { counter: new-reason-id }
    )
    
    (map-set user-stats
      { user: tx-sender }
      (merge stats {
        total-postponements: (+ (get total-postponements stats) u1),
        last-activity: stacks-block-height
      })
    )
    
    (update-streak tx-sender false)
    (ok true)
  )
)

(define-public (complete-commitment (date uint))
  (let
    (
      (commitment-data (unwrap! (map-get? daily-commitments { user: tx-sender, date: date }) err-not-found))
    )
    (map-set daily-commitments
      { user: tx-sender, date: date }
      (merge commitment-data { eventually-completed: true })
    )
    
    (update-streak tx-sender true)
    (ok true)
  )
)


