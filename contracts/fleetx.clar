;; FleetX - Blockchain Fleet Tracking System
;; Immutable records of vehicle movements, maintenance, fuel, and driver assignments

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-contract-paused (err u105))

;; Data Variables
(define-data-var vehicle-counter uint u0)
(define-data-var movement-counter uint u0)
(define-data-var maintenance-counter uint u0)
(define-data-var fuel-counter uint u0)
(define-data-var driver-counter uint u0)
(define-data-var contract-paused bool false)

;; Vehicle Status Types
(define-constant status-active u1)
(define-constant status-inactive u2)
(define-constant status-maintenance u3)
(define-constant status-retired u4)

;; Data Maps

;; Vehicle Information
(define-map vehicles
  { vehicle-id: uint }
  {
    make: (string-ascii 50),
    model: (string-ascii 50),
    year: uint,
    vin: (string-ascii 17),
    license-plate: (string-ascii 20),
    status: uint,
    total-mileage: uint,
    registered-at: uint,
    registered-by: principal,
    current-driver: (optional principal)
  }
)

;; Movement Records
(define-map movements
  { movement-id: uint }
  {
    vehicle-id: uint,
    start-latitude: int,
    start-longitude: int,
    end-latitude: int,
    end-longitude: int,
    distance: uint,
    timestamp: uint,
    driver: principal,
    purpose: (string-ascii 100)
  }
)

;; Maintenance Records
(define-map maintenance-records
  { maintenance-id: uint }
  {
    vehicle-id: uint,
    description: (string-ascii 200),
    cost: uint,
    service-provider: (string-ascii 100),
    performed-at: uint,
    recorded-by: principal
  }
)

;; Fuel Records
(define-map fuel-records
  { fuel-id: uint }
  {
    vehicle-id: uint,
    quantity: uint,
    cost: uint,
    station: (string-ascii 100),
    odometer: uint,
    timestamp: uint,
    recorded-by: principal
  }
)

;; Driver Information
(define-map drivers
  { driver-id: uint }
  {
    driver-address: principal,
    name: (string-ascii 100),
    license-number: (string-ascii 50),
    license-expiry: uint,
    registered-at: uint,
    active: bool
  }
)

;; Vehicle Statistics
(define-map vehicle-stats
  { vehicle-id: uint }
  {
    total-movements: uint,
    total-maintenance: uint,
    total-fuel: uint,
    total-cost: uint,
    last-movement: uint
  }
)

;; Private Functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (is-paused)
  (var-get contract-paused)
)

;; Administrative Functions

(define-public (pause-contract)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

;; Vehicle Management Functions

(define-public (register-vehicle (make (string-ascii 50)) (model (string-ascii 50)) (year uint) (vin (string-ascii 17)) (license-plate (string-ascii 20)))
  (let
    (
      (new-vehicle-id (+ (var-get vehicle-counter) u1))
    )
    (asserts! (not (is-paused)) err-contract-paused)
    (asserts! (> year u1900) err-invalid-input)
    (asserts! (> (len vin) u0) err-invalid-input)
    (asserts! (> (len license-plate) u0) err-invalid-input)
    
    (map-set vehicles
      { vehicle-id: new-vehicle-id }
      {
        make: make,
        model: model,
        year: year,
        vin: vin,
        license-plate: license-plate,
        status: status-active,
        total-mileage: u0,
        registered-at: stacks-block-height,
        registered-by: tx-sender,
        current-driver: none
      }
    )
    
    (map-set vehicle-stats
      { vehicle-id: new-vehicle-id }
      {
        total-movements: u0,
        total-maintenance: u0,
        total-fuel: u0,
        total-cost: u0,
        last-movement: u0
      }
    )
    
    (var-set vehicle-counter new-vehicle-id)
    (ok new-vehicle-id)
  )
)

(define-public (update-vehicle-status (vehicle-id uint) (new-status uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (not (is-paused)) err-contract-paused)
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (<= new-status status-retired) err-invalid-input)
    (asserts! (>= new-status status-active) err-invalid-input)
    
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { status: new-status })
    )
    (ok true)
  )
)

;; Movement Tracking Functions

(define-public (record-movement (vehicle-id uint) (start-lat int) (start-lon int) (end-lat int) (end-lon int) (distance uint) (timestamp uint) (purpose (string-ascii 100)))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
      (stats (unwrap! (map-get? vehicle-stats { vehicle-id: vehicle-id }) err-not-found))
      (new-movement-id (+ (var-get movement-counter) u1))
    )
    (asserts! (not (is-paused)) err-contract-paused)
    (asserts! (is-eq (get status vehicle) status-active) err-unauthorized)
    (asserts! (> distance u0) err-invalid-input)
    (asserts! (> timestamp u0) err-invalid-input)
    
    (map-set movements
      { movement-id: new-movement-id }
      {
        vehicle-id: vehicle-id,
        start-latitude: start-lat,
        start-longitude: start-lon,
        end-latitude: end-lat,
        end-longitude: end-lon,
        distance: distance,
        timestamp: timestamp,
        driver: tx-sender,
        purpose: purpose
      }
    )
    
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { total-mileage: (+ (get total-mileage vehicle) distance) })
    )
    
    (map-set vehicle-stats
      { vehicle-id: vehicle-id }
      (merge stats { 
        total-movements: (+ (get total-movements stats) u1),
        last-movement: timestamp
      })
    )
    
    (var-set movement-counter new-movement-id)
    (ok new-movement-id)
  )
)

;; Maintenance Management Functions

(define-public (record-maintenance (vehicle-id uint) (description (string-ascii 200)) (cost uint) (service-provider (string-ascii 100)) (performed-at uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
      (stats (unwrap! (map-get? vehicle-stats { vehicle-id: vehicle-id }) err-not-found))
      (new-maintenance-id (+ (var-get maintenance-counter) u1))
    )
    (asserts! (not (is-paused)) err-contract-paused)
    (asserts! (> (len description) u0) err-invalid-input)
    (asserts! (> performed-at u0) err-invalid-input)
    
    (map-set maintenance-records
      { maintenance-id: new-maintenance-id }
      {
        vehicle-id: vehicle-id,
        description: description,
        cost: cost,
        service-provider: service-provider,
        performed-at: performed-at,
        recorded-by: tx-sender
      }
    )
    
    (map-set vehicle-stats
      { vehicle-id: vehicle-id }
      (merge stats { 
        total-maintenance: (+ (get total-maintenance stats) u1),
        total-cost: (+ (get total-cost stats) cost)
      })
    )
    
    (var-set maintenance-counter new-maintenance-id)
    (ok new-maintenance-id)
  )
)

;; Fuel Management Functions

(define-public (record-fuel (vehicle-id uint) (quantity uint) (cost uint) (station (string-ascii 100)) (odometer uint) (timestamp uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
      (stats (unwrap! (map-get? vehicle-stats { vehicle-id: vehicle-id }) err-not-found))
      (new-fuel-id (+ (var-get fuel-counter) u1))
    )
    (asserts! (not (is-paused)) err-contract-paused)
    (asserts! (> quantity u0) err-invalid-input)
    (asserts! (> cost u0) err-invalid-input)
    (asserts! (> timestamp u0) err-invalid-input)
    
    (map-set fuel-records
      { fuel-id: new-fuel-id }
      {
        vehicle-id: vehicle-id,
        quantity: quantity,
        cost: cost,
        station: station,
        odometer: odometer,
        timestamp: timestamp,
        recorded-by: tx-sender
      }
    )
    
    (map-set vehicle-stats
      { vehicle-id: vehicle-id }
      (merge stats { 
        total-fuel: (+ (get total-fuel stats) u1),
        total-cost: (+ (get total-cost stats) cost)
      })
    )
    
    (var-set fuel-counter new-fuel-id)
    (ok new-fuel-id)
  )
)

;; Driver Management Functions

(define-public (register-driver (driver-address principal) (name (string-ascii 100)) (license-number (string-ascii 50)) (license-expiry uint))
  (let
    (
      (new-driver-id (+ (var-get driver-counter) u1))
    )
    (asserts! (not (is-paused)) err-contract-paused)
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len license-number) u0) err-invalid-input)
    (asserts! (> license-expiry stacks-block-height) err-invalid-input)
    
    (map-set drivers
      { driver-id: new-driver-id }
      {
        driver-address: driver-address,
        name: name,
        license-number: license-number,
        license-expiry: license-expiry,
        registered-at: stacks-block-height,
        active: true
      }
    )
    
    (var-set driver-counter new-driver-id)
    (ok new-driver-id)
  )
)

(define-public (assign-driver (vehicle-id uint) (driver-address principal))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (not (is-paused)) err-contract-paused)
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { current-driver: (some driver-address) })
    )
    (ok true)
  )
)

(define-public (unassign-driver (vehicle-id uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (not (is-paused)) err-contract-paused)
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { current-driver: none })
    )
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-vehicle (vehicle-id uint))
  (map-get? vehicles { vehicle-id: vehicle-id })
)

(define-read-only (get-movement (movement-id uint))
  (map-get? movements { movement-id: movement-id })
)

(define-read-only (get-maintenance-record (maintenance-id uint))
  (map-get? maintenance-records { maintenance-id: maintenance-id })
)

(define-read-only (get-fuel-record (fuel-id uint))
  (map-get? fuel-records { fuel-id: fuel-id })
)

(define-read-only (get-driver (driver-id uint))
  (map-get? drivers { driver-id: driver-id })
)

(define-read-only (get-vehicle-stats (vehicle-id uint))
  (map-get? vehicle-stats { vehicle-id: vehicle-id })
)

(define-read-only (get-total-vehicles)
  (ok (var-get vehicle-counter))
)

(define-read-only (get-total-movements)
  (ok (var-get movement-counter))
)

(define-read-only (get-total-maintenance-records)
  (ok (var-get maintenance-counter))
)

(define-read-only (get-total-fuel-records)
  (ok (var-get fuel-counter))
)

(define-read-only (get-total-drivers)
  (ok (var-get driver-counter))
)

(define-read-only (get-contract-owner)
  (ok contract-owner)
)

(define-read-only (is-contract-paused)
  (ok (var-get contract-paused))
)

(define-read-only (get-fleet-stats)
  (ok {
    total-vehicles: (var-get vehicle-counter),
    total-movements: (var-get movement-counter),
    total-maintenance: (var-get maintenance-counter),
    total-fuel: (var-get fuel-counter),
    total-drivers: (var-get driver-counter),
    contract-paused: (var-get contract-paused)
  })
)

;; title: fleetx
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

