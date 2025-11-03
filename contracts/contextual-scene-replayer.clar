;; Contextual Scene Replayer
;; Replays past work sessions as scenes with time-skips and summaries

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-session (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-empty-title (err u204))
(define-constant err-invalid-activity (err u205))
(define-constant err-session-closed (err u206))
(define-constant err-too-many-tags (err u207))
(define-constant err-invalid-timeskip (err u208))

;; Data Variables
(define-data-var session-counter uint u0)
(define-data-var activity-counter uint u0)
(define-data-var total-sessions uint u0)
(define-data-var total-activities uint u0)

;; Data Maps
;; Store work sessions with metadata
(define-map sessions
  { session-id: uint }
  {
    owner: principal,
    title: (string-utf8 200),
    start-time: uint,
    end-time: (optional uint),
    tags: (list 10 (string-ascii 30)),
    status: (string-ascii 10),
    activity-count: uint
  }
)

;; Store activities within sessions
(define-map activities
  { activity-id: uint }
  {
    session-id: uint,
    activity-type: (string-ascii 20),
    description: (string-utf8 300),
    timestamp: uint,
    duration: uint,
    context-data: (string-utf8 200)
  }
)

;; Store scene summaries for sessions
(define-map scene-summaries
  { session-id: uint }
  {
    summary: (string-utf8 500),
    key-moments: (list 5 uint),
    total-duration: uint,
    created-at: uint
  }
)

;; Index sessions by owner
(define-map owner-sessions
  { owner: principal, session-id: uint }
  { exists: bool }
)

;; Index activities by session
(define-map session-activities
  { session-id: uint, activity-id: uint }
  { exists: bool }
)

;; Store replay configurations
(define-map replay-configs
  { session-id: uint }
  {
    time-skip-factor: uint,
    include-breaks: bool,
    highlight-key-moments: bool
  }
)

;; Private Functions

;; Validate session status
(define-private (is-valid-status (status (string-ascii 10)))
  (or
    (is-eq status "active")
    (is-eq status "paused")
    (is-eq status "completed")
  )
)

;; Validate activity type
(define-private (is-valid-activity-type (activity-type (string-ascii 20)))
  (or
    (is-eq activity-type "coding")
    (is-eq activity-type "research")
    (is-eq activity-type "meeting")
    (is-eq activity-type "writing")
    (is-eq activity-type "debugging")
    (is-eq activity-type "review")
  )
)

;; Check if session exists
(define-private (session-exists (session-id uint))
  (is-some (map-get? sessions { session-id: session-id }))
)

;; Check if user owns session
(define-private (is-session-owner (session-id uint) (user principal))
  (match (map-get? sessions { session-id: session-id })
    session-data (is-eq (get owner session-data) user)
    false
  )
)

;; Check if session is active
(define-private (is-session-active (session-id uint))
  (match (map-get? sessions { session-id: session-id })
    session-data (is-eq (get status session-data) "active")
    false
  )
)

;; Get current timestamp
(define-private (get-timestamp)
  stacks-block-height
)

;; Calculate session duration
(define-private (calculate-duration (start uint) (end uint))
  (if (> end start)
    (- end start)
    u0
  )
)

;; Public Functions

;; Create a new work session
(define-public (create-session
  (title (string-utf8 200))
  (tags (list 10 (string-ascii 30)))
)
  (let
    (
      (new-session-id (+ (var-get session-counter) u1))
    )
    ;; Validate inputs
    (asserts! (> (len title) u0) err-empty-title)
    (asserts! (<= (len tags) u10) err-too-many-tags)
    
    ;; Create session
    (map-set sessions
      { session-id: new-session-id }
      {
        owner: tx-sender,
        title: title,
        start-time: (get-timestamp),
        end-time: none,
        tags: tags,
        status: "active",
        activity-count: u0
      }
    )
    
    ;; Index by owner
    (map-set owner-sessions
      { owner: tx-sender, session-id: new-session-id }
      { exists: true }
    )
    
    ;; Initialize replay config
    (map-set replay-configs
      { session-id: new-session-id }
      {
        time-skip-factor: u10,
        include-breaks: true,
        highlight-key-moments: true
      }
    )
    
    ;; Update counters
    (var-set session-counter new-session-id)
    (var-set total-sessions (+ (var-get total-sessions) u1))
    
    (ok new-session-id)
  )
)

;; Add activity to a session
(define-public (add-activity
  (session-id uint)
  (activity-type (string-ascii 20))
  (description (string-utf8 300))
  (duration uint)
  (context-data (string-utf8 200))
)
  (let
    (
      (new-activity-id (+ (var-get activity-counter) u1))
      (session-data (unwrap! (map-get? sessions { session-id: session-id }) err-not-found))
    )
    ;; Validate
    (asserts! (is-session-owner session-id tx-sender) err-unauthorized)
    (asserts! (is-session-active session-id) err-session-closed)
    (asserts! (is-valid-activity-type activity-type) err-invalid-activity)
    
    ;; Create activity
    (map-set activities
      { activity-id: new-activity-id }
      {
        session-id: session-id,
        activity-type: activity-type,
        description: description,
        timestamp: (get-timestamp),
        duration: duration,
        context-data: context-data
      }
    )
    
    ;; Index by session
    (map-set session-activities
      { session-id: session-id, activity-id: new-activity-id }
      { exists: true }
    )
    
    ;; Update session activity count
    (map-set sessions
      { session-id: session-id }
      (merge session-data { 
        activity-count: (+ (get activity-count session-data) u1)
      })
    )
    
    ;; Update counters
    (var-set activity-counter new-activity-id)
    (var-set total-activities (+ (var-get total-activities) u1))
    
    (ok new-activity-id)
  )
)

;; End a session
(define-public (end-session (session-id uint))
  (let
    (
      (session-data (unwrap! (map-get? sessions { session-id: session-id }) err-not-found))
    )
    (asserts! (is-session-owner session-id tx-sender) err-unauthorized)
    (asserts! (is-session-active session-id) err-session-closed)
    
    (map-set sessions
      { session-id: session-id }
      (merge session-data {
        end-time: (some (get-timestamp)),
        status: "completed"
      })
    )
    
    (ok true)
  )
)

;; Generate scene summary for a session
(define-public (generate-summary
  (session-id uint)
  (summary (string-utf8 500))
  (key-moments (list 5 uint))
)
  (let
    (
      (session-data (unwrap! (map-get? sessions { session-id: session-id }) err-not-found))
      (end-time-val (unwrap! (get end-time session-data) err-session-closed))
      (total-dur (calculate-duration (get start-time session-data) end-time-val))
    )
    (asserts! (is-session-owner session-id tx-sender) err-unauthorized)
    
    (map-set scene-summaries
      { session-id: session-id }
      {
        summary: summary,
        key-moments: key-moments,
        total-duration: total-dur,
        created-at: (get-timestamp)
      }
    )
    
    (ok true)
  )
)

;; Configure replay settings
(define-public (configure-replay
  (session-id uint)
  (time-skip-factor uint)
  (include-breaks bool)
  (highlight-key-moments bool)
)
  (begin
    (asserts! (session-exists session-id) err-not-found)
    (asserts! (is-session-owner session-id tx-sender) err-unauthorized)
    (asserts! (and (>= time-skip-factor u1) (<= time-skip-factor u100)) err-invalid-timeskip)
    
    (map-set replay-configs
      { session-id: session-id }
      {
        time-skip-factor: time-skip-factor,
        include-breaks: include-breaks,
        highlight-key-moments: highlight-key-moments
      }
    )
    
    (ok true)
  )
)

;; Replay a session (returns configuration)
(define-public (replay-session
  (session-id uint)
  (time-skip-factor uint)
)
  (let
    (
      (session-data (unwrap! (map-get? sessions { session-id: session-id }) err-not-found))
    )
    (asserts! (is-session-owner session-id tx-sender) err-unauthorized)
    (asserts! (and (>= time-skip-factor u1) (<= time-skip-factor u100)) err-invalid-timeskip)
    
    ;; Update replay config
    (try! (configure-replay session-id time-skip-factor true true))
    
    (ok {
      session-id: session-id,
      time-skip: time-skip-factor,
      activity-count: (get activity-count session-data)
    })
  )
)

;; Read-Only Functions

;; Get session details
(define-read-only (get-session (session-id uint))
  (ok (map-get? sessions { session-id: session-id }))
)

;; Get activity details
(define-read-only (get-activity (activity-id uint))
  (ok (map-get? activities { activity-id: activity-id }))
)

;; Get scene summary
(define-read-only (get-summary (session-id uint))
  (ok (map-get? scene-summaries { session-id: session-id }))
)

;; Get replay configuration
(define-read-only (get-replay-config (session-id uint))
  (ok (map-get? replay-configs { session-id: session-id }))
)

;; Get total sessions count
(define-read-only (get-total-sessions)
  (ok (var-get total-sessions))
)

;; Get total activities count
(define-read-only (get-total-activities)
  (ok (var-get total-activities))
)

;; Check if session is owned by user
(define-read-only (check-ownership (session-id uint) (user principal))
  (ok (is-session-owner session-id user))
)

;; Get session duration
(define-read-only (get-session-duration (session-id uint))
  (match (map-get? sessions { session-id: session-id })
    session-data
      (match (get end-time session-data)
        end-time-val
          (ok (some (calculate-duration (get start-time session-data) end-time-val)))
        (ok none)
      )
    err-not-found
  )
)

;; Get contract info
(define-read-only (get-contract-info)
  (ok {
    total-sessions: (var-get total-sessions),
    total-activities: (var-get total-activities),
    session-counter: (var-get session-counter),
    activity-counter: (var-get activity-counter)
  })
)

