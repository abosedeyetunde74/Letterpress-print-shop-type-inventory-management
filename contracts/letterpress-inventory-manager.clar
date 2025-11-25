;; Letterpress Inventory Manager Smart Contract
;; Manages metal type catalog, print jobs, and equipment maintenance for traditional printing shops

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-insufficient-quantity (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-invalid-status (err u106))

;; Status codes
(define-constant status-available u1)
(define-constant status-in-use u2)
(define-constant status-damaged u3)
(define-constant status-retired u4)

(define-constant job-status-pending u10)
(define-constant job-status-active u11)
(define-constant job-status-completed u12)
(define-constant job-status-cancelled u13)

;; Data Variables
(define-data-var type-id-nonce uint u0)
(define-data-var job-id-nonce uint u0)
(define-data-var equipment-id-nonce uint u0)
(define-data-var maintenance-id-nonce uint u0)

;; Data Maps

;; Metal type inventory storage
(define-map metal-types
    { type-id: uint }
    {
        font-name: (string-ascii 100),
        point-size: uint,
        character: (string-ascii 50),
        quantity-total: uint,
        quantity-available: uint,
        condition: uint,
        location: (string-ascii 100),
        historic-notes: (string-utf8 500),
        owner: principal,
        created-at: uint
    }
)

;; Print job management
(define-map print-jobs
    { job-id: uint }
    {
        job-name: (string-utf8 200),
        client: principal,
        type-requirements: (string-utf8 500),
        quantity-requested: uint,
        status: uint,
        allocated-types: (list 10 uint),
        cost-estimate: uint,
        created-at: uint,
        started-at: (optional uint),
        completed-at: (optional uint)
    }
)

;; Equipment registry
(define-map equipment
    { equipment-id: uint }
    {
        equipment-name: (string-ascii 100),
        equipment-type: (string-ascii 50),
        manufacturer: (string-ascii 100),
        model: (string-ascii 50),
        installation-date: uint,
        condition: uint,
        last-maintenance: uint,
        maintenance-schedule-days: uint,
        is-operational: bool,
        safety-certified: bool,
        owner: principal
    }
)

;; Maintenance logs
(define-map maintenance-logs
    { maintenance-id: uint }
    {
        equipment-id: uint,
        maintenance-type: (string-ascii 100),
        description: (string-utf8 500),
        performed-by: principal,
        scheduled-date: uint,
        completed-date: (optional uint),
        cost: uint,
        parts-replaced: (string-utf8 300),
        is-completed: bool
    }
)

;; Type allocation tracking (which types are allocated to which jobs)
(define-map type-allocations
    { type-id: uint, job-id: uint }
    {
        quantity-allocated: uint,
        allocated-at: uint,
        returned-at: (optional uint)
    }
)

;; Heritage archive for historical preservation
(define-map heritage-archive
    { archive-id: uint }
    {
        item-type: (string-ascii 50),
        item-id: uint,
        description: (string-utf8 1000),
        historical-significance: (string-utf8 500),
        provenance: (string-utf8 500),
        archived-by: principal,
        archived-at: uint
    }
)

(define-data-var archive-id-nonce uint u0)

;; Read-only functions

(define-read-only (get-type-details (type-id uint))
    (map-get? metal-types { type-id: type-id })
)

(define-read-only (get-job-details (job-id uint))
    (map-get? print-jobs { job-id: job-id })
)

(define-read-only (get-equipment-details (equipment-id uint))
    (map-get? equipment { equipment-id: equipment-id })
)

(define-read-only (get-maintenance-log (maintenance-id uint))
    (map-get? maintenance-logs { maintenance-id: maintenance-id })
)

(define-read-only (get-type-allocation (type-id uint) (job-id uint))
    (map-get? type-allocations { type-id: type-id, job-id: job-id })
)

(define-read-only (get-heritage-entry (archive-id uint))
    (map-get? heritage-archive { archive-id: archive-id })
)

(define-read-only (get-current-type-nonce)
    (ok (var-get type-id-nonce))
)

(define-read-only (get-current-job-nonce)
    (ok (var-get job-id-nonce))
)

(define-read-only (get-current-equipment-nonce)
    (ok (var-get equipment-id-nonce))
)

;; Public functions

;; Register new metal type in inventory
(define-public (register-type 
    (font-name (string-ascii 100))
    (point-size uint)
    (character (string-ascii 50))
    (quantity uint)
    (location (string-ascii 100))
    (historic-notes (string-utf8 500)))
    (let
        (
            (new-type-id (+ (var-get type-id-nonce) u1))
        )
        (asserts! (> quantity u0) err-invalid-input)
        (asserts! (> (len font-name) u0) err-invalid-input)
        
        (map-set metal-types
            { type-id: new-type-id }
            {
                font-name: font-name,
                point-size: point-size,
                character: character,
                quantity-total: quantity,
                quantity-available: quantity,
                condition: status-available,
                location: location,
                historic-notes: historic-notes,
                owner: tx-sender,
                created-at: block-height
            }
        )
        (var-set type-id-nonce new-type-id)
        (ok new-type-id)
    )
)

;; Update type quantity (for restocking or damage)
(define-public (update-type-quantity (type-id uint) (new-total uint) (new-available uint))
    (let
        (
            (type-data (unwrap! (map-get? metal-types { type-id: type-id }) err-not-found))
        )
        (asserts! (is-eq (get owner type-data) tx-sender) err-unauthorized)
        (asserts! (>= new-total new-available) err-invalid-input)
        
        (map-set metal-types
            { type-id: type-id }
            (merge type-data {
                quantity-total: new-total,
                quantity-available: new-available
            })
        )
        (ok true)
    )
)

;; Update type condition
(define-public (update-type-condition (type-id uint) (new-condition uint))
    (let
        (
            (type-data (unwrap! (map-get? metal-types { type-id: type-id }) err-not-found))
        )
        (asserts! (is-eq (get owner type-data) tx-sender) err-unauthorized)
        (asserts! (<= new-condition status-retired) err-invalid-input)
        
        (map-set metal-types
            { type-id: type-id }
            (merge type-data { condition: new-condition })
        )
        (ok true)
    )
)

;; Create new print job
(define-public (create-print-job
    (job-name (string-utf8 200))
    (type-requirements (string-utf8 500))
    (quantity-requested uint)
    (cost-estimate uint))
    (let
        (
            (new-job-id (+ (var-get job-id-nonce) u1))
        )
        (asserts! (> quantity-requested u0) err-invalid-input)
        (asserts! (> (len job-name) u0) err-invalid-input)
        
        (map-set print-jobs
            { job-id: new-job-id }
            {
                job-name: job-name,
                client: tx-sender,
                type-requirements: type-requirements,
                quantity-requested: quantity-requested,
                status: job-status-pending,
                allocated-types: (list ),
                cost-estimate: cost-estimate,
                created-at: block-height,
                started-at: none,
                completed-at: none
            }
        )
        (var-set job-id-nonce new-job-id)
        (ok new-job-id)
    )
)

;; Allocate metal type to print job
(define-public (allocate-type-to-job (type-id uint) (job-id uint) (quantity uint))
    (let
        (
            (type-data (unwrap! (map-get? metal-types { type-id: type-id }) err-not-found))
            (job-data (unwrap! (map-get? print-jobs { job-id: job-id }) err-not-found))
        )
        (asserts! (is-eq (get owner type-data) tx-sender) err-unauthorized)
        (asserts! (>= (get quantity-available type-data) quantity) err-insufficient-quantity)
        
        ;; Update type availability
        (map-set metal-types
            { type-id: type-id }
            (merge type-data {
                quantity-available: (- (get quantity-available type-data) quantity)
            })
        )
        
        ;; Record allocation
        (map-set type-allocations
            { type-id: type-id, job-id: job-id }
            {
                quantity-allocated: quantity,
                allocated-at: block-height,
                returned-at: none
            }
        )
        
        (ok true)
    )
)

;; Return allocated type from completed job
(define-public (return-type-from-job (type-id uint) (job-id uint))
    (let
        (
            (type-data (unwrap! (map-get? metal-types { type-id: type-id }) err-not-found))
            (allocation (unwrap! (map-get? type-allocations { type-id: type-id, job-id: job-id }) err-not-found))
        )
        (asserts! (is-eq (get owner type-data) tx-sender) err-unauthorized)
        (asserts! (is-none (get returned-at allocation)) err-invalid-status)
        
        ;; Update type availability
        (map-set metal-types
            { type-id: type-id }
            (merge type-data {
                quantity-available: (+ (get quantity-available type-data) (get quantity-allocated allocation))
            })
        )
        
        ;; Update allocation record
        (map-set type-allocations
            { type-id: type-id, job-id: job-id }
            (merge allocation { returned-at: (some block-height) })
        )
        
        (ok true)
    )
)

;; Update job status
(define-public (update-job-status (job-id uint) (new-status uint))
    (let
        (
            (job-data (unwrap! (map-get? print-jobs { job-id: job-id }) err-not-found))
        )
        (asserts! (is-eq (get client job-data) tx-sender) err-unauthorized)
        (asserts! (<= new-status job-status-cancelled) err-invalid-input)
        
        (map-set print-jobs
            { job-id: job-id }
            (merge job-data {
                status: new-status,
                started-at: (if (is-eq new-status job-status-active)
                    (some block-height)
                    (get started-at job-data)),
                completed-at: (if (is-eq new-status job-status-completed)
                    (some block-height)
                    (get completed-at job-data))
            })
        )
        (ok true)
    )
)

;; Register equipment
(define-public (register-equipment
    (equipment-name (string-ascii 100))
    (equipment-type (string-ascii 50))
    (manufacturer (string-ascii 100))
    (model (string-ascii 50))
    (maintenance-schedule-days uint))
    (let
        (
            (new-equipment-id (+ (var-get equipment-id-nonce) u1))
        )
        (asserts! (> (len equipment-name) u0) err-invalid-input)
        
        (map-set equipment
            { equipment-id: new-equipment-id }
            {
                equipment-name: equipment-name,
                equipment-type: equipment-type,
                manufacturer: manufacturer,
                model: model,
                installation-date: block-height,
                condition: status-available,
                last-maintenance: block-height,
                maintenance-schedule-days: maintenance-schedule-days,
                is-operational: true,
                safety-certified: false,
                owner: tx-sender
            }
        )
        (var-set equipment-id-nonce new-equipment-id)
        (ok new-equipment-id)
    )
)

;; Schedule maintenance
(define-public (schedule-maintenance
    (equipment-id uint)
    (maintenance-type (string-ascii 100))
    (description (string-utf8 500))
    (scheduled-date uint)
    (cost uint)
    (parts-replaced (string-utf8 300)))
    (let
        (
            (new-maintenance-id (+ (var-get maintenance-id-nonce) u1))
            (equip-data (unwrap! (map-get? equipment { equipment-id: equipment-id }) err-not-found))
        )
        (asserts! (is-eq (get owner equip-data) tx-sender) err-unauthorized)
        
        (map-set maintenance-logs
            { maintenance-id: new-maintenance-id }
            {
                equipment-id: equipment-id,
                maintenance-type: maintenance-type,
                description: description,
                performed-by: tx-sender,
                scheduled-date: scheduled-date,
                completed-date: none,
                cost: cost,
                parts-replaced: parts-replaced,
                is-completed: false
            }
        )
        (var-set maintenance-id-nonce new-maintenance-id)
        (ok new-maintenance-id)
    )
)

;; Complete maintenance
(define-public (complete-maintenance (maintenance-id uint))
    (let
        (
            (maintenance-data (unwrap! (map-get? maintenance-logs { maintenance-id: maintenance-id }) err-not-found))
            (equip-data (unwrap! (map-get? equipment { equipment-id: (get equipment-id maintenance-data) }) err-not-found))
        )
        (asserts! (is-eq (get performed-by maintenance-data) tx-sender) err-unauthorized)
        (asserts! (not (get is-completed maintenance-data)) err-invalid-status)
        
        ;; Update maintenance log
        (map-set maintenance-logs
            { maintenance-id: maintenance-id }
            (merge maintenance-data {
                completed-date: (some block-height),
                is-completed: true
            })
        )
        
        ;; Update equipment last maintenance date
        (map-set equipment
            { equipment-id: (get equipment-id maintenance-data) }
            (merge equip-data { last-maintenance: block-height })
        )
        
        (ok true)
    )
)

;; Update equipment operational status
(define-public (update-equipment-status (equipment-id uint) (is-operational bool))
    (let
        (
            (equip-data (unwrap! (map-get? equipment { equipment-id: equipment-id }) err-not-found))
        )
        (asserts! (is-eq (get owner equip-data) tx-sender) err-unauthorized)
        
        (map-set equipment
            { equipment-id: equipment-id }
            (merge equip-data { is-operational: is-operational })
        )
        (ok true)
    )
)

;; Archive heritage item
(define-public (archive-heritage-item
    (item-type (string-ascii 50))
    (item-id uint)
    (description (string-utf8 1000))
    (historical-significance (string-utf8 500))
    (provenance (string-utf8 500)))
    (let
        (
            (new-archive-id (+ (var-get archive-id-nonce) u1))
        )
        (asserts! (> (len description) u0) err-invalid-input)
        
        (map-set heritage-archive
            { archive-id: new-archive-id }
            {
                item-type: item-type,
                item-id: item-id,
                description: description,
                historical-significance: historical-significance,
                provenance: provenance,
                archived-by: tx-sender,
                archived-at: block-height
            }
        )
        (var-set archive-id-nonce new-archive-id)
        (ok new-archive-id)
    )
)

;; Certify equipment safety
(define-public (certify-equipment-safety (equipment-id uint))
    (let
        (
            (equip-data (unwrap! (map-get? equipment { equipment-id: equipment-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set equipment
            { equipment-id: equipment-id }
            (merge equip-data { safety-certified: true })
        )
        (ok true)
    )
)

