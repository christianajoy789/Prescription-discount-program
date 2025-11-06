;; title: discount-coordinator
;; version: 1.0.0
;; summary: Pharmaceutical savings platform coordinating discount programs and group rates
;; description: Manages discount programs, verifies eligibility, processes savings, and tracks medication costs for uninsured patients

;; ====================================
;; Constants
;; ====================================

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-not-eligible (err u104))
(define-constant err-inactive-program (err u105))
(define-constant err-invalid-discount (err u106))
(define-constant err-patient-not-enrolled (err u107))

;; ====================================
;; Data Variables
;; ====================================

(define-data-var program-counter uint u0)
(define-data-var prescription-counter uint u0)
(define-data-var total-savings uint u0)
(define-data-var total-patients uint u0)

;; ====================================
;; Data Maps
;; ====================================

;; Discount programs with eligibility criteria
(define-map discount-programs
  { program-id: uint }
  {
    name: (string-ascii 100),
    discount-rate: uint,
    max-income: uint,
    is-active: bool,
    total-uses: uint,
    total-savings: uint
  }
)

;; Patient enrollment and eligibility
(define-map patients
  { patient: principal }
  {
    income: uint,
    has-insurance: bool,
    is-eligible: bool,
    enrolled-program: uint,
    total-savings: uint,
    prescription-count: uint
  }
)

;; Prescription records
(define-map prescriptions
  { prescription-id: uint }
  {
    patient: principal,
    medication-name: (string-ascii 100),
    original-price: uint,
    discounted-price: uint,
    savings: uint,
    program-id: uint,
    timestamp: uint
  }
)

;; Group rate tracking based on patient volume
(define-map group-rates
  { tier: uint }
  {
    min-patients: uint,
    bonus-discount: uint,
    description: (string-ascii 100)
  }
)

;; ====================================
;; Administrative Functions
;; ====================================

;; Register a new discount program
(define-public (register-program (name (string-ascii 100)) (discount-rate uint) (max-income uint))
  (let
    (
      (new-program-id (+ (var-get program-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (> discount-rate u0) (<= discount-rate u100)) err-invalid-discount)
    (asserts! (> max-income u0) err-invalid-amount)
    
    (map-set discount-programs
      { program-id: new-program-id }
      {
        name: name,
        discount-rate: discount-rate,
        max-income: max-income,
        is-active: true,
        total-uses: u0,
        total-savings: u0
      }
    )
    
    (var-set program-counter new-program-id)
    (ok new-program-id)
  )
)

;; Update program active status
(define-public (update-program-status (program-id uint) (active bool))
  (let
    (
      (program (unwrap! (map-get? discount-programs { program-id: program-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set discount-programs
      { program-id: program-id }
      (merge program { is-active: active })
    )
    (ok true)
  )
)

;; Update program discount rate
(define-public (update-program-discount (program-id uint) (new-discount uint))
  (let
    (
      (program (unwrap! (map-get? discount-programs { program-id: program-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (> new-discount u0) (<= new-discount u100)) err-invalid-discount)
    
    (map-set discount-programs
      { program-id: program-id }
      (merge program { discount-rate: new-discount })
    )
    (ok true)
  )
)

;; Configure group rate tiers
(define-public (set-group-rate (tier uint) (min-patients uint) (bonus-discount uint) (description (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= bonus-discount u50) err-invalid-discount)
    
    (map-set group-rates
      { tier: tier }
      {
        min-patients: min-patients,
        bonus-discount: bonus-discount,
        description: description
      }
    )
    (ok true)
  )
)

;; ====================================
;; Patient Management Functions
;; ====================================

;; Enroll patient and verify eligibility
(define-public (enroll-patient (patient principal) (income uint) (has-insurance bool))
  (let
    (
      (is-eligible (and (not has-insurance) (> income u0)))
    )
    (asserts! (is-none (map-get? patients { patient: patient })) err-already-exists)
    
    (map-set patients
      { patient: patient }
      {
        income: income,
        has-insurance: has-insurance,
        is-eligible: is-eligible,
        enrolled-program: u0,
        total-savings: u0,
        prescription-count: u0
      }
    )
    
    (var-set total-patients (+ (var-get total-patients) u1))
    (ok is-eligible)
  )
)

;; Update patient eligibility status
(define-public (update-patient-status (patient principal) (income uint) (has-insurance bool))
  (let
    (
      (patient-data (unwrap! (map-get? patients { patient: patient }) err-not-found))
      (is-eligible (and (not has-insurance) (> income u0)))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set patients
      { patient: patient }
      (merge patient-data {
        income: income,
        has-insurance: has-insurance,
        is-eligible: is-eligible
      })
    )
    (ok is-eligible)
  )
)

;; Assign patient to discount program
(define-public (assign-to-program (patient principal) (program-id uint))
  (let
    (
      (patient-data (unwrap! (map-get? patients { patient: patient }) err-not-found))
      (program (unwrap! (map-get? discount-programs { program-id: program-id }) err-not-found))
    )
    (asserts! (get is-eligible patient-data) err-not-eligible)
    (asserts! (get is-active program) err-inactive-program)
    (asserts! (<= (get income patient-data) (get max-income program)) err-not-eligible)
    
    (map-set patients
      { patient: patient }
      (merge patient-data { enrolled-program: program-id })
    )
    (ok true)
  )
)

;; ====================================
;; Transaction Processing Functions
;; ====================================

;; Process prescription purchase with discount
(define-public (process-prescription (patient principal) (medication-name (string-ascii 100)) (original-price uint) (program-id uint))
  (let
    (
      (patient-data (unwrap! (map-get? patients { patient: patient }) err-patient-not-enrolled))
      (program (unwrap! (map-get? discount-programs { program-id: program-id }) err-not-found))
      (discount-amount (calculate-discount-amount original-price (get discount-rate program)))
      (bonus-discount (get-bonus-discount))
      (total-discount (+ discount-amount bonus-discount))
      (final-discount (if (<= total-discount original-price) total-discount original-price))
      (discounted-price (- original-price final-discount))
      (new-prescription-id (+ (var-get prescription-counter) u1))
    )
    (asserts! (get is-eligible patient-data) err-not-eligible)
    (asserts! (get is-active program) err-inactive-program)
    (asserts! (> original-price u0) err-invalid-amount)
    (asserts! (is-eq (get enrolled-program patient-data) program-id) err-not-eligible)
    
    ;; Record prescription
    (map-set prescriptions
      { prescription-id: new-prescription-id }
      {
        patient: patient,
        medication-name: medication-name,
        original-price: original-price,
        discounted-price: discounted-price,
        savings: final-discount,
        program-id: program-id,
        timestamp: block-height
      }
    )
    
    ;; Update patient stats
    (map-set patients
      { patient: patient }
      (merge patient-data {
        total-savings: (+ (get total-savings patient-data) final-discount),
        prescription-count: (+ (get prescription-count patient-data) u1)
      })
    )
    
    ;; Update program stats
    (map-set discount-programs
      { program-id: program-id }
      (merge program {
        total-uses: (+ (get total-uses program) u1),
        total-savings: (+ (get total-savings program) final-discount)
      })
    )
    
    ;; Update global stats
    (var-set prescription-counter new-prescription-id)
    (var-set total-savings (+ (var-get total-savings) final-discount))
    
    (ok {
      prescription-id: new-prescription-id,
      discounted-price: discounted-price,
      savings: final-discount
    })
  )
)

;; ====================================
;; Read-Only Functions
;; ====================================

;; Get discount program information
(define-read-only (get-program-info (program-id uint))
  (ok (unwrap! (map-get? discount-programs { program-id: program-id }) err-not-found))
)

;; Get patient information
(define-read-only (get-patient-info (patient principal))
  (ok (unwrap! (map-get? patients { patient: patient }) err-not-found))
)

;; Get prescription details
(define-read-only (get-prescription-details (prescription-id uint))
  (ok (unwrap! (map-get? prescriptions { prescription-id: prescription-id }) err-not-found))
)

;; Get patient total savings
(define-read-only (get-patient-savings (patient principal))
  (let
    (
      (patient-data (unwrap! (map-get? patients { patient: patient }) err-not-found))
    )
    (ok (get total-savings patient-data))
  )
)

;; Get total programs registered
(define-read-only (get-total-programs)
  (ok (var-get program-counter))
)

;; Get total prescriptions processed
(define-read-only (get-total-prescriptions)
  (ok (var-get prescription-counter))
)

;; Get platform-wide total savings
(define-read-only (get-platform-savings)
  (ok (var-get total-savings))
)

;; Get total enrolled patients
(define-read-only (get-total-patients)
  (ok (var-get total-patients))
)

;; Get group rate tier information
(define-read-only (get-group-rate-info (tier uint))
  (ok (map-get? group-rates { tier: tier }))
)

;; Check if patient is eligible for a program
(define-read-only (check-eligibility (patient principal) (program-id uint))
  (let
    (
      (patient-data (unwrap! (map-get? patients { patient: patient }) err-not-found))
      (program (unwrap! (map-get? discount-programs { program-id: program-id }) err-not-found))
    )
    (ok (and
      (get is-eligible patient-data)
      (get is-active program)
      (<= (get income patient-data) (get max-income program))
    ))
  )
)

;; ====================================
;; Private Helper Functions
;; ====================================

;; Calculate discount amount based on rate
(define-private (calculate-discount-amount (price uint) (rate uint))
  (/ (* price rate) u100)
)

;; Get bonus discount based on total patients (group rate)
(define-private (get-bonus-discount)
  (let
    (
      (total (var-get total-patients))
    )
    (if (>= total u1000)
      u15
      (if (>= total u500)
        u10
        (if (>= total u100)
          u5
          u0
        )
      )
    )
  )
)

;; Verify patient enrollment status
(define-private (is-patient-enrolled (patient principal))
  (is-some (map-get? patients { patient: patient }))
)

;; Check if program is valid and active
(define-private (is-program-valid (program-id uint))
  (match (map-get? discount-programs { program-id: program-id })
    program (get is-active program)
    false
  )
)

