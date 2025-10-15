;; ==========================================
;; AgroComm Farm Registry Contract
;; ==========================================
;; A comprehensive community farming management system
;; for plot allocation, member management, and harvest tracking

;; ==========================================
;; CONSTANTS AND ERROR CODES
;; ==========================================

;; Contract constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant REGISTRATION_FEE u50000)  ;; 0.05 STX in microSTX
(define-constant PLOT_BASE_FEE u10000)     ;; 0.01 STX base fee per plot
(define-constant HARVEST_FEE u5000)        ;; 0.005 STX per harvest record

;; Error codes
(define-constant ERR_UNAUTHORIZED u100)
(define-constant ERR_FARM_EXISTS u101)
(define-constant ERR_FARM_NOT_FOUND u102)
(define-constant ERR_MEMBER_NOT_FOUND u103)
(define-constant ERR_MEMBER_EXISTS u104)
(define-constant ERR_PLOT_NOT_FOUND u105)
(define-constant ERR_PLOT_OCCUPIED u106)
(define-constant ERR_PLOT_NOT_OWNED u107)
(define-constant ERR_INSUFFICIENT_PAYMENT u108)
(define-constant ERR_INVALID_PLOT_SIZE u109)
(define-constant ERR_INVALID_FARM_TYPE u110)
(define-constant ERR_HARVEST_NOT_FOUND u111)
(define-constant ERR_INVALID_YIELD u112)

;; Farm status constants
(define-constant STATUS_ACTIVE u1)
(define-constant STATUS_INACTIVE u2)
(define-constant STATUS_SUSPENDED u3)
(define-constant STATUS_COMPLETED u4)

;; Farm type constants
(define-constant FARM_VEGETABLE u1)
(define-constant FARM_FRUIT u2)
(define-constant FARM_HERB u3)
(define-constant FARM_GRAIN u4)
(define-constant FARM_MIXED u5)

;; Plot size constants (in square meters)
(define-constant PLOT_SMALL u25)     ;; 5x5m
(define-constant PLOT_MEDIUM u100)   ;; 10x10m 
(define-constant PLOT_LARGE u400)    ;; 20x20m
(define-constant PLOT_XLARGE u900)   ;; 30x30m

;; ==========================================
;; DATA STRUCTURES
;; ==========================================

;; Community farm information
(define-map farms
    { farm-id: uint }
    {
        owner: principal,
        name: (string-ascii 100),
        description: (string-ascii 500),
        location: (string-ascii 200),
        farm-type: uint,
        total-plots: uint,
        available-plots: uint,
        plot-fee: uint,
        creation-date: uint,
        status: uint,
        total-members: uint,
        total-harvests: uint
    }
)

;; Community farm members
(define-map farm-members
    { farm-id: uint, member: principal }
    {
        member-name: (string-ascii 100),
        contact-email: (string-ascii 100),
        join-date: uint,
        total-plots: uint,
        total-contribution: uint,
        status: uint
    }
)

;; Plot information and assignments
(define-map plots
    { farm-id: uint, plot-id: uint }
    {
        owner: (optional principal),
        plot-size: uint,
        assigned-date: (optional uint),
        crop-type: (optional (string-ascii 50)),
        last-harvest-date: (optional uint),
        total-yield: uint,
        status: uint
    }
)

;; Harvest records
(define-map harvests
    { harvest-id: uint }
    {
        farm-id: uint,
        plot-id: uint,
        harvester: principal,
        crop-type: (string-ascii 50),
        yield-amount: uint,
        harvest-date: uint,
        quality-rating: uint,
        notes: (optional (string-ascii 200))
    }
)

;; Member plot ownership tracking
(define-map member-plots
    { member: principal, farm-id: uint, plot-id: uint }
    {
        acquisition-date: uint,
        crop-planted: (optional (string-ascii 50)),
        expected-harvest: (optional uint)
    }
)

;; Counter variables
(define-data-var next-farm-id uint u1)
(define-data-var next-harvest-id uint u1)

;; Revenue tracking
(define-data-var total-revenue uint u0)

;; Farm administrators
(define-map farm-admins { farm-id: uint, admin: principal } { authorized: bool })

;; Fee structure (adjustable by contract owner)
(define-data-var registration-fee uint REGISTRATION_FEE)
(define-data-var plot-base-fee uint PLOT_BASE_FEE)
(define-data-var harvest-fee uint HARVEST_FEE)

;; Farm name uniqueness tracking
(define-map farm-names { name: (string-ascii 100) } { farm-id: uint })

;; ==========================================
;; AUTHORIZATION FUNCTIONS
;; ==========================================

;; Check if caller is contract owner
(define-private (is-contract-owner)
    (is-eq tx-sender CONTRACT_OWNER)
)

;; Check if caller is farm owner
(define-private (is-farm-owner (farm-id uint))
    (match (map-get? farms { farm-id: farm-id })
        farm-info (is-eq tx-sender (get owner farm-info))
        false
    )
)

;; Check if caller is farm admin
(define-private (is-farm-admin (farm-id uint))
    (or (is-farm-owner farm-id)
        (default-to false (get authorized (map-get? farm-admins { farm-id: farm-id, admin: tx-sender })))
    )
)

;; Check if caller is farm member
(define-private (is-farm-member (farm-id uint))
    (is-some (map-get? farm-members { farm-id: farm-id, member: tx-sender }))
)

;; Check if caller owns specific plot
(define-private (is-plot-owner (farm-id uint) (plot-id uint))
    (match (map-get? plots { farm-id: farm-id, plot-id: plot-id })
        plot-info 
        (match (get owner plot-info)
            owner-principal (is-eq tx-sender owner-principal)
            false
        )
        false
    )
)

;; ==========================================
;; VALIDATION FUNCTIONS
;; ==========================================

;; Validate farm type
(define-private (is-valid-farm-type (farm-type uint))
    (and (>= farm-type FARM_VEGETABLE)
         (<= farm-type FARM_MIXED)
    )
)

;; Validate plot size
(define-private (is-valid-plot-size (plot-size uint))
    (or (is-eq plot-size PLOT_SMALL)
        (is-eq plot-size PLOT_MEDIUM)
        (is-eq plot-size PLOT_LARGE)
        (is-eq plot-size PLOT_XLARGE)
    )
)

;; Check if farm exists
(define-private (farm-exists (farm-id uint))
    (is-some (map-get? farms { farm-id: farm-id }))
)

;; Check if plot exists
(define-private (plot-exists (farm-id uint) (plot-id uint))
    (is-some (map-get? plots { farm-id: farm-id, plot-id: plot-id }))
)

;; Check if farm name is available
(define-private (is-farm-name-available (name (string-ascii 100)))
    (is-none (map-get? farm-names { name: name }))
)

;; ==========================================
;; ADMIN FUNCTIONS
;; ==========================================

;; Add farm administrator
(define-public (add-farm-admin (farm-id uint) (admin principal))
    (begin
        (asserts! (is-farm-owner farm-id) (err ERR_UNAUTHORIZED))
        (asserts! (farm-exists farm-id) (err ERR_FARM_NOT_FOUND))
        (ok (map-set farm-admins { farm-id: farm-id, admin: admin } { authorized: true }))
    )
)

;; Remove farm administrator
(define-public (remove-farm-admin (farm-id uint) (admin principal))
    (begin
        (asserts! (is-farm-owner farm-id) (err ERR_UNAUTHORIZED))
        (ok (map-delete farm-admins { farm-id: farm-id, admin: admin }))
    )
)

;; Update fee structure (contract owner only)
(define-public (update-fees (reg-fee uint) (plot-fee uint) (harvest-fee-new uint))
    (begin
        (asserts! (is-contract-owner) (err ERR_UNAUTHORIZED))
        (var-set registration-fee reg-fee)
        (var-set plot-base-fee plot-fee)
        (var-set harvest-fee harvest-fee-new)
        (ok true)
    )
)

;; ==========================================
;; CORE FARM FUNCTIONS
;; ==========================================

;; Register a new community farm
(define-public (register-farm 
    (name (string-ascii 100))
    (description (string-ascii 500))
    (location (string-ascii 200))
    (farm-type uint)
    (total-plots uint)
    (plot-fee uint)
)
    (let 
        (
            (farm-id (var-get next-farm-id))
            (current-fee (var-get registration-fee))
        )
        ;; Validation checks
        (asserts! (is-valid-farm-type farm-type) (err ERR_INVALID_FARM_TYPE))
        (asserts! (is-farm-name-available name) (err ERR_FARM_EXISTS))
        (asserts! (> total-plots u0) (err ERR_INVALID_PLOT_SIZE))
        (asserts! (>= (stx-get-balance tx-sender) current-fee) (err ERR_INSUFFICIENT_PAYMENT))
        
        ;; Process payment
        (try! (stx-transfer? current-fee tx-sender (as-contract tx-sender)))
        
        ;; Register farm
        (map-set farms
            { farm-id: farm-id }
            {
                owner: tx-sender,
                name: name,
                description: description,
                location: location,
                farm-type: farm-type,
                total-plots: total-plots,
                available-plots: total-plots,
                plot-fee: plot-fee,
                creation-date: stacks-block-height,
                status: STATUS_ACTIVE,
                total-members: u0,
                total-harvests: u0
            }
        )
        
        ;; Reserve farm name
        (map-set farm-names { name: name } { farm-id: farm-id })
        
        ;; Plots will be created on-demand when allocated
        ;; No need to pre-create all plots
        
        ;; Update counters and revenue
        (var-set next-farm-id (+ farm-id u1))
        (var-set total-revenue (+ (var-get total-revenue) current-fee))
        
        (ok farm-id)
    )
)

;; Register as a farm member
(define-public (register-member 
    (farm-id uint)
    (member-name (string-ascii 100))
    (contact-email (string-ascii 100))
)
    (begin
        ;; Validation checks
        (asserts! (farm-exists farm-id) (err ERR_FARM_NOT_FOUND))
        (asserts! (is-none (map-get? farm-members { farm-id: farm-id, member: tx-sender })) (err ERR_MEMBER_EXISTS))
        
        ;; Register member
        (map-set farm-members
            { farm-id: farm-id, member: tx-sender }
            {
                member-name: member-name,
                contact-email: contact-email,
                join-date: stacks-block-height,
                total-plots: u0,
                total-contribution: u0,
                status: STATUS_ACTIVE
            }
        )
        
        ;; Update farm member count
        (match (map-get? farms { farm-id: farm-id })
            farm-info
            (map-set farms
                { farm-id: farm-id }
                (merge farm-info { total-members: (+ (get total-members farm-info) u1) })
            )
            false
        )
        
        (ok true)
    )
)

;; Allocate plot to a farm member
(define-public (allocate-plot (farm-id uint) (plot-id uint) (crop-type (string-ascii 50)))
    (let
        (
            (plot-fee-amount (var-get plot-base-fee))
        )
        ;; Validation checks
        (asserts! (farm-exists farm-id) (err ERR_FARM_NOT_FOUND))
        (asserts! (is-farm-member farm-id) (err ERR_MEMBER_NOT_FOUND))
        (asserts! (>= (stx-get-balance tx-sender) plot-fee-amount) (err ERR_INSUFFICIENT_PAYMENT))
        
        ;; Check farm capacity and plot availability
        (match (map-get? farms { farm-id: farm-id })
            farm-info
            (begin
                (asserts! (> (get available-plots farm-info) u0) (err ERR_PLOT_NOT_FOUND))
                (asserts! (<= plot-id (get total-plots farm-info)) (err ERR_PLOT_NOT_FOUND))
                
                ;; Check if plot already exists and is occupied
                (match (map-get? plots { farm-id: farm-id, plot-id: plot-id })
                    existing-plot-info
                    (asserts! (is-none (get owner existing-plot-info)) (err ERR_PLOT_OCCUPIED))
                    ;; Plot doesn't exist yet, which is fine - we'll create it
                    true
                )
                
                ;; Process payment
                (try! (stx-transfer? plot-fee-amount tx-sender (as-contract tx-sender)))
                
                ;; Create/Allocate plot
                (map-set plots
                    { farm-id: farm-id, plot-id: plot-id }
                    {
                        owner: (some tx-sender),
                        plot-size: PLOT_MEDIUM, ;; Default size
                        assigned-date: (some stacks-block-height),
                        crop-type: (some crop-type),
                        last-harvest-date: none,
                        total-yield: u0,
                        status: STATUS_ACTIVE
                    }
                )
                
                ;; Update member plot tracking
                (map-set member-plots
                    { member: tx-sender, farm-id: farm-id, plot-id: plot-id }
                    {
                        acquisition-date: stacks-block-height,
                        crop-planted: (some crop-type),
                        expected-harvest: none
                    }
                )
                
                ;; Update farm available plots
                (map-set farms
                    { farm-id: farm-id }
                    (merge farm-info { available-plots: (- (get available-plots farm-info) u1) })
                )
                
                ;; Update member plot count
                (match (map-get? farm-members { farm-id: farm-id, member: tx-sender })
                    member-info
                    (map-set farm-members
                        { farm-id: farm-id, member: tx-sender }
                        (merge member-info { total-plots: (+ (get total-plots member-info) u1) })
                    )
                    false
                )
                
                ;; Update revenue
                (var-set total-revenue (+ (var-get total-revenue) plot-fee-amount))
                
                (ok true)
            )
            (err ERR_FARM_NOT_FOUND)
        )
    )
)

;; Record harvest from a plot
(define-public (record-harvest 
    (farm-id uint)
    (plot-id uint)
    (yield-amount uint)
    (crop-type (string-ascii 50))
    (quality-rating uint)
    (notes (optional (string-ascii 200)))
)
    (let
        (
            (harvest-id (var-get next-harvest-id))
            (fee-amount (var-get harvest-fee))
        )
        ;; Validation checks
        (asserts! (is-plot-owner farm-id plot-id) (err ERR_PLOT_NOT_OWNED))
        (asserts! (> yield-amount u0) (err ERR_INVALID_YIELD))
        (asserts! (<= quality-rating u10) (err ERR_INVALID_YIELD)) ;; Quality rating 1-10
        (asserts! (>= (stx-get-balance tx-sender) fee-amount) (err ERR_INSUFFICIENT_PAYMENT))
        
        ;; Process payment
        (try! (stx-transfer? fee-amount tx-sender (as-contract tx-sender)))
        
        ;; Record harvest
        (map-set harvests
            { harvest-id: harvest-id }
            {
                farm-id: farm-id,
                plot-id: plot-id,
                harvester: tx-sender,
                crop-type: crop-type,
                yield-amount: yield-amount,
                harvest-date: stacks-block-height,
                quality-rating: quality-rating,
                notes: notes
            }
        )
        
        ;; Update plot harvest information
        (match (map-get? plots { farm-id: farm-id, plot-id: plot-id })
            plot-info
            (map-set plots
                { farm-id: farm-id, plot-id: plot-id }
                (merge plot-info
                    {
                        last-harvest-date: (some stacks-block-height),
                        total-yield: (+ (get total-yield plot-info) yield-amount)
                    }
                )
            )
            false
        )
        
        ;; Update farm harvest count
        (match (map-get? farms { farm-id: farm-id })
            farm-info
            (map-set farms
                { farm-id: farm-id }
                (merge farm-info { total-harvests: (+ (get total-harvests farm-info) u1) })
            )
            false
        )
        
        ;; Update counters and revenue
        (var-set next-harvest-id (+ harvest-id u1))
        (var-set total-revenue (+ (var-get total-revenue) fee-amount))
        
        (ok harvest-id)
    )
)

;; Transfer plot ownership
(define-public (transfer-plot (farm-id uint) (plot-id uint) (new-owner principal))
    (begin
        ;; Validation checks
        (asserts! (is-plot-owner farm-id plot-id) (err ERR_PLOT_NOT_OWNED))
        (asserts! (is-farm-member farm-id) (err ERR_MEMBER_NOT_FOUND))
        
        ;; Check if new owner is a farm member
        (asserts! (is-some (map-get? farm-members { farm-id: farm-id, member: new-owner })) (err ERR_MEMBER_NOT_FOUND))
        
        ;; Transfer plot
        (match (map-get? plots { farm-id: farm-id, plot-id: plot-id })
            plot-info
            (begin
                (map-set plots
                    { farm-id: farm-id, plot-id: plot-id }
                    (merge plot-info { owner: (some new-owner) })
                )
                
                ;; Update member plot tracking
                (map-delete member-plots { member: tx-sender, farm-id: farm-id, plot-id: plot-id })
                (map-set member-plots
                    { member: new-owner, farm-id: farm-id, plot-id: plot-id }
                    {
                        acquisition-date: stacks-block-height,
                        crop-planted: (get crop-type plot-info),
                        expected-harvest: none
                    }
                )
                
                (ok true)
            )
            (err ERR_PLOT_NOT_FOUND)
        )
    )
)

;; ==========================================
;; READ-ONLY FUNCTIONS
;; ==========================================

;; Get farm information
(define-read-only (get-farm-info (farm-id uint))
    (map-get? farms { farm-id: farm-id })
)

;; Get farm member information
(define-read-only (get-member-info (farm-id uint) (member principal))
    (map-get? farm-members { farm-id: farm-id, member: member })
)

;; Get plot information
(define-read-only (get-plot-info (farm-id uint) (plot-id uint))
    (map-get? plots { farm-id: farm-id, plot-id: plot-id })
)

;; Get harvest information
(define-read-only (get-harvest-info (harvest-id uint))
    (map-get? harvests { harvest-id: harvest-id })
)

;; Get member plot information
(define-read-only (get-member-plot-info (member principal) (farm-id uint) (plot-id uint))
    (map-get? member-plots { member: member, farm-id: farm-id, plot-id: plot-id })
)

;; Get total farms count
(define-read-only (get-total-farms)
    (- (var-get next-farm-id) u1)
)

;; Get total harvests count
(define-read-only (get-total-harvests)
    (- (var-get next-harvest-id) u1)
)

;; Get current fee structure
(define-read-only (get-fee-structure)
    {
        registration-fee: (var-get registration-fee),
        plot-base-fee: (var-get plot-base-fee),
        harvest-fee: (var-get harvest-fee)
    }
)

;; Get total contract revenue
(define-read-only (get-total-revenue)
    (var-get total-revenue)
)

;; Check if address is farm admin
(define-read-only (is-admin (farm-id uint) (address principal))
    (or (is-eq address CONTRACT_OWNER)
        (match (map-get? farms { farm-id: farm-id })
            farm-info (is-eq address (get owner farm-info))
            false
        )
        (default-to false (get authorized (map-get? farm-admins { farm-id: farm-id, admin: address })))
    )
)

;; Get farm by name
(define-read-only (get-farm-by-name (name (string-ascii 100)))
    (map-get? farm-names { name: name })
)

;; title: farm-registry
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

