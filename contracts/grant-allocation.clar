;; GrantAI - AI-Powered Grant Allocation Smart Contract
;; Automates the selection of impactful proposals through AI-driven scoring

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1000))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u1001))
(define-constant ERR_INVALID_AMOUNT (err u1002))
(define-constant ERR_INSUFFICIENT_FUNDS (err u1003))
(define-constant ERR_PROPOSAL_ALREADY_EXISTS (err u1004))
(define-constant ERR_EVALUATION_PERIOD_ACTIVE (err u1005))
(define-constant ERR_PROPOSAL_ALREADY_FUNDED (err u1006))
(define-constant ERR_INVALID_SCORE (err u1007))
(define-constant ERR_VOTING_ENDED (err u1008))
(define-constant ERR_ALREADY_VOTED (err u1009))
(define-constant ERR_INSUFFICIENT_VOTING_POWER (err u1010))

;; Minimum and Maximum proposal amounts in microSTX
(define-constant MIN_PROPOSAL_AMOUNT u10000000) ;; 10 STX
(define-constant MAX_PROPOSAL_AMOUNT u1000000000) ;; 1000 STX

;; Evaluation period in blocks (approx 14 days)
(define-constant EVALUATION_PERIOD u2016)

;; Scoring weights (sum = 100)
(define-constant INNOVATION_WEIGHT u25)
(define-constant FEASIBILITY_WEIGHT u25)
(define-constant IMPACT_WEIGHT u30)
(define-constant EXPERIENCE_WEIGHT u15)
(define-constant EFFICIENCY_WEIGHT u5)

;; Data Variables
(define-data-var proposal-counter uint u0)
(define-data-var total-fund-pool uint u0)
(define-data-var allocated-funds uint u0)
(define-data-var admin-principal principal CONTRACT_OWNER)

;; Data Maps

;; Proposal structure
(define-map proposals
  { proposal-id: uint }
  {
    submitter: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    amount-requested: uint,
    technical-details: (string-ascii 300),
    milestones: (list 10 uint),
    submission-block: uint,
    status: (string-ascii 20),
    total-score: uint,
    funded-amount: uint
  }
)

;; Individual scores for each proposal
(define-map proposal-scores
  { proposal-id: uint }
  {
    innovation-score: uint,
    feasibility-score: uint,
    impact-score: uint,
    experience-score: uint,
    efficiency-score: uint
  }
)

;; Voting records
(define-map votes
  { proposal-id: uint, voter: principal }
  {
    weight: uint,
    vote-type: (string-ascii 10), ;; "support" or "reject"
    vote-block: uint
  }
)

;; Voter power based on STX holdings
(define-map voter-power
  { voter: principal }
  { power: uint }
)

;; Fund allocation history
(define-map allocation-history
  { proposal-id: uint }
  {
    allocated-amount: uint,
    allocation-block: uint,
    milestones-completed: (list 10 bool),
    total-disbursed: uint
  }
)

;; Admin functions

;; Initialize fund pool
(define-public (initialize-fund-pool (amount uint))
  (begin
    (asserts! (is-eq tx-sender (var-get admin-principal)) ERR_UNAUTHORIZED)
    (var-set total-fund-pool (+ (var-get total-fund-pool) amount))
    (ok amount)
  )
)

;; Update admin principal
(define-public (set-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get admin-principal)) ERR_UNAUTHORIZED)
    (var-set admin-principal new-admin)
    (ok new-admin)
  )
)

;; Core Functions

;; Submit a new grant proposal
(define-public (submit-proposal 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (amount-requested uint)
  (technical-details (string-ascii 300))
  (milestones (list 10 uint))
)
  (let 
    (
      (new-id (+ (var-get proposal-counter) u1))
    )
    ;; Validate proposal amount
    (asserts! (and 
      (>= amount-requested MIN_PROPOSAL_AMOUNT)
      (<= amount-requested MAX_PROPOSAL_AMOUNT)
    ) ERR_INVALID_AMOUNT)
    
    ;; Check for sufficient funds in pool
    (asserts! (<= amount-requested 
      (- (var-get total-fund-pool) (var-get allocated-funds))
    ) ERR_INSUFFICIENT_FUNDS)
    
    ;; Store proposal
    (map-set proposals
      { proposal-id: new-id }
      {
        submitter: tx-sender,
        title: title,
        description: description,
        amount-requested: amount-requested,
        technical-details: technical-details,
        milestones: milestones,
        submission-block: stacks-block-height,
        status: "submitted",
        total-score: u0,
        funded-amount: u0
      }
    )
    
    ;; Initialize scores to zero
    (map-set proposal-scores
      { proposal-id: new-id }
      {
        innovation-score: u0,
        feasibility-score: u0,
        impact-score: u0,
        experience-score: u0,
        efficiency-score: u0
      }
    )
    
    ;; Update counter
    (var-set proposal-counter new-id)
    (ok new-id)
  )
)

;; AI scoring function (simulates AI evaluation)
(define-public (score-proposal
  (proposal-id uint)
  (innovation-score uint)
  (feasibility-score uint)
  (impact-score uint)
  (experience-score uint)
  (efficiency-score uint)
)
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
      (total-weighted-score (+ 
        (* innovation-score INNOVATION_WEIGHT)
        (* feasibility-score FEASIBILITY_WEIGHT)
        (* impact-score IMPACT_WEIGHT)
        (* experience-score EXPERIENCE_WEIGHT)
        (* efficiency-score EFFICIENCY_WEIGHT)
      ))
    )
    ;; Only admin can score proposals (simulating AI system)
    (asserts! (is-eq tx-sender (var-get admin-principal)) ERR_UNAUTHORIZED)
    
    ;; Validate score ranges (0-100)
    (asserts! (and 
      (<= innovation-score u100)
      (<= feasibility-score u100)
      (<= impact-score u100)
      (<= experience-score u100)
      (<= efficiency-score u100)
    ) ERR_INVALID_SCORE)
    
    ;; Check if still in evaluation period
    (asserts! (< stacks-block-height 
      (+ (get submission-block proposal) EVALUATION_PERIOD)
    ) ERR_EVALUATION_PERIOD_ACTIVE)
    
    ;; Update individual scores
    (map-set proposal-scores
      { proposal-id: proposal-id }
      {
        innovation-score: innovation-score,
        feasibility-score: feasibility-score,
        impact-score: impact-score,
        experience-score: experience-score,
        efficiency-score: efficiency-score
      }
    )
    
    ;; Update proposal with total score
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal {
        total-score: (/ total-weighted-score u100),
        status: "evaluated"
      })
    )
    
    (ok total-weighted-score)
  )
)

;; Community voting function
(define-public (vote-on-proposal
  (proposal-id uint)
  (vote-type (string-ascii 10))
  (voting-power uint)
)
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
      (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
    )
    ;; Check if proposal exists and is in evaluation period
    (asserts! (< stacks-block-height 
      (+ (get submission-block proposal) EVALUATION_PERIOD)
    ) ERR_VOTING_ENDED)
    
    ;; Check if already voted
    (asserts! (is-none existing-vote) ERR_ALREADY_VOTED)
    
    ;; Validate voting power (simplified - could be based on STX holdings)
    (asserts! (> voting-power u0) ERR_INSUFFICIENT_VOTING_POWER)
    
    ;; Record vote
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      {
        weight: voting-power,
        vote-type: vote-type,
        vote-block: stacks-block-height
      }
    )
    
    ;; Update voter power record
    (map-set voter-power
      { voter: tx-sender }
      { power: voting-power }
    )
    
    (ok true)
  )
)

;; Allocate funding to approved proposals
(define-public (allocate-funding (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR_PROPOSAL_NOT_FOUND))
      (amount (get amount-requested proposal))
    )
    ;; Only admin can allocate funding
    (asserts! (is-eq tx-sender (var-get admin-principal)) ERR_UNAUTHORIZED)
    
    ;; Check if proposal is evaluated and not already funded
    (asserts! (is-eq (get status proposal) "evaluated") ERR_EVALUATION_PERIOD_ACTIVE)
    (asserts! (is-eq (get funded-amount proposal) u0) ERR_PROPOSAL_ALREADY_FUNDED)
    
    ;; Check available funds
    (asserts! (<= amount 
      (- (var-get total-fund-pool) (var-get allocated-funds))
    ) ERR_INSUFFICIENT_FUNDS)
    
    ;; Update allocated funds
    (var-set allocated-funds (+ (var-get allocated-funds) amount))
    
    ;; Update proposal status
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal {
        status: "funded",
        funded-amount: amount
      })
    )
    
    ;; Record allocation history
    (map-set allocation-history
      { proposal-id: proposal-id }
      {
        allocated-amount: amount,
        allocation-block: stacks-block-height,
        milestones-completed: (list false false false false false false false false false false),
        total-disbursed: u0
      }
    )
    
    (ok amount)
  )
)

;; Read-only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get proposal scores
(define-read-only (get-proposal-scores (proposal-id uint))
  (map-get? proposal-scores { proposal-id: proposal-id })
)

;; Get vote information
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get fund pool status
(define-read-only (get-fund-status)
  {
    total-pool: (var-get total-fund-pool),
    allocated: (var-get allocated-funds),
    available: (- (var-get total-fund-pool) (var-get allocated-funds))
  }
)

;; Get proposal counter
(define-read-only (get-proposal-count)
  (var-get proposal-counter)
)

;; Get allocation history
(define-read-only (get-allocation-history (proposal-id uint))
  (map-get? allocation-history { proposal-id: proposal-id })
)

;; Get voter power
(define-read-only (get-voter-power (voter principal))
  (map-get? voter-power { voter: voter })
)

;; Check if address is admin
(define-read-only (is-admin (address principal))
  (is-eq address (var-get admin-principal))
)

;; Get current admin
(define-read-only (get-admin)
  (var-get admin-principal)
)

;; title: grant-allocation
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

