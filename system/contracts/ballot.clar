;; Ballot System Contract
;; This contract implements a secure and flexible ballot system on the Stacks blockchain


;; Error codes
(define-constant ERR-ACCESS-DENIED (err u100))
(define-constant ERR-DUPLICATE-BALLOT (err u101))
(define-constant ERR-BALLOT-NOT-EXISTS (err u102))
(define-constant ERR-BALLOT-EXPIRED (err u103))
(define-constant ERR-BALLOT-STILL-ACTIVE (err u104))
(define-constant ERR-INVALID-CHOICE (err u105))
(define-constant ERR-FORBIDDEN-CALLER (err u106))
(define-constant ERR-THRESHOLD-NOT-REACHED (err u107))
(define-constant ERR-NO-CHOICES-PROVIDED (err u108))
(define-constant ERR-INVALID-INFLUENCE (err u109))

;; Data structures
(define-map ballots 
  { ballot-id: uint }
  {
    subject: (string-utf8 256),
    details: (string-utf8 1024),
    initiator: principal,
    launch-block: uint,
    close-block: uint,
    choices: (list 10 (string-utf8 64)),
    is-live: bool,
    threshold-count: uint
  }
)

(define-map ballots-cast
  { ballot-id: uint, participant: principal }
  { choice-idx: uint }
)

(define-map choice-tallies
  { ballot-id: uint, choice-idx: uint }
  { tally: uint }
)

(define-map participant-influence
  { participant: principal }
  { influence: uint }
)

(define-map ballot-outcomes
  { ballot-id: uint }
  {
    winner-choice-idx: uint,
    winner-choice-tally: uint,
    total-ballots: uint,
    is-concluded: bool
  }
)

;; Variables
(define-data-var ballot-counter uint u0)
(define-data-var system-admin principal tx-sender)

;; Read-only functions

(define-read-only (get-ballot-counter)
  (var-get ballot-counter)
)

(define-read-only (get-ballot-info (ballot-id uint))
  (map-get? ballots { ballot-id: ballot-id })
)

(define-read-only (get-participant-ballot (ballot-id uint) (participant principal))
  (map-get? ballots-cast { ballot-id: ballot-id, participant: participant })
)

(define-read-only (get-choice-tally (ballot-id uint) (choice-idx uint))
  (default-to { tally: u0 } 
    (map-get? choice-tallies { ballot-id: ballot-id, choice-idx: choice-idx }))
)

(define-read-only (get-participant-influence (participant principal))
  (default-to { influence: u1 } 
    (map-get? participant-influence { participant: participant }))
)

(define-read-only (get-ballot-outcome (ballot-id uint))
  (map-get? ballot-outcomes { ballot-id: ballot-id })
)

(define-read-only (has-participant-voted (ballot-id uint) (participant principal))
  (is-some (map-get? ballots-cast { ballot-id: ballot-id, participant: participant }))
)

(define-read-only (is-ballot-active (ballot-id uint))
  (match (map-get? ballots { ballot-id: ballot-id })
    ballot-info (and
              (get is-live ballot-info)
              (>= block-height (get launch-block ballot-info))
              (<= block-height (get close-block ballot-info)))
    false
  )
)

;; Create a new ballot
(define-public (launch-ballot 
                (subject (string-utf8 256)) 
                (details (string-utf8 1024)) 
                (choices (list 10 (string-utf8 64)))
                (duration uint)
                (threshold-count uint))
  (let ((ballot-id (var-get ballot-counter))
        (launch-block (+ block-height u1))
        (validated-duration (if (and (> duration u0) (< duration u1000000)) duration u1000))
        (close-block (+ block-height validated-duration))
        (choice-count (len choices))
        (validated-threshold (if (> threshold-count u1000000) u1000000 threshold-count)))
    
    ;; Verify inputs
    (asserts! (> (len subject) u0) ERR-NO-CHOICES-PROVIDED)
    (asserts! (> (len details) u0) ERR-NO-CHOICES-PROVIDED)
    (asserts! (> choice-count u0) ERR-NO-CHOICES-PROVIDED)
    (asserts! (> validated-duration u0) ERR-INVALID-CHOICE)
    
    ;; Store the ballot details
    (map-set ballots
      { ballot-id: ballot-id }
      {
        subject: subject,
        details: details,
        initiator: tx-sender,
        launch-block: launch-block,
        close-block: close-block,
        choices: choices,
        is-live: true,
        threshold-count: validated-threshold
      }
    )
    
    ;; Initialize choice tallies
    (setup-choice-0 ballot-id)
    (setup-choice-1 ballot-id)
    (setup-choice-2 ballot-id)
    (setup-choice-3 ballot-id)
    (setup-choice-4 ballot-id)
    (setup-choice-5 ballot-id)
    (setup-choice-6 ballot-id)
    (setup-choice-7 ballot-id)
    (setup-choice-8 ballot-id)
    (setup-choice-9 ballot-id)
    
    ;; Increment the ballot counter
    (var-set ballot-counter (+ ballot-id u1))
    
    ;; Return success with the new ballot ID
    (ok ballot-id)
  )
)

;; Individual choice initializers to avoid circular dependencies
(define-private (setup-choice-0 (ballot-id uint))
  (map-set choice-tallies
    { ballot-id: ballot-id, choice-idx: u0 }
    { tally: u0 }
  )
)

(define-private (setup-choice-1 (ballot-id uint))
  (map-set choice-tallies
    { ballot-id: ballot-id, choice-idx: u1 }
    { tally: u0 }
  )
)

(define-private (setup-choice-2 (ballot-id uint))
  (map-set choice-tallies
    { ballot-id: ballot-id, choice-idx: u2 }
    { tally: u0 }
  )
)

(define-private (setup-choice-3 (ballot-id uint))
  (map-set choice-tallies
    { ballot-id: ballot-id, choice-idx: u3 }
    { tally: u0 }
  )
)

(define-private (setup-choice-4 (ballot-id uint))
  (map-set choice-tallies
    { ballot-id: ballot-id, choice-idx: u4 }
    { tally: u0 }
  )
)

(define-private (setup-choice-5 (ballot-id uint))
  (map-set choice-tallies
    { ballot-id: ballot-id, choice-idx: u5 }
    { tally: u0 }
  )
)

(define-private (setup-choice-6 (ballot-id uint))
  (map-set choice-tallies
    { ballot-id: ballot-id, choice-idx: u6 }
    { tally: u0 }
  )
)

(define-private (setup-choice-7 (ballot-id uint))
  (map-set choice-tallies
    { ballot-id: ballot-id, choice-idx: u7 }
    { tally: u0 }
  )
)

(define-private (setup-choice-8 (ballot-id uint))
  (map-set choice-tallies
    { ballot-id: ballot-id, choice-idx: u8 }
    { tally: u0 }
  )
)

(define-private (setup-choice-9 (ballot-id uint))
  (map-set choice-tallies
    { ballot-id: ballot-id, choice-idx: u9 }
    { tally: u0 }
  )
)

;; Cast a ballot for a choice
(define-public (cast-ballot (ballot-id uint) (choice-idx uint))
  (let ((participant tx-sender)
        (influence (get influence (get-participant-influence participant))))
    
    ;; Check if the ballot exists
    (asserts! (is-some (map-get? ballots { ballot-id: ballot-id }))
              ERR-BALLOT-NOT-EXISTS)
    
    (let ((ballot-info (unwrap-panic (map-get? ballots { ballot-id: ballot-id }))))
      ;; Check if ballot is active
      (asserts! (is-ballot-active ballot-id) ERR-BALLOT-EXPIRED)
      
      ;; Check if the choice is valid
      (asserts! (< choice-idx (len (get choices ballot-info))) ERR-INVALID-CHOICE)
      
      ;; Check if user has already voted
      (asserts! (not (has-participant-voted ballot-id participant)) ERR-DUPLICATE-BALLOT)
      
      ;; Record the ballot
      (map-set ballots-cast
        { ballot-id: ballot-id, participant: participant }
        { choice-idx: choice-idx }
      )
      
      ;; Update the choice tally
      (let ((current-tally (get tally (get-choice-tally ballot-id choice-idx))))
        (map-set choice-tallies
          { ballot-id: ballot-id, choice-idx: choice-idx }
          { tally: (+ current-tally influence) }
        )
      )
      
      (ok true)
    )
  )
)

;; Conclude and compute the results of a ballot
(define-public (conclude-ballot (ballot-id uint))
  (let ((ballot-info (unwrap! (map-get? ballots { ballot-id: ballot-id }) ERR-BALLOT-NOT-EXISTS)))
    ;; Check if ballot period has ended
    (asserts! (> block-height (get close-block ballot-info)) ERR-BALLOT-STILL-ACTIVE)
    
    ;; Check if ballot is still live
    (asserts! (get is-live ballot-info) ERR-BALLOT-EXPIRED)
    
    ;; Calculate results - explicitly check each choice
    (let (
        (tally-0 (get tally (get-choice-tally ballot-id u0)))
        (tally-1 (get tally (get-choice-tally ballot-id u1)))
        (tally-2 (get tally (get-choice-tally ballot-id u2)))
        (tally-3 (get tally (get-choice-tally ballot-id u3)))
        (tally-4 (get tally (get-choice-tally ballot-id u4)))
        (tally-5 (get tally (get-choice-tally ballot-id u5)))
        (tally-6 (get tally (get-choice-tally ballot-id u6)))
        (tally-7 (get tally (get-choice-tally ballot-id u7)))
        (tally-8 (get tally (get-choice-tally ballot-id u8)))
        (tally-9 (get tally (get-choice-tally ballot-id u9)))
        (choice-count (len (get choices ballot-info)))
      )
      
      ;; Calculate total ballots
      (let (
          (total-ballots (+ tally-0 (+ tally-1 (+ tally-2 (+ tally-3 (+ tally-4 (+ tally-5 (+ tally-6 (+ tally-7 (+ tally-8 tally-9))))))))))
          
          ;; Find winning choice - explicit comparison to avoid recursion
          (best-tally tally-0)
          (best-idx u0)
          
          ;; Compare each choice against current best
          (best-tally-1 (if (> tally-1 best-tally) tally-1 best-tally))
          (best-idx-1 (if (> tally-1 best-tally) u1 best-idx))
          
          (best-tally-2 (if (> tally-2 best-tally-1) tally-2 best-tally-1))
          (best-idx-2 (if (> tally-2 best-tally-1) u2 best-idx-1))
          
          (best-tally-3 (if (> tally-3 best-tally-2) tally-3 best-tally-2))
          (best-idx-3 (if (> tally-3 best-tally-2) u3 best-idx-2))
          
          (best-tally-4 (if (> tally-4 best-tally-3) tally-4 best-tally-3))
          (best-idx-4 (if (> tally-4 best-tally-3) u4 best-idx-3))
          
          (best-tally-5 (if (> tally-5 best-tally-4) tally-5 best-tally-4))
          (best-idx-5 (if (> tally-5 best-tally-4) u5 best-idx-4))
          
          (best-tally-6 (if (> tally-6 best-tally-5) tally-6 best-tally-5))
          (best-idx-6 (if (> tally-6 best-tally-5) u6 best-idx-5))
          
          (best-tally-7 (if (> tally-7 best-tally-6) tally-7 best-tally-6))
          (best-idx-7 (if (> tally-7 best-tally-6) u7 best-idx-6))
          
          (best-tally-8 (if (> tally-8 best-tally-7) tally-8 best-tally-7))
          (best-idx-8 (if (> tally-8 best-tally-7) u8 best-idx-7))
          
          (best-tally-9 (if (> tally-9 best-tally-8) tally-9 best-tally-8))
          (best-idx-9 (if (> tally-9 best-tally-8) u9 best-idx-8))
        )
        
        ;; Check minimum threshold
        (asserts! (>= total-ballots (get threshold-count ballot-info)) ERR-THRESHOLD-NOT-REACHED)
        
        ;; Set ballot as inactive
        (map-set ballots
          { ballot-id: ballot-id }
          (merge ballot-info { is-live: false })
        )
        
        ;; Store the results
        (map-set ballot-outcomes
          { ballot-id: ballot-id }
          {
            winner-choice-idx: best-idx-9,
            winner-choice-tally: best-tally-9,
            total-ballots: total-ballots,
            is-concluded: true
          }
        )
        
        (ok best-idx-9)
      )
    )
  )
)

;; Change a participant's influence (only callable by system admin)
(define-public (set-participant-influence (participant principal) (influence uint))
  (let ((validated-influence (if (and (> influence u0) (< influence u1000000)) influence u1)))
    ;; Only system admin can set influence
    (asserts! (is-eq tx-sender (var-get system-admin)) ERR-FORBIDDEN-CALLER)
    
    ;; Validate participant principal
    (asserts! (not (is-eq participant 'SP000000000000000000002Q6VF78)) ERR-INVALID-INFLUENCE)
    
    ;; Influence must be at least 1
    (asserts! (> validated-influence u0) ERR-INVALID-INFLUENCE)
    
    ;; Set the influence
    (map-set participant-influence
      { participant: participant }
      { influence: validated-influence }
    )
    
    (ok true)
  )
)

;; Cancel a ballot (only callable by the ballot initiator or system admin)
(define-public (cancel-ballot (ballot-id uint))
  (let ((ballot-info (unwrap! (map-get? ballots { ballot-id: ballot-id }) ERR-BALLOT-NOT-EXISTS))
        (validated-ballot-id (if (< ballot-id u1000000) ballot-id u0)))
    ;; Validate ballot ID
    (asserts! (> validated-ballot-id u0) ERR-BALLOT-NOT-EXISTS)
    
    ;; Check authorization (initiator or system admin)
    (asserts! (or 
              (is-eq tx-sender (get initiator ballot-info))
              (is-eq tx-sender (var-get system-admin)))
            ERR-ACCESS-DENIED)
    
    ;; Set as inactive
    (map-set ballots
      { ballot-id: validated-ballot-id }
      (merge ballot-info { is-live: false })
    )
    
    (ok true)
  )
)

;; Transfer system administration
(define-public (transfer-admin-rights (new-admin principal))
  (let ((validated-admin (if (not (is-eq new-admin 'SP000000000000000000002Q6VF78)) new-admin tx-sender)))
    ;; Only current admin can transfer rights
    (asserts! (is-eq tx-sender (var-get system-admin)) ERR-ACCESS-DENIED)
    
    ;; Validate new admin is not burn address
    (asserts! (not (is-eq validated-admin 'SP000000000000000000002Q6VF78)) ERR-ACCESS-DENIED)
    
    ;; Set new admin
    (var-set system-admin validated-admin)
    
    (ok true)
  )
)