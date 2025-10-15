;; ==========================================
;; AgroComm Resource Sharing Contract
;; ==========================================
;; A comprehensive resource sharing and contribution tracking system
;; for community farming equipment and yield distribution

;; ==========================================
;; CONSTANTS AND ERROR CODES
;; ==========================================

;; Contract constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant RESOURCE_REGISTRATION_FEE u25000)  ;; 0.025 STX in microSTX
(define-constant BOOKING_FEE u5000)                 ;; 0.005 STX per booking
(define-constant CONTRIBUTION_FEE u3000)            ;; 0.003 STX per contribution record

;; Error codes
(define-constant ERR_UNAUTHORIZED u200)
(define-constant ERR_RESOURCE_NOT_FOUND u201)
(define-constant ERR_RESOURCE_UNAVAILABLE u202)
(define-constant ERR_BOOKING_NOT_FOUND u203)
(define-constant ERR_BOOKING_CONFLICT u204)
(define-constant ERR_INVALID_TIME_RANGE u205)
(define-constant ERR_INSUFFICIENT_PAYMENT u206)
(define-constant ERR_RESOURCE_IN_USE u207)
(define-constant ERR_CONTRIBUTION_NOT_FOUND u208)
(define-constant ERR_INVALID_CONTRIBUTION_TYPE u209)
(define-constant ERR_INVALID_RESOURCE_TYPE u210)
(define-constant ERR_YIELD_NOT_FOUND u211)
(define-constant ERR_ALREADY_CLAIMED u212)
(define-constant ERR_INSUFFICIENT_YIELD u213)

;; Resource status constants
(define-constant STATUS_AVAILABLE u1)
(define-constant STATUS_IN_USE u2)
(define-constant STATUS_MAINTENANCE u3)
(define-constant STATUS_RETIRED u4)

;; Resource type constants
(define-constant RESOURCE_HAND_TOOLS u1)      ;; Shovels, hoes, pruners
(define-constant RESOURCE_POWER_TOOLS u2)     ;; Tillers, chainsaws
(define-constant RESOURCE_HEAVY_EQUIPMENT u3) ;; Tractors, cultivators
(define-constant RESOURCE_IRRIGATION u4)      ;; Irrigation systems
(define-constant RESOURCE_PROCESSING u5)      ;; Processing equipment
(define-constant RESOURCE_TRANSPORT u6)       ;; Transportation vehicles

;; Contribution type constants
(define-constant CONTRIBUTION_LABOR u1)       ;; Labor hours
(define-constant CONTRIBUTION_MATERIALS u2)   ;; Seeds, fertilizer, etc.
(define-constant CONTRIBUTION_FINANCIAL u3)   ;; Financial contributions
(define-constant CONTRIBUTION_EQUIPMENT u4)   ;; Equipment donations
(define-constant CONTRIBUTION_INFRASTRUCTURE u5) ;; Infrastructure development

;; Booking status constants
(define-constant BOOKING_ACTIVE u1)
(define-constant BOOKING_COMPLETED u2)
(define-constant BOOKING_CANCELLED u3)
(define-constant BOOKING_OVERDUE u4)

;; ==========================================
;; DATA STRUCTURES
;; ==========================================

;; Shared resource inventory
(define-map resources
    { resource-id: uint }
    {
        owner: principal,
        name: (string-ascii 100),
        description: (string-ascii 500),
        resource-type: uint,
        condition-rating: uint, ;; 1-10 scale
        daily-rate: uint,       ;; Cost per day in microSTX
        status: uint,
        total-bookings: uint,
        creation-date: uint,
        last-maintenance: uint
    }
)

;; Resource bookings and reservations
(define-map bookings
    { booking-id: uint }
    {
        resource-id: uint,
        borrower: principal,
        start-block: uint,
        end-block: uint,
        total-cost: uint,
        status: uint,
        booking-date: uint,
        return-date: (optional uint),
        condition-after: (optional uint),
        notes: (optional (string-ascii 300))
    }
)

;; Member contributions tracking
(define-map contributions
    { contribution-id: uint }
    {
        contributor: principal,
        contribution-type: uint,
        description: (string-ascii 300),
        value-amount: uint,     ;; Value in microSTX equivalent
        hours-contributed: (optional uint), ;; For labor contributions
        contribution-date: uint,
        verified: bool,
        verifier: (optional principal)
    }
)

;; Yield distribution tracking
(define-map yield-distributions
    { distribution-id: uint }
    {
        farm-id: uint,
        total-yield: uint,
        distribution-date: uint,
        created-by: principal,
        total-shares: uint,
        claimed-shares: uint,
        remaining-yield: uint
    }
)

;; Individual member yield claims
(define-map member-yield-claims
    { distribution-id: uint, member: principal }
    {
        calculated-share: uint,
        claimed-amount: uint,
        claim-date: (optional uint),
        contribution-score: uint
    }
)

;; Member contribution scores (for yield distribution)
(define-map member-scores
    { member: principal }
    {
        total-labor-hours: uint,
        total-material-value: uint,
        total-financial-contribution: uint,
        total-equipment-value: uint,
        participation-score: uint,
        last-updated: uint
    }
)

;; Resource availability calendar
(define-map resource-availability
    { resource-id: uint, date-block: uint }
    {
        available: bool,
        booked-by: (optional principal),
        booking-id: (optional uint)
    }
)

;; Counter variables
(define-data-var next-resource-id uint u1)
(define-data-var next-booking-id uint u1)
(define-data-var next-contribution-id uint u1)
(define-data-var next-distribution-id uint u1)

;; Revenue and statistics tracking
(define-data-var total-revenue uint u0)
(define-data-var total-bookings uint u0)
(define-data-var total-yield-distributed uint u0)

;; Resource managers (can manage specific resources)
(define-map resource-managers { resource-id: uint, manager: principal } { authorized: bool })

;; Fee structure (adjustable by contract owner)
(define-data-var resource-registration-fee uint RESOURCE_REGISTRATION_FEE)
(define-data-var booking-fee uint BOOKING_FEE)
(define-data-var contribution-fee uint CONTRIBUTION_FEE)

;; ==========================================
;; AUTHORIZATION FUNCTIONS
;; ==========================================

;; Check if caller is contract owner
(define-private (is-contract-owner)
    (is-eq tx-sender CONTRACT_OWNER)
)

;; Check if caller is resource owner
(define-private (is-resource-owner (resource-id uint))
    (match (map-get? resources { resource-id: resource-id })
        resource-info (is-eq tx-sender (get owner resource-info))
        false
    )
)

;; Check if caller is resource manager
(define-private (is-resource-manager (resource-id uint))
    (or (is-resource-owner resource-id)
        (default-to false (get authorized (map-get? resource-managers { resource-id: resource-id, manager: tx-sender })))
    )
)

;; Check if caller has active booking for resource
(define-private (has-active-booking (resource-id uint))
    ;; Simplified check - in practice would need to iterate through bookings
    true ;; Placeholder implementation
)

;; ==========================================
;; VALIDATION FUNCTIONS
;; ==========================================

;; Validate resource type
(define-private (is-valid-resource-type (resource-type uint))
    (and (>= resource-type RESOURCE_HAND_TOOLS)
         (<= resource-type RESOURCE_TRANSPORT)
    )
)

;; Validate contribution type
(define-private (is-valid-contribution-type (contribution-type uint))
    (and (>= contribution-type CONTRIBUTION_LABOR)
         (<= contribution-type CONTRIBUTION_INFRASTRUCTURE)
    )
)

;; Check if resource exists
(define-private (resource-exists (resource-id uint))
    (is-some (map-get? resources { resource-id: resource-id }))
)

;; Check if time range is valid
(define-private (is-valid-time-range (start-block uint) (end-block uint))
    (and (> end-block start-block)
         (> start-block stacks-block-height)
    )
)

;; Check if resource is available for booking
(define-private (is-resource-available (resource-id uint) (start-block uint) (end-block uint))
    ;; Simplified availability check - in practice would check booking conflicts
    (match (map-get? resources { resource-id: resource-id })
        resource-info (is-eq (get status resource-info) STATUS_AVAILABLE)
        false
    )
)

;; ==========================================
;; ADMIN FUNCTIONS
;; ==========================================

;; Add resource manager
(define-public (add-resource-manager (resource-id uint) (manager principal))
    (begin
        (asserts! (is-resource-owner resource-id) (err ERR_UNAUTHORIZED))
        (asserts! (resource-exists resource-id) (err ERR_RESOURCE_NOT_FOUND))
        (ok (map-set resource-managers { resource-id: resource-id, manager: manager } { authorized: true }))
    )
)

;; Remove resource manager
(define-public (remove-resource-manager (resource-id uint) (manager principal))
    (begin
        (asserts! (is-resource-owner resource-id) (err ERR_UNAUTHORIZED))
        (ok (map-delete resource-managers { resource-id: resource-id, manager: manager }))
    )
)

;; Update fee structure (contract owner only)
(define-public (update-fees (reg-fee uint) (book-fee uint) (contrib-fee uint))
    (begin
        (asserts! (is-contract-owner) (err ERR_UNAUTHORIZED))
        (var-set resource-registration-fee reg-fee)
        (var-set booking-fee book-fee)
        (var-set contribution-fee contrib-fee)
        (ok true)
    )
)

;; ==========================================
;; CORE RESOURCE FUNCTIONS
;; ==========================================

;; Register a new shared resource
(define-public (add-resource
    (name (string-ascii 100))
    (description (string-ascii 500))
    (resource-type uint)
    (condition-rating uint)
    (daily-rate uint)
)
    (let
        (
            (resource-id (var-get next-resource-id))
            (current-fee (var-get resource-registration-fee))
        )
        ;; Validation checks
        (asserts! (is-valid-resource-type resource-type) (err ERR_INVALID_RESOURCE_TYPE))
        (asserts! (and (>= condition-rating u1) (<= condition-rating u10)) (err ERR_INVALID_RESOURCE_TYPE))
        (asserts! (>= (stx-get-balance tx-sender) current-fee) (err ERR_INSUFFICIENT_PAYMENT))
        
        ;; Process payment
        (try! (stx-transfer? current-fee tx-sender (as-contract tx-sender)))
        
        ;; Register resource
        (map-set resources
            { resource-id: resource-id }
            {
                owner: tx-sender,
                name: name,
                description: description,
                resource-type: resource-type,
                condition-rating: condition-rating,
                daily-rate: daily-rate,
                status: STATUS_AVAILABLE,
                total-bookings: u0,
                creation-date: stacks-block-height,
                last-maintenance: stacks-block-height
            }
        )
        
        ;; Update counters and revenue
        (var-set next-resource-id (+ resource-id u1))
        (var-set total-revenue (+ (var-get total-revenue) current-fee))
        
        (ok resource-id)
    )
)

;; Book a shared resource
(define-public (book-resource (resource-id uint) (start-block uint) (end-block uint))
    (let
        (
            (booking-id (var-get next-booking-id))
            (booking-fee-amount (var-get booking-fee))
        )
        ;; Validation checks
        (asserts! (resource-exists resource-id) (err ERR_RESOURCE_NOT_FOUND))
        (asserts! (is-valid-time-range start-block end-block) (err ERR_INVALID_TIME_RANGE))
        (asserts! (is-resource-available resource-id start-block end-block) (err ERR_RESOURCE_UNAVAILABLE))
        (asserts! (>= (stx-get-balance tx-sender) booking-fee-amount) (err ERR_INSUFFICIENT_PAYMENT))
        
        ;; Calculate total cost
        (match (map-get? resources { resource-id: resource-id })
            resource-info
            (let
                (
                    (duration-blocks (- end-block start-block))
                    (daily-blocks u144) ;; Approximate blocks per day
                    (total-days (/ duration-blocks daily-blocks))
                    (total-cost (+ booking-fee-amount (* (get daily-rate resource-info) total-days)))
                )
                ;; Check if user can afford total cost
                (asserts! (>= (stx-get-balance tx-sender) total-cost) (err ERR_INSUFFICIENT_PAYMENT))
                
                ;; Process payment
                (try! (stx-transfer? total-cost tx-sender (as-contract tx-sender)))
                
                ;; Create booking
                (map-set bookings
                    { booking-id: booking-id }
                    {
                        resource-id: resource-id,
                        borrower: tx-sender,
                        start-block: start-block,
                        end-block: end-block,
                        total-cost: total-cost,
                        status: BOOKING_ACTIVE,
                        booking-date: stacks-block-height,
                        return-date: none,
                        condition-after: none,
                        notes: none
                    }
                )
                
                ;; Update resource booking count
                (map-set resources
                    { resource-id: resource-id }
                    (merge resource-info { total-bookings: (+ (get total-bookings resource-info) u1) })
                )
                
                ;; Update counters and revenue
                (var-set next-booking-id (+ booking-id u1))
                (var-set total-bookings (+ (var-get total-bookings) u1))
                (var-set total-revenue (+ (var-get total-revenue) total-cost))
                
                (ok booking-id)
            )
            (err ERR_RESOURCE_NOT_FOUND)
        )
    )
)

;; Return a booked resource
(define-public (return-resource (booking-id uint) (condition-after uint) (notes (optional (string-ascii 300))))
    (begin
        ;; Validation checks
        (asserts! (and (>= condition-after u1) (<= condition-after u10)) (err ERR_INVALID_RESOURCE_TYPE))
        
        (match (map-get? bookings { booking-id: booking-id })
            booking-info
            (begin
                ;; Check if caller is the borrower
                (asserts! (is-eq tx-sender (get borrower booking-info)) (err ERR_UNAUTHORIZED))
                (asserts! (is-eq (get status booking-info) BOOKING_ACTIVE) (err ERR_BOOKING_NOT_FOUND))
                
                ;; Update booking record
                (map-set bookings
                    { booking-id: booking-id }
                    (merge booking-info
                        {
                            status: BOOKING_COMPLETED,
                            return-date: (some stacks-block-height),
                            condition-after: (some condition-after),
                            notes: notes
                        }
                    )
                )
                
                ;; Update resource condition if it deteriorated
                (match (map-get? resources { resource-id: (get resource-id booking-info) })
                    resource-info
                    (if (< condition-after (get condition-rating resource-info))
                        (map-set resources
                            { resource-id: (get resource-id booking-info) }
                            (merge resource-info { condition-rating: condition-after })
                        )
                        true
                    )
                    false
                )
                
                (ok true)
            )
            (err ERR_BOOKING_NOT_FOUND)
        )
    )
)

;; Record member contribution
(define-public (record-contribution
    (contribution-type uint)
    (description (string-ascii 300))
    (value-amount uint)
    (hours-contributed (optional uint))
)
    (let
        (
            (contribution-id (var-get next-contribution-id))
            (fee-amount (var-get contribution-fee))
        )
        ;; Validation checks
        (asserts! (is-valid-contribution-type contribution-type) (err ERR_INVALID_CONTRIBUTION_TYPE))
        (asserts! (> value-amount u0) (err ERR_INVALID_CONTRIBUTION_TYPE))
        (asserts! (>= (stx-get-balance tx-sender) fee-amount) (err ERR_INSUFFICIENT_PAYMENT))
        
        ;; Process payment
        (try! (stx-transfer? fee-amount tx-sender (as-contract tx-sender)))
        
        ;; Record contribution
        (map-set contributions
            { contribution-id: contribution-id }
            {
                contributor: tx-sender,
                contribution-type: contribution-type,
                description: description,
                value-amount: value-amount,
                hours-contributed: hours-contributed,
                contribution-date: stacks-block-height,
                verified: false,
                verifier: none
            }
        )
        
        ;; Update member scores
        (unwrap-panic (update-member-score tx-sender contribution-type value-amount hours-contributed))
        
        ;; Update counters and revenue
        (var-set next-contribution-id (+ contribution-id u1))
        (var-set total-revenue (+ (var-get total-revenue) fee-amount))
        
        (ok contribution-id)
    )
)

;; Update member contribution scores
(define-private (update-member-score 
    (member principal) 
    (contribution-type uint) 
    (value-amount uint) 
    (hours-contributed (optional uint))
)
    (match (map-get? member-scores { member: member })
        existing-score
        (let
            (
                (new-labor-hours 
                    (if (is-eq contribution-type CONTRIBUTION_LABOR)
                        (+ (get total-labor-hours existing-score) (default-to u0 hours-contributed))
                        (get total-labor-hours existing-score)
                    )
                )
                (new-material-value
                    (if (is-eq contribution-type CONTRIBUTION_MATERIALS)
                        (+ (get total-material-value existing-score) value-amount)
                        (get total-material-value existing-score)
                    )
                )
                (new-financial-contribution
                    (if (is-eq contribution-type CONTRIBUTION_FINANCIAL)
                        (+ (get total-financial-contribution existing-score) value-amount)
                        (get total-financial-contribution existing-score)
                    )
                )
                (new-equipment-value
                    (if (is-eq contribution-type CONTRIBUTION_EQUIPMENT)
                        (+ (get total-equipment-value existing-score) value-amount)
                        (get total-equipment-value existing-score)
                    )
                )
            )
            (map-set member-scores
                { member: member }
                (merge existing-score
                    {
                        total-labor-hours: new-labor-hours,
                        total-material-value: new-material-value,
                        total-financial-contribution: new-financial-contribution,
                        total-equipment-value: new-equipment-value,
                        participation-score: (+ new-labor-hours (/ (+ new-material-value new-financial-contribution new-equipment-value) u1000)),
                        last-updated: stacks-block-height
                    }
                )
            )
            (ok true)
        )
        ;; Initialize new member score
        (begin
            (map-set member-scores
                { member: member }
                {
                    total-labor-hours: (if (is-eq contribution-type CONTRIBUTION_LABOR) (default-to u0 hours-contributed) u0),
                    total-material-value: (if (is-eq contribution-type CONTRIBUTION_MATERIALS) value-amount u0),
                    total-financial-contribution: (if (is-eq contribution-type CONTRIBUTION_FINANCIAL) value-amount u0),
                    total-equipment-value: (if (is-eq contribution-type CONTRIBUTION_EQUIPMENT) value-amount u0),
                    participation-score: value-amount,
                    last-updated: stacks-block-height
                }
            )
            (ok true)
        )
    )
)

;; Calculate and distribute yield shares
(define-public (calculate-distribution (farm-id uint) (total-yield uint))
    (let
        (
            (distribution-id (var-get next-distribution-id))
        )
        ;; Only contract owner or authorized users can create distributions
        (asserts! (is-contract-owner) (err ERR_UNAUTHORIZED))
        (asserts! (> total-yield u0) (err ERR_INSUFFICIENT_YIELD))
        
        ;; Create yield distribution record
        (map-set yield-distributions
            { distribution-id: distribution-id }
            {
                farm-id: farm-id,
                total-yield: total-yield,
                distribution-date: stacks-block-height,
                created-by: tx-sender,
                total-shares: u0, ;; Will be calculated
                claimed-shares: u0,
                remaining-yield: total-yield
            }
        )
        
        ;; Update counters
        (var-set next-distribution-id (+ distribution-id u1))
        (var-set total-yield-distributed (+ (var-get total-yield-distributed) total-yield))
        
        (ok distribution-id)
    )
)

;; Claim yield share based on contributions
(define-public (claim-yield (distribution-id uint))
    (match (map-get? yield-distributions { distribution-id: distribution-id })
        distribution-info
        (match (map-get? member-scores { member: tx-sender })
            member-score
            (let
                (
                    ;; Simplified yield calculation based on participation score
                    (member-share (/ (* (get total-yield distribution-info) (get participation-score member-score)) u100))
                )
                (asserts! (> member-share u0) (err ERR_INSUFFICIENT_YIELD))
                (asserts! (is-none (map-get? member-yield-claims { distribution-id: distribution-id, member: tx-sender })) (err ERR_ALREADY_CLAIMED))
                
                ;; Record yield claim
                (map-set member-yield-claims
                    { distribution-id: distribution-id, member: tx-sender }
                    {
                        calculated-share: member-share,
                        claimed-amount: member-share,
                        claim-date: (some stacks-block-height),
                        contribution-score: (get participation-score member-score)
                    }
                )
                
                ;; Update distribution record
                (map-set yield-distributions
                    { distribution-id: distribution-id }
                    (merge distribution-info
                        {
                            claimed-shares: (+ (get claimed-shares distribution-info) member-share),
                            remaining-yield: (- (get remaining-yield distribution-info) member-share)
                        }
                    )
                )
                
                (ok member-share)
            )
            (err ERR_CONTRIBUTION_NOT_FOUND)
        )
        (err ERR_YIELD_NOT_FOUND)
    )
)

;; ==========================================
;; READ-ONLY FUNCTIONS
;; ==========================================

;; Get resource information
(define-read-only (get-resource-info (resource-id uint))
    (map-get? resources { resource-id: resource-id })
)

;; Get booking information
(define-read-only (get-booking-info (booking-id uint))
    (map-get? bookings { booking-id: booking-id })
)

;; Get contribution information
(define-read-only (get-contribution-info (contribution-id uint))
    (map-get? contributions { contribution-id: contribution-id })
)

;; Get member contribution scores
(define-read-only (get-member-score (member principal))
    (map-get? member-scores { member: member })
)

;; Get yield distribution information
(define-read-only (get-distribution-info (distribution-id uint))
    (map-get? yield-distributions { distribution-id: distribution-id })
)

;; Get member yield claim
(define-read-only (get-yield-claim (distribution-id uint) (member principal))
    (map-get? member-yield-claims { distribution-id: distribution-id, member: member })
)

;; Get total resources count
(define-read-only (get-total-resources)
    (- (var-get next-resource-id) u1)
)

;; Get current fee structure
(define-read-only (get-fee-structure)
    {
        resource-registration-fee: (var-get resource-registration-fee),
        booking-fee: (var-get booking-fee),
        contribution-fee: (var-get contribution-fee)
    }
)

;; Get contract statistics
(define-read-only (get-contract-stats)
    {
        total-revenue: (var-get total-revenue),
        total-bookings: (var-get total-bookings),
        total-yield-distributed: (var-get total-yield-distributed),
        total-resources: (- (var-get next-resource-id) u1),
        total-contributions: (- (var-get next-contribution-id) u1)
    }
)

;; Check if address is resource manager
(define-read-only (is-manager (resource-id uint) (address principal))
    (or (match (map-get? resources { resource-id: resource-id })
            resource-info (is-eq address (get owner resource-info))
            false
        )
        (default-to false (get authorized (map-get? resource-managers { resource-id: resource-id, manager: address })))
    )
)

;; title: resource-sharing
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

