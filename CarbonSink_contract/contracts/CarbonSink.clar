;; title: CarbonSink
;; version: 1.0.0
;; summary: Direct air capture and carbon removal technology synthetic instrument
;; description: A smart contract for tokenizing carbon credits from direct air capture (DAC)
;; and carbon removal projects. Enables project registration, credit issuance, verification,
;; retirement, and trading of carbon removal credits.

;; traits
;; Note: For mainnet deployment, import the SIP-010 trait with use-trait
;; (use-trait sip-010-trait 'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE.sip-010-trait-ft-standard.sip-010-trait)

;; token definitions
(define-fungible-token carbon-credit)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-project-not-found (err u102))
(define-constant err-project-already-exists (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-project-not-verified (err u106))
(define-constant err-already-verified (err u107))
(define-constant err-invalid-project (err u108))
(define-constant err-credit-already-retired (err u109))
(define-constant err-transfer-failed (err u110))

;; Token metadata
(define-constant token-name "CarbonSink Credit")
(define-constant token-symbol "CSC")
(define-constant token-decimals u6)
(define-constant token-uri (some u"https://carbonsink.io/metadata"))

;; data vars
(define-data-var total-projects uint u0)
(define-data-var total-credits-issued uint u0)
(define-data-var total-credits-retired uint u0)

;; data maps
;; Project registry
(define-map projects
    { project-id: uint }
    {
        owner: principal,
        name: (string-ascii 256),
        location: (string-ascii 256),
        technology: (string-ascii 128),
        capacity-tons-per-year: uint,
        verified: bool,
        verifier: (optional principal),
        credits-issued: uint,
        active: bool,
        created-at: uint
    }
)

;; Credit batches tracking
(define-map credit-batches
    { batch-id: uint }
    {
        project-id: uint,
        amount: uint,
        vintage: uint,
        issued-at: uint,
        verification-standard: (string-ascii 64),
        retired: bool
    }
)

;; Retired credits tracking
(define-map retired-credits
    { owner: principal, batch-id: uint }
    {
        amount: uint,
        retired-at: uint,
        retirement-reason: (string-ascii 256)
    }
)

;; Verifiers registry
(define-map verifiers
    { verifier: principal }
    { authorized: bool, name: (string-ascii 128) }
)

;; Project ownership
(define-map project-owners
    { owner: principal, project-id: uint }
    { authorized: bool }
)

(define-data-var next-batch-id uint u0)

;; SIP-010 Standard Functions

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (or (is-eq tx-sender sender) (is-eq contract-caller sender)) err-not-authorized)
        (try! (ft-transfer? carbon-credit amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

(define-read-only (get-name)
    (ok token-name)
)

(define-read-only (get-symbol)
    (ok token-symbol)
)

(define-read-only (get-decimals)
    (ok token-decimals)
)

(define-read-only (get-balance (account principal))
    (ok (ft-get-balance carbon-credit account))
)

(define-read-only (get-total-supply)
    (ok (ft-get-supply carbon-credit))
)

(define-read-only (get-token-uri)
    token-uri
)

;; Administrative Functions

(define-public (authorize-verifier (verifier principal) (name (string-ascii 128)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set verifiers { verifier: verifier } { authorized: true, name: name }))
    )
)

(define-public (revoke-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set verifiers { verifier: verifier } { authorized: false, name: "" }))
    )
)

;; Project Management Functions

(define-public (register-project
    (name (string-ascii 256))
    (location (string-ascii 256))
    (technology (string-ascii 128))
    (capacity-tons-per-year uint))
    (let
        (
            (project-id (+ (var-get total-projects) u1))
        )
        (asserts! (> capacity-tons-per-year u0) err-invalid-amount)
        (asserts! (is-none (map-get? projects { project-id: project-id })) err-project-already-exists)

        (map-set projects
            { project-id: project-id }
            {
                owner: tx-sender,
                name: name,
                location: location,
                technology: technology,
                capacity-tons-per-year: capacity-tons-per-year,
                verified: false,
                verifier: none,
                credits-issued: u0,
                active: true,
                created-at: stacks-block-height
            }
        )

        (map-set project-owners
            { owner: tx-sender, project-id: project-id }
            { authorized: true }
        )

        (var-set total-projects project-id)
        (ok project-id)
    )
)

(define-public (verify-project (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
            (verifier-info (unwrap! (map-get? verifiers { verifier: tx-sender }) err-not-authorized))
        )
        (asserts! (get authorized verifier-info) err-not-authorized)
        (asserts! (not (get verified project)) err-already-verified)

        (ok (map-set projects
            { project-id: project-id }
            (merge project {
                verified: true,
                verifier: (some tx-sender)
            })
        ))
    )
)

;; Credit Issuance Functions

(define-public (issue-credits
    (project-id uint)
    (amount uint)
    (vintage uint)
    (verification-standard (string-ascii 64)))
    (let
        (
            (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
            (batch-id (+ (var-get next-batch-id) u1))
            (project-owner (get owner project))
        )
        (asserts! (get verified project) err-project-not-verified)
        (asserts! (get active project) err-invalid-project)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (is-eq tx-sender project-owner) err-not-authorized)

        ;; Mint tokens to project owner
        (try! (ft-mint? carbon-credit amount project-owner))

        ;; Record batch
        (map-set credit-batches
            { batch-id: batch-id }
            {
                project-id: project-id,
                amount: amount,
                vintage: vintage,
                issued-at: stacks-block-height,
                verification-standard: verification-standard,
                retired: false
            }
        )

        ;; Update project stats
        (map-set projects
            { project-id: project-id }
            (merge project {
                credits-issued: (+ (get credits-issued project) amount)
            })
        )

        ;; Update global stats
        (var-set next-batch-id batch-id)
        (var-set total-credits-issued (+ (var-get total-credits-issued) amount))

        (ok batch-id)
    )
)

;; Credit Retirement Functions

(define-public (retire-credits
    (batch-id uint)
    (amount uint)
    (reason (string-ascii 256)))
    (let
        (
            (batch (unwrap! (map-get? credit-batches { batch-id: batch-id }) err-project-not-found))
            (user-balance (ft-get-balance carbon-credit tx-sender))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= user-balance amount) err-insufficient-balance)
        (asserts! (not (get retired batch)) err-credit-already-retired)

        ;; Burn tokens
        (try! (ft-burn? carbon-credit amount tx-sender))

        ;; Record retirement
        (map-set retired-credits
            { owner: tx-sender, batch-id: batch-id }
            {
                amount: amount,
                retired-at: stacks-block-height,
                retirement-reason: reason
            }
        )

        ;; Update global stats
        (var-set total-credits-retired (+ (var-get total-credits-retired) amount))

        (ok true)
    )
)

;; Read-only Functions

(define-read-only (get-project (project-id uint))
    (map-get? projects { project-id: project-id })
)

(define-read-only (get-credit-batch (batch-id uint))
    (map-get? credit-batches { batch-id: batch-id })
)

(define-read-only (get-retired-credits (owner principal) (batch-id uint))
    (map-get? retired-credits { owner: owner, batch-id: batch-id })
)

(define-read-only (is-verifier (verifier principal))
    (match (map-get? verifiers { verifier: verifier })
        verifier-info (get authorized verifier-info)
        false
    )
)

(define-read-only (is-project-owner (owner principal) (project-id uint))
    (match (map-get? project-owners { owner: owner, project-id: project-id })
        ownership (get authorized ownership)
        false
    )
)

(define-read-only (get-total-projects)
    (ok (var-get total-projects))
)

(define-read-only (get-total-credits-issued)
    (ok (var-get total-credits-issued))
)

(define-read-only (get-total-credits-retired)
    (ok (var-get total-credits-retired))
)

(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; Initialize contract
(begin
    ;; Contract owner is automatically authorized as first verifier
    (map-set verifiers
        { verifier: contract-owner }
        { authorized: true, name: "Contract Administrator" }
    )
)
