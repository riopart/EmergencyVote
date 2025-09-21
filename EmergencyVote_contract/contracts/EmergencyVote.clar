
;; title: EmergencyVote
;; version: 1.0.0
;; summary: Emergency response voting system for critical decision-making
;; description: A smart contract that enables authorized voters to participate in emergency response voting

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_VOTE_ALREADY_EXISTS (err u101))
(define-constant ERR_VOTE_NOT_FOUND (err u102))
(define-constant ERR_VOTE_CLOSED (err u103))
(define-constant ERR_ALREADY_VOTED (err u104))
(define-constant ERR_NOT_AUTHORIZED (err u105))
(define-constant ERR_INVALID_DURATION (err u106))

;; data vars
(define-data-var vote-counter uint u0)

;; data maps
;; Map to store vote details
(define-map votes uint {
    title: (string-ascii 100),
    description: (string-ascii 500),
    creator: principal,
    start-block: uint,
    end-block: uint,
    yes-votes: uint,
    no-votes: uint,
    is-active: bool
})

;; Map to track who has voted on which proposal
(define-map user-votes {voter: principal, vote-id: uint} bool)

;; Map to store authorized voters
(define-map authorized-voters principal bool)

;; public functions

;; Initialize contract - authorize the contract owner as first voter
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set authorized-voters CONTRACT_OWNER true)
        (ok true)
    )
)

;; Add an authorized voter (only contract owner can do this)
(define-public (add-authorized-voter (voter principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set authorized-voters voter true)
        (ok true)
    )
)

;; Remove an authorized voter (only contract owner can do this)
(define-public (remove-authorized-voter (voter principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-delete authorized-voters voter)
        (ok true)
    )
)

;; Create a new emergency vote
(define-public (create-vote (title (string-ascii 100)) (description (string-ascii 500)) (duration uint))
    (let
        (
            (vote-id (+ (var-get vote-counter) u1))
            (start-block block-height)
            (end-block (+ block-height duration))
        )
        (asserts! (is-authorized-voter tx-sender) ERR_NOT_AUTHORIZED)
        (asserts! (> duration u0) ERR_INVALID_DURATION)

        (map-set votes vote-id {
            title: title,
            description: description,
            creator: tx-sender,
            start-block: start-block,
            end-block: end-block,
            yes-votes: u0,
            no-votes: u0,
            is-active: true
        })

        (var-set vote-counter vote-id)
        (ok vote-id)
    )
)

;; Cast a vote (true for yes, false for no)
(define-public (cast-vote (vote-id uint) (vote bool))
    (let
        (
            (vote-data (unwrap! (map-get? votes vote-id) ERR_VOTE_NOT_FOUND))
            (has-voted (default-to false (map-get? user-votes {voter: tx-sender, vote-id: vote-id})))
        )
        (asserts! (is-authorized-voter tx-sender) ERR_NOT_AUTHORIZED)
        (asserts! (get is-active vote-data) ERR_VOTE_CLOSED)
        (asserts! (<= block-height (get end-block vote-data)) ERR_VOTE_CLOSED)
        (asserts! (not has-voted) ERR_ALREADY_VOTED)

        ;; Record that user has voted
        (map-set user-votes {voter: tx-sender, vote-id: vote-id} true)

        ;; Update vote counts
        (if vote
            (map-set votes vote-id (merge vote-data {yes-votes: (+ (get yes-votes vote-data) u1)}))
            (map-set votes vote-id (merge vote-data {no-votes: (+ (get no-votes vote-data) u1)}))
        )

        (ok true)
    )
)

;; Close a vote (only creator or contract owner can close)
(define-public (close-vote (vote-id uint))
    (let
        (
            (vote-data (unwrap! (map-get? votes vote-id) ERR_VOTE_NOT_FOUND))
        )
        (asserts! (or (is-eq tx-sender (get creator vote-data))
                     (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)

        (map-set votes vote-id (merge vote-data {is-active: false}))
        (ok true)
    )
)

;; read only functions

;; Check if a user is an authorized voter
(define-read-only (is-authorized-voter (voter principal))
    (default-to false (map-get? authorized-voters voter))
)

;; Get vote details
(define-read-only (get-vote (vote-id uint))
    (map-get? votes vote-id)
)

;; Get vote results
(define-read-only (get-vote-results (vote-id uint))
    (match (map-get? votes vote-id)
        vote-data (ok {
            yes-votes: (get yes-votes vote-data),
            no-votes: (get no-votes vote-data),
            total-votes: (+ (get yes-votes vote-data) (get no-votes vote-data)),
            is-active: (get is-active vote-data),
            has-ended: (> block-height (get end-block vote-data))
        })
        (err ERR_VOTE_NOT_FOUND)
    )
)

;; Check if user has voted on a specific proposal
(define-read-only (has-user-voted (voter principal) (vote-id uint))
    (default-to false (map-get? user-votes {voter: voter, vote-id: vote-id}))
)

;; Get current vote counter
(define-read-only (get-vote-counter)
    (var-get vote-counter)
)

;; Check if vote is still active
(define-read-only (is-vote-active (vote-id uint))
    (match (map-get? votes vote-id)
        vote-data (and
            (get is-active vote-data)
            (<= block-height (get end-block vote-data))
        )
        false
    )
)

;; private functions

;; Get contract owner
(define-read-only (get-contract-owner)
    CONTRACT_OWNER
)
