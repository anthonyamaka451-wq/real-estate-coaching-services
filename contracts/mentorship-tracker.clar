(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))

(define-map mentorship-programs
  uint
  {
    mentee: principal,
    coach: principal,
    program-type: (string-ascii 50),
    start-date: uint,
    duration-weeks: uint,
    status: (string-ascii 20)
  }
)

(define-map accountability-goals
  { program-id: uint, goal-id: uint }
  {
    goal-description: (string-ascii 200),
    target-date: uint,
    completed: bool,
    completion-date: (optional uint)
  }
)

(define-map skill-assessments
  { program-id: uint, skill-id: uint }
  {
    skill-name: (string-ascii 80),
    initial-score: uint,
    current-score: uint,
    target-score: uint,
    last-assessed: uint
  }
)

(define-map performance-metrics
  uint
  {
    deals-closed: uint,
    client-meetings: uint,
    calls-made: uint,
    listings-acquired: uint
  }
)

(define-data-var program-counter uint u0)

(define-public (enroll-mentee
  (mentee principal)
  (coach principal)
  (program-type (string-ascii 50))
  (start-date uint)
  (duration-weeks uint))
  (let ((program-id (+ (var-get program-counter) u1)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set mentorship-programs program-id {
      mentee: mentee,
      coach: coach,
      program-type: program-type,
      start-date: start-date,
      duration-weeks: duration-weeks,
      status: "active"
    })
    (var-set program-counter program-id)
    (ok program-id)
  )
)

(define-public (set-goal
  (program-id uint)
  (goal-id uint)
  (description (string-ascii 200))
  (target-date uint))
  (let ((program (unwrap! (map-get? mentorship-programs program-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set accountability-goals
      { program-id: program-id, goal-id: goal-id }
      { goal-description: description, target-date: target-date, completed: false, completion-date: none }
    ))
  )
)

(define-public (complete-goal
  (program-id uint)
  (goal-id uint)
  (completion-date uint))
  (let (
    (goal (unwrap! (map-get? accountability-goals { program-id: program-id, goal-id: goal-id }) err-not-found))
    (program (unwrap! (map-get? mentorship-programs program-id) err-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set accountability-goals
      { program-id: program-id, goal-id: goal-id }
      (merge goal { completed: true, completion-date: (some completion-date) })
    ))
  )
)

(define-public (record-skill-assessment
  (program-id uint)
  (skill-id uint)
  (skill-name (string-ascii 80))
  (initial uint)
  (current uint)
  (target uint)
  (assessed-date uint))
  (let ((program (unwrap! (map-get? mentorship-programs program-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set skill-assessments
      { program-id: program-id, skill-id: skill-id }
      { skill-name: skill-name, initial-score: initial, current-score: current, target-score: target, last-assessed: assessed-date }
    ))
  )
)

(define-public (update-performance
  (program-id uint)
  (deals uint)
  (meetings uint)
  (calls uint)
  (listings uint))
  (let ((program (unwrap! (map-get? mentorship-programs program-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set performance-metrics program-id {
      deals-closed: deals,
      client-meetings: meetings,
      calls-made: calls,
      listings-acquired: listings
    }))
  )
)

(define-read-only (get-program (program-id uint))
  (map-get? mentorship-programs program-id)
)

(define-read-only (get-goal (program-id uint) (goal-id uint))
  (map-get? accountability-goals { program-id: program-id, goal-id: goal-id })
)

(define-read-only (get-skill-assessment (program-id uint) (skill-id uint))
  (map-get? skill-assessments { program-id: program-id, skill-id: skill-id })
)

(define-read-only (get-performance (program-id uint))
  (map-get? performance-metrics program-id)
)
