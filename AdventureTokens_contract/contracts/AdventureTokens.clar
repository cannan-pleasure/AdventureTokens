
;; title: AdventureTokens
;; version: 1.0.0
;; summary: A token reward distribution smart contract for tourism activity participation rewards
;; description: This contract manages the distribution of Adventure Tokens (ADV) as rewards 
;;              for participating in tourism activities. Users can earn tokens by completing 
;;              verified activities, and activity providers can distribute rewards.

;; traits
;; SIP-010 compliant fungible token (trait implementation can be added later if needed)

;; token definitions
(define-fungible-token adventure-token u1000000000) ;; 1 billion max supply with 6 decimals

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-activity-not-found (err u103))
(define-constant err-activity-already-completed (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-activity-provider-not-authorized (err u106))
(define-constant token-name "Adventure Token")
(define-constant token-symbol "ADV")
(define-constant token-decimals u6)

;; data vars
(define-data-var token-uri (optional (string-utf8 256)) none)
(define-data-var total-activities uint u0)

;; data maps
(define-map activity-providers principal bool)
(define-map activities 
  uint 
  {
    name: (string-utf8 50),
    reward-amount: uint,
    provider: principal,
    active: bool
  }
)
(define-map user-activity-completions 
  {user: principal, activity-id: uint} 
  {completed: bool, timestamp: uint}
)
(define-map user-total-rewards principal uint)

;; public functions

;; SIP-010 Standard Functions
(define-public (transfer (amount uint) (from principal) (to principal) (memo (optional (buff 34))))
  (begin
    (asserts! (or (is-eq from tx-sender) (is-eq from contract-caller)) err-not-token-owner)
    (ft-transfer? adventure-token amount from to)
  )
)

(define-public (get-name)
  (ok token-name)
)

(define-public (get-symbol)
  (ok token-symbol)
)

(define-public (get-decimals)
  (ok token-decimals)
)

(define-public (get-balance (user principal))
  (ok (ft-get-balance adventure-token user))
)

(define-public (get-total-supply)
  (ok (ft-get-supply adventure-token))
)

(define-public (get-token-uri)
  (ok (var-get token-uri))
)

(define-public (set-token-uri (new-uri (optional (string-utf8 256))))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set token-uri new-uri))
  )
)

;; Activity Provider Management
(define-public (add-activity-provider (provider principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set activity-providers provider true))
  )
)

(define-public (remove-activity-provider (provider principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete activity-providers provider))
  )
)

;; Activity Management
(define-public (create-activity (name (string-utf8 50)) (reward-amount uint))
  (let 
    (
      (activity-id (+ (var-get total-activities) u1))
      (is-authorized (default-to false (map-get? activity-providers tx-sender)))
    )
    (asserts! (or (is-eq tx-sender contract-owner) is-authorized) err-activity-provider-not-authorized)
    (asserts! (> reward-amount u0) err-invalid-amount)
    
    (map-set activities activity-id 
      {
        name: name,
        reward-amount: reward-amount,
        provider: tx-sender,
        active: true
      }
    )
    (var-set total-activities activity-id)
    (ok activity-id)
  )
)

(define-public (deactivate-activity (activity-id uint))
  (let 
    (
      (activity (unwrap! (map-get? activities activity-id) err-activity-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get provider activity))) err-activity-provider-not-authorized)
    
    (ok (map-set activities activity-id (merge activity {active: false})))
  )
)

;; Reward Distribution
(define-public (complete-activity (user principal) (activity-id uint))
  (let 
    (
      (activity (unwrap! (map-get? activities activity-id) err-activity-not-found))
      (completion-key {user: user, activity-id: activity-id})
      (completion-data (map-get? user-activity-completions completion-key))
      (already-completed (match completion-data 
                           some-data (get completed some-data)
                           false))
      (is-authorized (default-to false (map-get? activity-providers tx-sender)))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get provider activity)) is-authorized) err-activity-provider-not-authorized)
    (asserts! (get active activity) err-activity-not-found)
    (asserts! (not already-completed) err-activity-already-completed)
    
    ;; Mark activity as completed
    (map-set user-activity-completions completion-key 
      {completed: true, timestamp: block-height}
    )
    
    ;; Update user total rewards
    (map-set user-total-rewards user 
      (+ (default-to u0 (map-get? user-total-rewards user)) (get reward-amount activity))
    )
    
    ;; Mint and transfer reward tokens
    (try! (ft-mint? adventure-token (get reward-amount activity) user))
    
    (ok (get reward-amount activity))
  )
)

(define-public (mint-tokens (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ft-mint? adventure-token amount recipient)
  )
)

;; read only functions
(define-read-only (is-activity-provider (provider principal))
  (default-to false (map-get? activity-providers provider))
)

(define-read-only (get-activity (activity-id uint))
  (map-get? activities activity-id)
)

(define-read-only (has-completed-activity (user principal) (activity-id uint))
  (match (map-get? user-activity-completions {user: user, activity-id: activity-id})
    some-data (get completed some-data)
    false)
)

(define-read-only (get-user-total-rewards (user principal))
  (default-to u0 (map-get? user-total-rewards user))
)

(define-read-only (get-total-activities)
  (var-get total-activities)
)

(define-read-only (get-activity-completion-timestamp (user principal) (activity-id uint))
  (match (map-get? user-activity-completions {user: user, activity-id: activity-id})
    some-data (some (get timestamp some-data))
    none)
)

;; private functions
;; (No private functions needed for this implementation)

