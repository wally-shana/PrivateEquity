;; title: PrivateEquity
;; version: 1.0.0
;; summary: Multi-signature wallet for PE funds requiring multiple general partner approvals
;; description: This contract implements a multi-sig wallet where transactions require
;;              approval from a minimum number of general partners before execution.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-gp (err u101))
(define-constant err-already-gp (err u102))
(define-constant err-invalid-threshold (err u103))
(define-constant err-tx-not-found (err u104))
(define-constant err-already-approved (err u105))
(define-constant err-already-executed (err u106))
(define-constant err-insufficient-approvals (err u107))
(define-constant err-tx-expired (err u108))
(define-constant err-insufficient-balance (err u109))
(define-constant err-invalid-amount (err u110))
(define-constant err-gp-not-found (err u111))

;; data vars
(define-data-var approval-threshold uint u2)
(define-data-var transaction-nonce uint u0)
(define-data-var gp-count uint u0)

;; data maps
;; Track general partners
(define-map general-partners principal bool)

;; Transaction structure
(define-map transactions
  uint
  {
    recipient: principal,
    amount: uint,
    memo: (string-utf8 256),
    approvals: uint,
    executed: bool,
    created-at: uint,
    created-by: principal
  }
)

;; Track which GPs have approved which transactions
(define-map transaction-approvals
  {tx-id: uint, approver: principal}
  bool
)

;; private functions

;; Check if caller is a general partner
(define-private (is-general-partner (address principal))
  (default-to false (map-get? general-partners address))
)

;; Check if caller is contract owner
(define-private (is-owner (address principal))
  (is-eq address contract-owner)
)

;; read only functions

;; Get approval threshold
(define-read-only (get-approval-threshold)
  (ok (var-get approval-threshold))
)

;; Get GP count
(define-read-only (get-gp-count)
  (ok (var-get gp-count))
)

;; Get transaction nonce
(define-read-only (get-transaction-nonce)
  (ok (var-get transaction-nonce))
)

;; Check if address is a GP
(define-read-only (check-is-gp (address principal))
  (ok (is-general-partner address))
)

;; Get transaction details
(define-read-only (get-transaction (tx-id uint))
  (ok (map-get? transactions tx-id))
)

;; Check if a GP has approved a transaction
(define-read-only (has-approved (tx-id uint) (approver principal))
  (ok (default-to false (map-get? transaction-approvals {tx-id: tx-id, approver: approver})))
)

;; Get contract balance
(define-read-only (get-balance)
  (ok (stx-get-balance (as-contract tx-sender)))
)

;; public functions

;; Initialize contract with initial GPs
(define-public (add-general-partner (new-gp principal))
  (begin
    (asserts! (is-owner tx-sender) err-owner-only)
    (asserts! (not (is-general-partner new-gp)) err-already-gp)
    (map-set general-partners new-gp true)
    (var-set gp-count (+ (var-get gp-count) u1))
    (ok true)
  )
)

;; Remove a general partner
(define-public (remove-general-partner (gp principal))
  (begin
    (asserts! (is-owner tx-sender) err-owner-only)
    (asserts! (is-general-partner gp) err-gp-not-found)
    (asserts! (> (var-get gp-count) (var-get approval-threshold)) err-invalid-threshold)
    (map-delete general-partners gp)
    (var-set gp-count (- (var-get gp-count) u1))
    (ok true)
  )
)

;; Update approval threshold
(define-public (set-approval-threshold (new-threshold uint))
  (begin
    (asserts! (is-owner tx-sender) err-owner-only)
    (asserts! (and (> new-threshold u0) (<= new-threshold (var-get gp-count))) err-invalid-threshold)
    (var-set approval-threshold new-threshold)
    (ok true)
  )
)

;; Deposit STX to the contract
(define-public (deposit (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (ok true)
  )
)

;; Submit a new transaction proposal
(define-public (submit-transaction (recipient principal) (amount uint) (memo (string-utf8 256)))
  (let
    (
      (tx-id (var-get transaction-nonce))
    )
    (asserts! (is-general-partner tx-sender) err-not-gp)
    (asserts! (> amount u0) err-invalid-amount)

    ;; Create the transaction
    (map-set transactions tx-id
      {
        recipient: recipient,
        amount: amount,
        memo: memo,
        approvals: u0,
        executed: false,
        created-at: stacks-block-height,
        created-by: tx-sender
      }
    )

    ;; Increment nonce
    (var-set transaction-nonce (+ tx-id u1))

    (ok tx-id)
  )
)

;; Approve a transaction
(define-public (approve-transaction (tx-id uint))
  (let
    (
      (tx (unwrap! (map-get? transactions tx-id) err-tx-not-found))
      (already-approved (default-to false (map-get? transaction-approvals {tx-id: tx-id, approver: tx-sender})))
    )
    (asserts! (is-general-partner tx-sender) err-not-gp)
    (asserts! (not already-approved) err-already-approved)
    (asserts! (not (get executed tx)) err-already-executed)

    ;; Record approval
    (map-set transaction-approvals {tx-id: tx-id, approver: tx-sender} true)

    ;; Update approval count
    (map-set transactions tx-id
      (merge tx {approvals: (+ (get approvals tx) u1)})
    )

    (ok true)
  )
)

;; Execute a transaction after sufficient approvals
(define-public (execute-transaction (tx-id uint))
  (let
    (
      (tx (unwrap! (map-get? transactions tx-id) err-tx-not-found))
      (threshold (var-get approval-threshold))
    )
    (asserts! (is-general-partner tx-sender) err-not-gp)
    (asserts! (not (get executed tx)) err-already-executed)
    (asserts! (>= (get approvals tx) threshold) err-insufficient-approvals)

    ;; Mark as executed
    (map-set transactions tx-id
      (merge tx {executed: true})
    )

    ;; Transfer STX
    (try! (as-contract (stx-transfer? (get amount tx) tx-sender (get recipient tx))))

    (ok true)
  )
)

;; Revoke approval (before execution)
(define-public (revoke-approval (tx-id uint))
  (let
    (
      (tx (unwrap! (map-get? transactions tx-id) err-tx-not-found))
      (has-approved (default-to false (map-get? transaction-approvals {tx-id: tx-id, approver: tx-sender})))
    )
    (asserts! (is-general-partner tx-sender) err-not-gp)
    (asserts! has-approved err-already-approved)
    (asserts! (not (get executed tx)) err-already-executed)

    ;; Remove approval
    (map-delete transaction-approvals {tx-id: tx-id, approver: tx-sender})

    ;; Update approval count
    (map-set transactions tx-id
      (merge tx {approvals: (- (get approvals tx) u1)})
    )

    (ok true)
  )
)
