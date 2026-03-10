;; AudioBookX Platform - Blockchain Audiobook Distribution System
;; A decentralized platform for audiobook distribution with transparent author earnings

;; Constants for error handling
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-AUDIOBOOK-NOT-FOUND (err u101))
(define-constant ERR-AUDIOBOOK-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-PRICE (err u103))
(define-constant ERR-INVALID-DURATION (err u104))
(define-constant ERR-ALREADY-PURCHASED (err u105))
(define-constant ERR-INSUFFICIENT-FUNDS (err u106))
(define-constant ERR-NO-EARNINGS (err u107))
(define-constant ERR-AUDIOBOOK-INACTIVE (err u108))
(define-constant ERR-INVALID-RATING (err u109))
(define-constant ERR-TRANSFER-FAILED (err u110))
(define-constant ERR-INVALID-INPUT (err u111))
(define-constant ERR-NOT-OWNER (err u112))
(define-constant ERR-ALREADY-REVIEWED (err u113))
(define-constant ERR-NOT-PURCHASED (err u114))

;; Platform constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-TITLE-LENGTH u200)
(define-constant MAX-DESCRIPTION-LENGTH u1000)
(define-constant MIN-PRICE u1000000) ;; 1 STX minimum
(define-constant MAX-RATING u5)
(define-constant MIN-RATING u1)

;; Data variables for platform statistics
(define-data-var total-audiobooks uint u0)
(define-data-var total-purchases uint u0)
(define-data-var total-revenue uint u0)
(define-data-var audiobook-counter uint u0)

;; Data map for audiobook records
(define-map audiobooks
  { audiobook-id: uint }
  {
    author: principal,
    title: (string-ascii 200),
    description: (string-ascii 1000),
    duration-seconds: uint,
    price: uint,
    total-purchases: uint,
    total-revenue: uint,
    is-active: bool,
    created-at: uint,
    updated-at: uint
  }
)

;; Data map for purchase records
(define-map purchases
  { listener: principal, audiobook-id: uint }
  {
    purchased-at: uint,
    amount-paid: uint,
    is-active: bool
  }
)

;; Data map for author earnings
(define-map author-earnings
  { author: principal }
  {
    total-earned: uint,
    withdrawn: uint,
    available: uint,
    audiobook-count: uint
  }
)

;; Data map for audiobook reviews
(define-map reviews
  { listener: principal, audiobook-id: uint }
  {
    rating: uint,
    review-text: (string-ascii 500),
    reviewed-at: uint
  }
)

;; Data map for audiobook ratings aggregation
(define-map audiobook-ratings
  { audiobook-id: uint }
  {
    total-ratings: uint,
    sum-ratings: uint,
    average-rating: uint
  }
)

;; Data map to track author's audiobooks
(define-map author-audiobooks
  { author: principal, audiobook-id: uint }
  { exists: bool }
)

;; Read-only functions

;; Get audiobook details
(define-read-only (get-audiobook (audiobook-id uint))
  (map-get? audiobooks { audiobook-id: audiobook-id })
)

;; Get purchase record
(define-read-only (get-purchase (listener principal) (audiobook-id uint))
  (map-get? purchases { listener: listener, audiobook-id: audiobook-id })
)

;; Check if listener has access to audiobook
(define-read-only (has-access (listener principal) (audiobook-id uint))
  (match (map-get? purchases { listener: listener, audiobook-id: audiobook-id })
    purchase (get is-active purchase)
    false
  )
)

;; Get author earnings
(define-read-only (get-author-earnings (author principal))
  (map-get? author-earnings { author: author })
)

;; Get available earnings for withdrawal
(define-read-only (get-available-earnings (author principal))
  (match (map-get? author-earnings { author: author })
    earnings (ok (get available earnings))
    (ok u0)
  )
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-audiobooks: (var-get total-audiobooks),
    total-purchases: (var-get total-purchases),
    total-revenue: (var-get total-revenue)
  }
)

;; Get audiobook rating
(define-read-only (get-audiobook-rating (audiobook-id uint))
  (map-get? audiobook-ratings { audiobook-id: audiobook-id })
)

;; Get review
(define-read-only (get-review (listener principal) (audiobook-id uint))
  (map-get? reviews { listener: listener, audiobook-id: audiobook-id })
)

;; Check if audiobook exists
(define-read-only (audiobook-exists (audiobook-id uint))
  (is-some (map-get? audiobooks { audiobook-id: audiobook-id }))
)

;; Get total audiobooks by author
(define-read-only (get-author-audiobook-count (author principal))
  (match (map-get? author-earnings { author: author })
    earnings (ok (get audiobook-count earnings))
    (ok u0)
  )
)

;; Public functions

;; Register a new audiobook
(define-public (register-audiobook 
    (title (string-ascii 200))
    (description (string-ascii 1000))
    (duration-seconds uint)
    (price uint))
  (let
    (
      (new-id (+ (var-get audiobook-counter) u1))
      (author tx-sender)
    )
    ;; Validate inputs
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    (asserts! (> duration-seconds u0) ERR-INVALID-DURATION)
    (asserts! (>= price MIN-PRICE) ERR-INVALID-PRICE)
    
    ;; Create audiobook record
    (map-set audiobooks
      { audiobook-id: new-id }
      {
        author: author,
        title: title,
        description: description,
        duration-seconds: duration-seconds,
        price: price,
        total-purchases: u0,
        total-revenue: u0,
        is-active: true,
        created-at: burn-block-height,
        updated-at: burn-block-height
      }
    )
    
    ;; Track author's audiobook
    (map-set author-audiobooks
      { author: author, audiobook-id: new-id }
      { exists: true }
    )
    
    ;; Initialize audiobook ratings
    (map-set audiobook-ratings
      { audiobook-id: new-id }
      {
        total-ratings: u0,
        sum-ratings: u0,
        average-rating: u0
      }
    )
    
    ;; Update author earnings record
    (match (map-get? author-earnings { author: author })
      existing-earnings
        (map-set author-earnings
          { author: author }
          (merge existing-earnings { audiobook-count: (+ (get audiobook-count existing-earnings) u1) })
        )
      (map-set author-earnings
        { author: author }
        {
          total-earned: u0,
          withdrawn: u0,
          available: u0,
          audiobook-count: u1
        }
      )
    )
    
    ;; Update counters
    (var-set audiobook-counter new-id)
    (var-set total-audiobooks (+ (var-get total-audiobooks) u1))
    
    (ok new-id)
  )
)

;; Purchase an audiobook
(define-public (purchase-audiobook (audiobook-id uint))
  (let
    (
      (listener tx-sender)
      (audiobook (unwrap! (map-get? audiobooks { audiobook-id: audiobook-id }) ERR-AUDIOBOOK-NOT-FOUND))
      (price (get price audiobook))
      (author (get author audiobook))
    )
    ;; Validate audiobook is active
    (asserts! (get is-active audiobook) ERR-AUDIOBOOK-INACTIVE)
    
    ;; Check if already purchased
    (asserts! (is-none (map-get? purchases { listener: listener, audiobook-id: audiobook-id })) ERR-ALREADY-PURCHASED)
    
    ;; Transfer STX from listener to contract
    (try! (stx-transfer? price listener (as-contract tx-sender)))
    
    ;; Create purchase record
    (map-set purchases
      { listener: listener, audiobook-id: audiobook-id }
      {
        purchased-at: burn-block-height,
        amount-paid: price,
        is-active: true
      }
    )
    
    ;; Update audiobook statistics
    (map-set audiobooks
      { audiobook-id: audiobook-id }
      (merge audiobook {
        total-purchases: (+ (get total-purchases audiobook) u1),
        total-revenue: (+ (get total-revenue audiobook) price),
        updated-at: burn-block-height
      })
    )
    
    ;; Update author earnings
    (match (map-get? author-earnings { author: author })
      existing-earnings
        (map-set author-earnings
          { author: author }
          {
            total-earned: (+ (get total-earned existing-earnings) price),
            withdrawn: (get withdrawn existing-earnings),
            available: (+ (get available existing-earnings) price),
            audiobook-count: (get audiobook-count existing-earnings)
          }
        )
      (map-set author-earnings
        { author: author }
        {
          total-earned: price,
          withdrawn: u0,
          available: price,
          audiobook-count: u0
        }
      )
    )
    
    ;; Update platform statistics
    (var-set total-purchases (+ (var-get total-purchases) u1))
    (var-set total-revenue (+ (var-get total-revenue) price))
    
    (ok true)
  )
)

;; Withdraw author earnings
(define-public (withdraw-earnings)
  (let
    (
      (author tx-sender)
      (earnings (unwrap! (map-get? author-earnings { author: author }) ERR-NO-EARNINGS))
      (available (get available earnings))
    )
    ;; Check if there are earnings to withdraw
    (asserts! (> available u0) ERR-NO-EARNINGS)
    
    ;; Transfer STX from contract to author
    (try! (as-contract (stx-transfer? available tx-sender author)))
    
    ;; Update author earnings
    (map-set author-earnings
      { author: author }
      {
        total-earned: (get total-earned earnings),
        withdrawn: (+ (get withdrawn earnings) available),
        available: u0,
        audiobook-count: (get audiobook-count earnings)
      }
    )
    
    (ok available)
  )
)

;; Update audiobook price
(define-public (update-price (audiobook-id uint) (new-price uint))
  (let
    (
      (audiobook (unwrap! (map-get? audiobooks { audiobook-id: audiobook-id }) ERR-AUDIOBOOK-NOT-FOUND))
      (author (get author audiobook))
    )
    ;; Verify caller is the author
    (asserts! (is-eq tx-sender author) ERR-NOT-AUTHORIZED)
    
    ;; Validate new price
    (asserts! (>= new-price MIN-PRICE) ERR-INVALID-PRICE)
    
    ;; Update audiobook
    (map-set audiobooks
      { audiobook-id: audiobook-id }
      (merge audiobook {
        price: new-price,
        updated-at: burn-block-height
      })
    )
    
    (ok true)
  )
)

;; Update audiobook details
(define-public (update-audiobook-details
    (audiobook-id uint)
    (title (string-ascii 200))
    (description (string-ascii 1000)))
  (let
    (
      (audiobook (unwrap! (map-get? audiobooks { audiobook-id: audiobook-id }) ERR-AUDIOBOOK-NOT-FOUND))
      (author (get author audiobook))
    )
    ;; Verify caller is the author
    (asserts! (is-eq tx-sender author) ERR-NOT-AUTHORIZED)
    
    ;; Validate inputs
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    
    ;; Update audiobook
    (map-set audiobooks
      { audiobook-id: audiobook-id }
      (merge audiobook {
        title: title,
        description: description,
        updated-at: burn-block-height
      })
    )
    
    (ok true)
  )
)

;; Toggle audiobook active status
(define-public (toggle-audiobook-status (audiobook-id uint))
  (let
    (
      (audiobook (unwrap! (map-get? audiobooks { audiobook-id: audiobook-id }) ERR-AUDIOBOOK-NOT-FOUND))
      (author (get author audiobook))
      (current-status (get is-active audiobook))
    )
    ;; Verify caller is the author
    (asserts! (is-eq tx-sender author) ERR-NOT-AUTHORIZED)
    
    ;; Toggle status
    (map-set audiobooks
      { audiobook-id: audiobook-id }
      (merge audiobook {
        is-active: (not current-status),
        updated-at: burn-block-height
      })
    )
    
    (ok (not current-status))
  )
)

;; Submit a review for an audiobook
(define-public (submit-review
    (audiobook-id uint)
    (rating uint)
    (review-text (string-ascii 500)))
  (let
    (
      (listener tx-sender)
      (audiobook (unwrap! (map-get? audiobooks { audiobook-id: audiobook-id }) ERR-AUDIOBOOK-NOT-FOUND))
      (purchase (unwrap! (map-get? purchases { listener: listener, audiobook-id: audiobook-id }) ERR-NOT-PURCHASED))
      (current-ratings (unwrap! (map-get? audiobook-ratings { audiobook-id: audiobook-id }) ERR-AUDIOBOOK-NOT-FOUND))
    )
    ;; Validate rating
    (asserts! (and (>= rating MIN-RATING) (<= rating MAX-RATING)) ERR-INVALID-RATING)
    
    ;; Check if listener has purchased the audiobook
    (asserts! (get is-active purchase) ERR-NOT-PURCHASED)
    
    ;; Check if already reviewed
    (asserts! (is-none (map-get? reviews { listener: listener, audiobook-id: audiobook-id })) ERR-ALREADY-REVIEWED)
    
    ;; Create review
    (map-set reviews
      { listener: listener, audiobook-id: audiobook-id }
      {
        rating: rating,
        review-text: review-text,
        reviewed-at: burn-block-height
      }
    )
    
    ;; Update aggregated ratings
    (let
      (
        (new-total (+ (get total-ratings current-ratings) u1))
        (new-sum (+ (get sum-ratings current-ratings) rating))
      )
      (map-set audiobook-ratings
        { audiobook-id: audiobook-id }
        {
          total-ratings: new-total,
          sum-ratings: new-sum,
          average-rating: (/ new-sum new-total)
        }
      )
    )
    
    (ok true)
  )
)

;; Gift an audiobook to another user
(define-public (gift-audiobook (audiobook-id uint) (recipient principal))
  (let
    (
      (gifter tx-sender)
      (audiobook (unwrap! (map-get? audiobooks { audiobook-id: audiobook-id }) ERR-AUDIOBOOK-NOT-FOUND))
      (price (get price audiobook))
      (author (get author audiobook))
    )
    ;; Validate audiobook is active
    (asserts! (get is-active audiobook) ERR-AUDIOBOOK-INACTIVE)
    
    ;; Check recipient doesn't already own it
    (asserts! (is-none (map-get? purchases { listener: recipient, audiobook-id: audiobook-id })) ERR-ALREADY-PURCHASED)
    
    ;; Transfer STX from gifter to contract
    (try! (stx-transfer? price gifter (as-contract tx-sender)))
    
    ;; Create purchase record for recipient
    (map-set purchases
      { listener: recipient, audiobook-id: audiobook-id }
      {
        purchased-at: burn-block-height,
        amount-paid: price,
        is-active: true
      }
    )
    
    ;; Update audiobook statistics
    (map-set audiobooks
      { audiobook-id: audiobook-id }
      (merge audiobook {
        total-purchases: (+ (get total-purchases audiobook) u1),
        total-revenue: (+ (get total-revenue audiobook) price),
        updated-at: burn-block-height
      })
    )
    
    ;; Update author earnings
    (match (map-get? author-earnings { author: author })
      existing-earnings
        (map-set author-earnings
          { author: author }
          {
            total-earned: (+ (get total-earned existing-earnings) price),
            withdrawn: (get withdrawn existing-earnings),
            available: (+ (get available existing-earnings) price),
            audiobook-count: (get audiobook-count existing-earnings)
          }
        )
      true
    )
    
    ;; Update platform statistics
    (var-set total-purchases (+ (var-get total-purchases) u1))
    (var-set total-revenue (+ (var-get total-revenue) price))
    
    (ok true)
  )
)

;; title: audiobookx-platform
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

