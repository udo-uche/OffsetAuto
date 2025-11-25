;; title: OffsetAuto
;; version: 1.0.0
;; summary: Automatically purchases carbon offsets based on user-defined environmental impact triggers
;; description: This contract allows users to set up automated carbon offset purchases triggered by
;; environmental impact thresholds. Users can configure triggers, deposit funds, and the contract
;; automatically executes offset purchases when conditions are met.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-trigger-not-active (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-unauthorized (err u106))

;; data vars
;;
(define-data-var offset-price-per-ton uint u1000000) ;; Price in micro-STX per ton of CO2
(define-data-var total-offsets-purchased uint u0)
(define-data-var contract-paused bool false)

;; data maps
;;

;; User trigger configurations
(define-map user-triggers
    principal
    {
        active: bool,
        threshold-tons: uint,
        current-impact: uint,
        auto-purchase-amount: uint,
        total-purchased: uint
    }
)

;; User balance for automated purchases
(define-map user-balances
    principal
    uint
)

;; Offset purchase history
(define-map purchase-history
    { user: principal, purchase-id: uint }
    {
        amount-tons: uint,
        cost: uint,
        block-height: uint,
        triggered: bool
    }
)

;; Track purchase IDs per user
(define-map user-purchase-count
    principal
    uint
)

;; public functions
;;

;; Initialize or update a user's trigger configuration
(define-public (set-trigger (threshold-tons uint) (auto-purchase-amount uint))
    (begin
        (asserts! (> threshold-tons u0) err-invalid-amount)
        (asserts! (> auto-purchase-amount u0) err-invalid-amount)
        (ok (map-set user-triggers
            tx-sender
            {
                active: true,
                threshold-tons: threshold-tons,
                current-impact: u0,
                auto-purchase-amount: auto-purchase-amount,
                total-purchased: u0
            }
        ))
    )
)

;; Deactivate a user's trigger
(define-public (deactivate-trigger)
    (let
        (
            (trigger (unwrap! (map-get? user-triggers tx-sender) err-not-found))
        )
        (ok (map-set user-triggers
            tx-sender
            (merge trigger { active: false })
        ))
    )
)

;; Activate a user's trigger
(define-public (activate-trigger)
    (let
        (
            (trigger (unwrap! (map-get? user-triggers tx-sender) err-not-found))
        )
        (ok (map-set user-triggers
            tx-sender
            (merge trigger { active: true })
        ))
    )
)

;; Deposit funds for automated purchases
(define-public (deposit-funds (amount uint))
    (let
        (
            (current-balance (default-to u0 (map-get? user-balances tx-sender)))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (ok (map-set user-balances tx-sender (+ current-balance amount)))
    )
)

;; Withdraw funds from user balance
(define-public (withdraw-funds (amount uint))
    (let
        (
            (current-balance (default-to u0 (map-get? user-balances tx-sender)))
        )
        (asserts! (>= current-balance amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
        (ok (map-set user-balances tx-sender (- current-balance amount)))
    )
)

;; Record environmental impact (tons of CO2)
(define-public (record-impact (impact-tons uint))
    (let
        (
            (trigger (unwrap! (map-get? user-triggers tx-sender) err-not-found))
            (new-impact (+ (get current-impact trigger) impact-tons))
        )
        (asserts! (get active trigger) err-trigger-not-active)
        (map-set user-triggers
            tx-sender
            (merge trigger { current-impact: new-impact })
        )

        ;; Check if threshold is met and trigger purchase
        (if (>= new-impact (get threshold-tons trigger))
            (execute-auto-purchase tx-sender)
            (ok true)
        )
    )
)

;; Manual purchase of carbon offsets
(define-public (purchase-offsets (amount-tons uint))
    (let
        (
            (cost (* amount-tons (var-get offset-price-per-ton)))
            (current-balance (default-to u0 (map-get? user-balances tx-sender)))
            (purchase-id (default-to u0 (map-get? user-purchase-count tx-sender)))
        )
        (asserts! (not (var-get contract-paused)) err-unauthorized)
        (asserts! (> amount-tons u0) err-invalid-amount)
        (asserts! (>= current-balance cost) err-insufficient-balance)

        ;; Deduct from balance
        (map-set user-balances tx-sender (- current-balance cost))

        ;; Record purchase
        (map-set purchase-history
            { user: tx-sender, purchase-id: purchase-id }
            {
                amount-tons: amount-tons,
                cost: cost,
                block-height: stacks-block-height,
                triggered: false
            }
        )

        ;; Increment purchase count
        (map-set user-purchase-count tx-sender (+ purchase-id u1))

        ;; Update total offsets
        (var-set total-offsets-purchased (+ (var-get total-offsets-purchased) amount-tons))

        (ok purchase-id)
    )
)

;; Admin function to set offset price
(define-public (set-offset-price (new-price uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> new-price u0) err-invalid-amount)
        (ok (var-set offset-price-per-ton new-price))
    )
)

;; Admin function to pause/unpause contract
(define-public (set-contract-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set contract-paused paused))
    )
)

;; read only functions
;;

;; Get user's trigger configuration
(define-read-only (get-user-trigger (user principal))
    (map-get? user-triggers user)
)

;; Get user's balance
(define-read-only (get-user-balance (user principal))
    (ok (default-to u0 (map-get? user-balances user)))
)

;; Get purchase history entry
(define-read-only (get-purchase-history (user principal) (purchase-id uint))
    (map-get? purchase-history { user: user, purchase-id: purchase-id })
)

;; Get user's total purchase count
(define-read-only (get-user-purchase-count (user principal))
    (ok (default-to u0 (map-get? user-purchase-count user)))
)

;; Get current offset price per ton
(define-read-only (get-offset-price)
    (ok (var-get offset-price-per-ton))
)

;; Get total offsets purchased through the contract
(define-read-only (get-total-offsets-purchased)
    (ok (var-get total-offsets-purchased))
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
    (ok (var-get contract-paused))
)

;; Calculate cost for given amount of offsets
(define-read-only (calculate-offset-cost (amount-tons uint))
    (ok (* amount-tons (var-get offset-price-per-ton)))
)

;; private functions
;;

;; Execute automatic purchase when trigger is met
(define-private (execute-auto-purchase (user principal))
    (let
        (
            (trigger (unwrap! (map-get? user-triggers user) err-not-found))
            (amount-tons (get auto-purchase-amount trigger))
            (cost (* amount-tons (var-get offset-price-per-ton)))
            (current-balance (default-to u0 (map-get? user-balances user)))
            (purchase-id (default-to u0 (map-get? user-purchase-count user)))
        )
        (asserts! (not (var-get contract-paused)) err-unauthorized)
        (asserts! (>= current-balance cost) err-insufficient-balance)

        ;; Deduct from balance
        (map-set user-balances user (- current-balance cost))

        ;; Reset current impact and increment total purchased
        (map-set user-triggers
            user
            (merge trigger {
                current-impact: u0,
                total-purchased: (+ (get total-purchased trigger) amount-tons)
            })
        )

        ;; Record purchase
        (map-set purchase-history
            { user: user, purchase-id: purchase-id }
            {
                amount-tons: amount-tons,
                cost: cost,
                block-height: stacks-block-height,
                triggered: true
            }
        )

        ;; Increment purchase count
        (map-set user-purchase-count user (+ purchase-id u1))

        ;; Update total offsets
        (var-set total-offsets-purchased (+ (var-get total-offsets-purchased) amount-tons))

        (ok true)
    )
)
