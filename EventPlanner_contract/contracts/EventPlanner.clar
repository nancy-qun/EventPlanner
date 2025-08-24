
;; title: EventPlanner
;; version: 1.0.0
;; summary: A voting system smart contract for community event planning and selection
;; description: This contract allows users to propose events, vote on them, and track community preferences for event planning

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_EVENT_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_VOTED (err u102))
(define-constant ERR_VOTING_CLOSED (err u103))
(define-constant ERR_INVALID_EVENT_ID (err u104))
(define-constant ERR_EVENT_ALREADY_EXISTS (err u105))

;; data vars
(define-data-var next-event-id uint u1)
(define-data-var total-events uint u0)

;; data maps
;; Event structure: {title, description, proposer, vote-count, is-active, block-height}
(define-map events
  uint
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    vote-count: uint,
    is-active: bool,
    block-height: uint
  }
)

;; Track who voted for which event
(define-map votes
  {event-id: uint, voter: principal}
  bool
)

;; Track user's vote history
(define-map user-votes
  principal
  (list 50 uint)
)

;; public functions

;; Propose a new event
(define-public (propose-event (title (string-ascii 100)) (description (string-ascii 500)))
  (let 
    (
      (event-id (var-get next-event-id))
    )
    (begin
      ;; Add the event to the events map
      (map-set events event-id {
        title: title,
        description: description,
        proposer: tx-sender,
        vote-count: u0,
        is-active: true,
        block-height: block-height
      })
      ;; Increment counters
      (var-set next-event-id (+ event-id u1))
      (var-set total-events (+ (var-get total-events) u1))
      ;; Return the event ID
      (ok event-id)
    )
  )
)

;; Vote for an event
(define-public (vote-for-event (event-id uint))
  (let 
    (
      (event (unwrap! (map-get? events event-id) ERR_EVENT_NOT_FOUND))
      (vote-key {event-id: event-id, voter: tx-sender})
      (current-votes (default-to (list) (map-get? user-votes tx-sender)))
    )
    (begin
      ;; Check if event exists and is active
      (asserts! (get is-active event) ERR_VOTING_CLOSED)
      ;; Check if user has already voted for this event
      (asserts! (is-none (map-get? votes vote-key)) ERR_ALREADY_VOTED)
      ;; Record the vote
      (map-set votes vote-key true)
      ;; Update event vote count
      (map-set events event-id (merge event {vote-count: (+ (get vote-count event) u1)}))
      ;; Update user's vote history
      (map-set user-votes tx-sender (unwrap-panic (as-max-len? (append current-votes event-id) u50)))
      (ok true)
    )
  )
)

;; Close voting for an event (only proposer or contract owner)
(define-public (close-event-voting (event-id uint))
  (let 
    (
      (event (unwrap! (map-get? events event-id) ERR_EVENT_NOT_FOUND))
    )
    (begin
      ;; Check authorization
      (asserts! 
        (or 
          (is-eq tx-sender (get proposer event))
          (is-eq tx-sender CONTRACT_OWNER)
        ) 
        ERR_UNAUTHORIZED
      )
      ;; Update event status
      (map-set events event-id (merge event {is-active: false}))
      (ok true)
    )
  )
)

;; Reopen voting for an event (only proposer or contract owner)
(define-public (reopen-event-voting (event-id uint))
  (let 
    (
      (event (unwrap! (map-get? events event-id) ERR_EVENT_NOT_FOUND))
    )
    (begin
      ;; Check authorization
      (asserts! 
        (or 
          (is-eq tx-sender (get proposer event))
          (is-eq tx-sender CONTRACT_OWNER)
        ) 
        ERR_UNAUTHORIZED
      )
      ;; Update event status
      (map-set events event-id (merge event {is-active: true}))
      (ok true)
    )
  )
)

;; read only functions

;; Get event details
(define-read-only (get-event (event-id uint))
  (map-get? events event-id)
)

;; Get total number of events
(define-read-only (get-total-events)
  (var-get total-events)
)

;; Check if a user has voted for a specific event
(define-read-only (has-user-voted (event-id uint) (user principal))
  (is-some (map-get? votes {event-id: event-id, voter: user}))
)

;; Get user's voting history
(define-read-only (get-user-votes (user principal))
  (default-to (list) (map-get? user-votes user))
)

;; Get the next event ID that will be assigned
(define-read-only (get-next-event-id)
  (var-get next-event-id)
)

;; Get event vote count
(define-read-only (get-event-vote-count (event-id uint))
  (match (map-get? events event-id)
    event (some (get vote-count event))
    none
  )
)

;; Check if event voting is active
(define-read-only (is-event-active (event-id uint))
  (match (map-get? events event-id)
    event (some (get is-active event))
    none
  )
)

;; Get event proposer
(define-read-only (get-event-proposer (event-id uint))
  (match (map-get? events event-id)
    event (some (get proposer event))
    none
  )
)

;; private functions

;; Helper function to validate event ID
(define-private (is-valid-event-id (event-id uint))
  (and (>= event-id u1) (< event-id (var-get next-event-id)))
)

