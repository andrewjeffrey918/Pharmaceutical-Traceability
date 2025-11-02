;; Pharmaceutical Traceability - Pharma Track Validator
;; Anti-counterfeiting system for pharmaceutical products

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-dispensed (err u103))

(define-data-var medication-counter uint u0)
(define-data-var movement-counter uint u0)
(define-data-var anomaly-counter uint u0)

;; Medications registry
(define-map medications
  uint
  {
    product-id: (string-ascii 100),
    product-name: (string-ascii 100),
    manufacturer: principal,
    batch-number: (string-ascii 50),
    manufacture-date: uint,
    expiry-date: uint,
    is-authentic: bool,
    is-dispensed: bool,
    current-holder: principal
  }
)

;; Movement tracking
(define-map movements
  uint
  {
    medication-id: uint,
    from-party: principal,
    to-party: principal,
    location: (string-ascii 100),
    timestamp: uint,
    status: (string-ascii 50)
  }
)

;; Anomaly reports
(define-map anomalies
  uint
  {
    medication-id: uint,
    reported-by: principal,
    anomaly-type: (string-ascii 50),
    description: (string-ascii 200),
    timestamp: uint,
    resolved: bool
  }
)

;; Authorized parties
(define-map authorized-parties
  principal
  {
    party-name: (string-ascii 100),
    party-type: (string-ascii 50),
    is-active: bool
  }
)

(define-private (increment-medication-counter)
  (let ((current (var-get medication-counter)))
    (var-set medication-counter (+ current u1))
    current
  )
)

(define-private (increment-movement-counter)
  (let ((current (var-get movement-counter)))
    (var-set movement-counter (+ current u1))
    current
  )
)

(define-private (increment-anomaly-counter)
  (let ((current (var-get anomaly-counter)))
    (var-set anomaly-counter (+ current u1))
    current
  )
)

(define-private (is-authorized (party principal))
  (match (map-get? authorized-parties party)
    auth (get is-active auth)
    false
  )
)

;; Register authorized party
(define-public (register-party (party principal) (party-name (string-ascii 100)) (party-type (string-ascii 50)))
  (if (not (is-eq tx-sender contract-owner))
    err-owner-only
    (begin
      (map-set authorized-parties party {
        party-name: party-name,
        party-type: party-type,
        is-active: true
      })
      (ok true)
    )
  )
)

;; Register medication
(define-public (register-medication (product-id (string-ascii 100)) (product-name (string-ascii 100)) (batch-number (string-ascii 50)) (manufacture-date uint) (expiry-date uint))
  (let ((med-id (increment-medication-counter)))
    (if (not (is-authorized tx-sender))
      err-unauthorized
      (begin
        (map-set medications med-id {
          product-id: product-id,
          product-name: product-name,
          manufacturer: tx-sender,
          batch-number: batch-number,
          manufacture-date: manufacture-date,
          expiry-date: expiry-date,
          is-authentic: true,
          is-dispensed: false,
          current-holder: tx-sender
        })
        (ok med-id)
      )
    )
  )
)

;; Record movement
(define-public (record-movement (medication-id uint) (to-party principal) (location (string-ascii 100)) (status (string-ascii 50)))
  (let ((movement-id (increment-movement-counter)))
    (if (not (is-authorized tx-sender))
      err-unauthorized
      (match (map-get? medications medication-id)
        med (begin
          (map-set movements movement-id {
            medication-id: medication-id,
            from-party: tx-sender,
            to-party: to-party,
            location: location,
            timestamp: stacks-block-height,
            status: status
          })
          (map-set medications medication-id
            (merge med { current-holder: to-party })
          )
          (ok movement-id)
        )
        err-not-found
      )
    )
  )
)

;; Verify authenticity
(define-public (verify-authenticity (medication-id uint))
  (match (map-get? medications medication-id)
    med (ok (get is-authentic med))
    err-not-found
  )
)

;; Report anomaly
(define-public (report-anomaly (medication-id uint) (anomaly-type (string-ascii 50)) (description (string-ascii 200)))
  (let ((anomaly-id (increment-anomaly-counter)))
    (begin
      (map-set anomalies anomaly-id {
        medication-id: medication-id,
        reported-by: tx-sender,
        anomaly-type: anomaly-type,
        description: description,
        timestamp: stacks-block-height,
        resolved: false
      })
      (ok anomaly-id)
    )
  )
)

;; Mark as dispensed
(define-public (mark-dispensed (medication-id uint))
  (match (map-get? medications medication-id)
    med (if (is-eq tx-sender (get current-holder med))
      (begin
        (map-set medications medication-id
          (merge med { is-dispensed: true })
        )
        (ok true)
      )
      err-unauthorized
    )
    err-not-found
  )
)

;; Read-only functions
(define-read-only (get-medication-info (medication-id uint))
  (ok (map-get? medications medication-id))
)

(define-read-only (get-movement (movement-id uint))
  (ok (map-get? movements movement-id))
)

(define-read-only (get-anomaly (anomaly-id uint))
  (ok (map-get? anomalies anomaly-id))
)

(define-read-only (check-authenticity (medication-id uint))
  (match (map-get? medications medication-id)
    med (ok {
      is-authentic: (get is-authentic med),
      manufacturer: (get manufacturer med),
      is-dispensed: (get is-dispensed med)
    })
    err-not-found
  )
)

(define-read-only (get-current-holder (medication-id uint))
  (match (map-get? medications medication-id)
    med (ok (some (get current-holder med)))
    (ok none)
  )
)

(define-read-only (get-medication-counter)
  (ok (var-get medication-counter))
)

(define-read-only (get-movement-counter)
  (ok (var-get movement-counter))
)

(define-read-only (get-anomaly-counter)
  (ok (var-get anomaly-counter))
)

;; title: pharma-track-validator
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

