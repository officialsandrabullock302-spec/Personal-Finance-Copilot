;; data-hub.clar
;; Bank sync, categorization, and duplicate merge
;; Handles all financial data aggregation and management

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-TRANSACTION (err u101))
(define-constant ERR-TRANSACTION-NOT-FOUND (err u102))
(define-constant ERR-ACCOUNT-NOT-FOUND (err u103))
(define-constant ERR-DUPLICATE-TRANSACTION (err u104))
(define-constant ERR-INVALID-CATEGORY (err u105))
(define-constant ERR-INVALID-AMOUNT (err u106))
(define-constant ERR-SYNC-FAILED (err u107))

;; Transaction categories
(define-constant CATEGORY-FOOD u1)
(define-constant CATEGORY-TRANSPORTATION u2)
(define-constant CATEGORY-ENTERTAINMENT u3)
(define-constant CATEGORY-UTILITIES u4)
(define-constant CATEGORY-HEALTHCARE u5)
(define-constant CATEGORY-SHOPPING u6)
(define-constant CATEGORY-INCOME u7)
(define-constant CATEGORY-OTHER u8)

;; Data Variables
(define-data-var transaction-nonce uint u0)
(define-data-var account-nonce uint u0)

;; Data Maps

;; Bank account storage
(define-map bank-accounts
    { account-id: uint, owner: principal }
    {
        account-name: (string-ascii 50),
        account-type: (string-ascii 20),
        balance: uint,
        last-sync: uint,
        is-active: bool
    }
)

;; Transaction storage
(define-map transactions
    { tx-id: uint, owner: principal }
    {
        account-id: uint,
        amount: uint,
        category: uint,
        description: (string-ascii 100),
        timestamp: uint,
        merchant: (string-ascii 50),
        is-debit: bool,
        is-duplicate: bool,
        hash: (buff 32)
    }
)

;; Category mapping
(define-map user-categories
    { owner: principal, category-id: uint }
    {
        category-name: (string-ascii 30),
        spending-limit: uint,
        total-spent: uint
    }
)

;; Duplicate detection hash map
(define-map transaction-hashes
    { hash: (buff 32), owner: principal }
    { tx-id: uint, exists: bool }
)

;; Account sync status
(define-map sync-status
    { account-id: uint, owner: principal }
    {
        last-sync-time: uint,
        sync-count: uint,
        last-error: (optional (string-ascii 100))
    }
)

;; Read-only functions

(define-read-only (get-transaction (tx-id uint) (owner principal))
    (map-get? transactions { tx-id: tx-id, owner: owner })
)

(define-read-only (get-account (account-id uint) (owner principal))
    (map-get? bank-accounts { account-id: account-id, owner: owner })
)

(define-read-only (get-category (owner principal) (category-id uint))
    (map-get? user-categories { owner: owner, category-id: category-id })
)

(define-read-only (get-sync-status (account-id uint) (owner principal))
    (map-get? sync-status { account-id: account-id, owner: owner })
)

(define-read-only (check-duplicate (hash (buff 32)) (owner principal))
    (match (map-get? transaction-hashes { hash: hash, owner: owner })
        entry (get exists entry)
        false
    )
)

(define-read-only (get-account-balance (account-id uint) (owner principal))
    (match (get-account account-id owner)
        account (ok (get balance account))
        ERR-ACCOUNT-NOT-FOUND
    )
)

(define-read-only (get-transaction-count)
    (ok (var-get transaction-nonce))
)

(define-read-only (get-account-count)
    (ok (var-get account-nonce))
)

;; Public functions

;; Add a new bank account
(define-public (add-bank-account (account-name (string-ascii 50)) (account-type (string-ascii 20)) (initial-balance uint))
    (let
        (
            (new-account-id (var-get account-nonce))
            (caller tx-sender)
        )
        (map-set bank-accounts
            { account-id: new-account-id, owner: caller }
            {
                account-name: account-name,
                account-type: account-type,
                balance: initial-balance,
                last-sync: stacks-block-height,
                is-active: true
            }
        )
        (map-set sync-status
            { account-id: new-account-id, owner: caller }
            {
                last-sync-time: stacks-block-height,
                sync-count: u0,
                last-error: none
            }
        )
        (var-set account-nonce (+ new-account-id u1))
        (ok new-account-id)
    )
)

;; Add a transaction
(define-public (add-transaction 
    (account-id uint)
    (amount uint)
    (category uint)
    (description (string-ascii 100))
    (merchant (string-ascii 50))
    (is-debit bool)
    (hash (buff 32))
)
    (let
        (
            (new-tx-id (var-get transaction-nonce))
            (caller tx-sender)
        )
        ;; Validate amount
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        
        ;; Validate category
        (asserts! (and (>= category u1) (<= category u8)) ERR-INVALID-CATEGORY)
        
        ;; Check for duplicate
        (asserts! (not (check-duplicate hash caller)) ERR-DUPLICATE-TRANSACTION)
        
        ;; Verify account exists
        (asserts! (is-some (get-account account-id caller)) ERR-ACCOUNT-NOT-FOUND)
        
        ;; Add transaction
        (map-set transactions
            { tx-id: new-tx-id, owner: caller }
            {
                account-id: account-id,
                amount: amount,
                category: category,
                description: description,
                timestamp: stacks-block-height,
                merchant: merchant,
                is-debit: is-debit,
                is-duplicate: false,
                hash: hash
            }
        )
        
        ;; Mark hash as used
        (map-set transaction-hashes
            { hash: hash, owner: caller }
            { tx-id: new-tx-id, exists: true }
        )
        
        ;; Update transaction nonce
        (var-set transaction-nonce (+ new-tx-id u1))
        
        ;; Update account balance
        (try! (update-account-balance account-id amount is-debit caller))
        
        (ok new-tx-id)
    )
)

;; Update transaction category
(define-public (update-transaction-category (tx-id uint) (new-category uint))
    (let
        (
            (caller tx-sender)
            (tx-data (unwrap! (get-transaction tx-id caller) ERR-TRANSACTION-NOT-FOUND))
        )
        ;; Validate category
        (asserts! (and (>= new-category u1) (<= new-category u8)) ERR-INVALID-CATEGORY)
        
        (map-set transactions
            { tx-id: tx-id, owner: caller }
            (merge tx-data { category: new-category })
        )
        (ok true)
    )
)

;; Mark transaction as duplicate
(define-public (mark-duplicate (tx-id uint))
    (let
        (
            (caller tx-sender)
            (tx-data (unwrap! (get-transaction tx-id caller) ERR-TRANSACTION-NOT-FOUND))
        )
        (map-set transactions
            { tx-id: tx-id, owner: caller }
            (merge tx-data { is-duplicate: true })
        )
        (ok true)
    )
)

;; Sync account data
(define-public (sync-account (account-id uint))
    (let
        (
            (caller tx-sender)
            (account-data (unwrap! (get-account account-id caller) ERR-ACCOUNT-NOT-FOUND))
            (current-sync (unwrap! (get-sync-status account-id caller) ERR-SYNC-FAILED))
        )
        ;; Update last sync time
        (map-set bank-accounts
            { account-id: account-id, owner: caller }
            (merge account-data { last-sync: stacks-block-height })
        )
        
        ;; Update sync status
        (map-set sync-status
            { account-id: account-id, owner: caller }
            {
                last-sync-time: stacks-block-height,
                sync-count: (+ (get sync-count current-sync) u1),
                last-error: none
            }
        )
        (ok true)
    )
)

;; Set up category with spending limit
(define-public (setup-category (category-id uint) (category-name (string-ascii 30)) (spending-limit uint))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (and (>= category-id u1) (<= category-id u8)) ERR-INVALID-CATEGORY)
        
        (map-set user-categories
            { owner: caller, category-id: category-id }
            {
                category-name: category-name,
                spending-limit: spending-limit,
                total-spent: u0
            }
        )
        (ok true)
    )
)

;; Deactivate account
(define-public (deactivate-account (account-id uint))
    (let
        (
            (caller tx-sender)
            (account-data (unwrap! (get-account account-id caller) ERR-ACCOUNT-NOT-FOUND))
        )
        (map-set bank-accounts
            { account-id: account-id, owner: caller }
            (merge account-data { is-active: false })
        )
        (ok true)
    )
)

;; Private functions

(define-private (update-account-balance (account-id uint) (amount uint) (is-debit bool) (owner principal))
    (let
        (
            (account-data (unwrap! (get-account account-id owner) ERR-ACCOUNT-NOT-FOUND))
            (current-balance (get balance account-data))
            (new-balance (if is-debit
                (if (>= current-balance amount)
                    (- current-balance amount)
                    u0
                )
                (+ current-balance amount)
            ))
        )
        (map-set bank-accounts
            { account-id: account-id, owner: owner }
            (merge account-data { balance: new-balance })
        )
        (ok new-balance)
    )
)

;; Initialize contract
(begin
    (var-set transaction-nonce u0)
    (var-set account-nonce u0)
)

;; title: data-hub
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

