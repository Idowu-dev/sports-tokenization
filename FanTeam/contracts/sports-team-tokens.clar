(define-fungible-token team-token)

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-insufficient-tokens (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-team-not-found (err u104))
(define-constant err-already-voted (err u105))
(define-constant err-proposal-not-found (err u106))

;; Data Variables
(define-data-var next-team-id uint u1)
(define-data-var next-proposal-id uint u1)
(define-data-var total-token-supply uint u0)
(define-data-var reward-pool uint u0)

;; Maps
(define-map team-managers principal bool)
(define-map teams
  uint
  {
    name: (string-ascii 32),
    symbol: (string-ascii 8),
    manager: principal,
    total-tokens: uint,
    wins: uint,
    losses: uint,
    active: bool,
    created-at: uint
  })

(define-map team-balances {team-id: uint, holder: principal} uint)
(define-map fan-teams principal (list 10 uint))
(define-map team-holders uint (list 1000 principal))

(define-map proposals
  uint
  {
    team-id: uint,
    title: (string-ascii 64),
    description: (string-ascii 256),
    proposer: principal,
    votes-for: uint,
    votes-against: uint,
    voting-ends: uint,
    executed: bool,
    min-tokens-required: uint
  })

(define-map votes {proposal-id: uint, voter: principal} {vote: bool, tokens: uint})
(define-map performance-rewards {team-id: uint, season: uint} uint)

;; Public Functions

;; Initialize contract
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set team-managers contract-owner true)
    (ok true)))

;; Add team manager
(define-public (add-manager (manager principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set team-managers manager true)
    (print {action: "manager-added", manager: manager})
    (ok true)))

;; Create sports team
(define-public (create-team (name (string-ascii 32)) (symbol (string-ascii 8)) (initial-tokens uint))
  (let ((team-id (var-get next-team-id)))
    (asserts! (is-team-manager tx-sender) err-not-authorized)
    (asserts! (> initial-tokens u0) err-invalid-amount)
    (asserts! (> (len name) u0) err-invalid-amount)
    
    ;; Create team
    (map-set teams team-id {
      name: name,
      symbol: symbol,
      manager: tx-sender,
      total-tokens: initial-tokens,
      wins: u0,
      losses: u0,
      active: true,
      created-at: block-height
    })
    
    ;; Mint initial tokens to manager
    (try! (ft-mint? team-token initial-tokens tx-sender))
    (map-set team-balances {team-id: team-id, holder: tx-sender} initial-tokens)
    (var-set next-team-id (+ team-id u1))
    (var-set total-token-supply (+ (var-get total-token-supply) initial-tokens))
    
    (print {action: "team-created", team-id: team-id, name: name, tokens: initial-tokens})
    (ok team-id)))

;; Buy team tokens
(define-public (buy-tokens (team-id uint) (amount uint))
  (let ((team (unwrap! (map-get? teams team-id) err-team-not-found))
        (current-balance (get-team-balance team-id tx-sender)))
    (asserts! (get active team) err-team-not-found)
    (asserts! (> amount u0) err-invalid-amount)
    
    ;; Mint tokens to buyer
    (try! (ft-mint? team-token amount tx-sender))
    (map-set team-balances {team-id: team-id, holder: tx-sender} (+ current-balance amount))
    
    ;; Update team total tokens
    (map-set teams team-id (merge team {total-tokens: (+ (get total-tokens team) amount)}))
    (var-set total-token-supply (+ (var-get total-token-supply) amount))
    
    ;; Add to fan tracking
    (if (is-eq current-balance u0)
      (map-set fan-teams tx-sender 
        (unwrap-panic (as-max-len? (append (get-fan-teams tx-sender) team-id) u10)))
      true)
    
    (print {action: "tokens-purchased", team-id: team-id, buyer: tx-sender, amount: amount})
    (ok true)))

;; Transfer team tokens
(define-public (transfer-tokens (team-id uint) (amount uint) (recipient principal))
  (let ((sender-balance (get-team-balance team-id tx-sender)))
    (asserts! (>= sender-balance amount) err-insufficient-tokens)
    (asserts! (> amount u0) err-invalid-amount)
    
    ;; Update balances
    (map-set team-balances {team-id: team-id, holder: tx-sender} (- sender-balance amount))
    (map-set team-balances {team-id: team-id, holder: recipient} 
      (+ (get-team-balance team-id recipient) amount))
    
    ;; Transfer fungible tokens
    (try! (ft-transfer? team-token amount tx-sender recipient))
    
    (print {action: "tokens-transferred", team-id: team-id, from: tx-sender, to: recipient, amount: amount})
    (ok true)))

;; Create governance proposal
(define-public (create-proposal 
  (team-id uint) 
  (title (string-ascii 64)) 
  (description (string-ascii 256))
  (min-tokens uint))
  (let ((proposal-id (var-get next-proposal-id))
        (team (unwrap! (map-get? teams team-id) err-team-not-found)))
    (asserts! (>= (get-team-balance team-id tx-sender) min-tokens) err-insufficient-tokens)
    (asserts! (> (len title) u0) err-invalid-amount)
    
    (map-set proposals proposal-id {
      team-id: team-id,
      title: title,
      description: description,
      proposer: tx-sender,
      votes-for: u0,
      votes-against: u0,
      voting-ends: (+ block-height u1008), ;; ~1 week
      executed: false,
      min-tokens-required: min-tokens
    })
    
    (var-set next-proposal-id (+ proposal-id u1))
    (print {action: "proposal-created", proposal-id: proposal-id, team-id: team-id, proposer: tx-sender})
    (ok proposal-id)))

;; Vote on proposal
(define-public (vote-proposal (proposal-id uint) (support bool))
  (let ((proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
        (vote-key {proposal-id: proposal-id, voter: tx-sender})
        (voter-tokens (get-team-balance (get team-id proposal) tx-sender)))
    (asserts! (> voter-tokens u0) err-insufficient-tokens)
    (asserts! (< block-height (get voting-ends proposal)) err-proposal-not-found)
    (asserts! (is-none (map-get? votes vote-key)) err-already-voted)
    
    ;; Record vote
    (map-set votes vote-key {vote: support, tokens: voter-tokens})
    
    ;; Update proposal vote counts
    (if support
      (map-set proposals proposal-id 
        (merge proposal {votes-for: (+ (get votes-for proposal) voter-tokens)}))
      (map-set proposals proposal-id 
        (merge proposal {votes-against: (+ (get votes-against proposal) voter-tokens)})))
    
    (print {action: "voted", proposal-id: proposal-id, voter: tx-sender, support: support, tokens: voter-tokens})
    (ok true)))

;; Update team performance (manager only)
(define-public (update-performance (team-id uint) (wins uint) (losses uint))
  (let ((team (unwrap! (map-get? teams team-id) err-team-not-found)))
    (asserts! (is-eq tx-sender (get manager team)) err-not-authorized)
    (map-set teams team-id (merge team {wins: wins, losses: losses}))
    (print {action: "performance-updated", team-id: team-id, wins: wins, losses: losses})
    (ok true)))

;; Distribute performance rewards
(define-public (distribute-rewards (team-id uint) (season uint) (reward-amount uint))
  (let ((team (unwrap! (map-get? teams team-id) err-team-not-found)))
    (asserts! (is-eq tx-sender (get manager team)) err-not-authorized)
    (asserts! (> reward-amount u0) err-invalid-amount)
    (map-set performance-rewards {team-id: team-id, season: season} reward-amount)
    (var-set reward-pool (+ (var-get reward-pool) reward-amount))
    (print {action: "rewards-distributed", team-id: team-id, season: season, amount: reward-amount})
    (ok true)))

;; Read-only Functions

;; Check if principal is team manager
(define-read-only (is-team-manager (user principal))
  (default-to false (map-get? team-managers user)))

;; Get team details
(define-read-only (get-team (team-id uint))
  (map-get? teams team-id))

;; Get team token balance
(define-read-only (get-team-balance (team-id uint) (holder principal))
  (default-to u0 (map-get? team-balances {team-id: team-id, holder: holder})))

;; Get fan's teams
(define-read-only (get-fan-teams (fan principal))
  (default-to (list) (map-get? fan-teams fan)))

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id))

;; Get vote details
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes {proposal-id: proposal-id, voter: voter}))

;; Calculate team win percentage
(define-read-only (get-win-percentage (team-id uint))
  (match (map-get? teams team-id)
    team-data (let ((total-games (+ (get wins team-data) (get losses team-data))))
      (if (> total-games u0)
        (/ (* (get wins team-data) u100) total-games)
        u0))
    u0))

;; Get contract statistics
(define-read-only (get-platform-stats)
  {
    total-teams: (- (var-get next-team-id) u1),
    total-proposals: (- (var-get next-proposal-id) u1),
    total-tokens: (var-get total-token-supply),
    reward-pool: (var-get reward-pool)
  })