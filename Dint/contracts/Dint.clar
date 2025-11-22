;; Dint - Decentralized Design Contest Platform
;; A Web3-native platform for crowdsourced design with voting, milestone payments, and NFT rewards

;; =================================
;; Constants and Error Codes
;; =================================

(define-constant CONTRACT-OWNER tx-sender)

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-CONTEST-NOT-FOUND (err u101))
(define-constant ERR-INVALID-STATUS (err u102))
(define-constant ERR-SUBMISSION-NOT-FOUND (err u103))
(define-constant ERR-ALREADY-SUBMITTED (err u104))
(define-constant ERR-ALREADY-VOTED (err u105))
(define-constant ERR-INVALID-AMOUNT (err u106))
(define-constant ERR-DEADLINE-PASSED (err u107))
(define-constant ERR-DEADLINE-NOT-REACHED (err u108))
(define-constant ERR-INSUFFICIENT-FUNDS (err u109))
(define-constant ERR-INVALID-WINNER (err u110))
(define-constant ERR-ALREADY-CLAIMED (err u111))
(define-constant ERR-INVALID-PERIOD (err u112))
(define-constant ERR-NO-SUBMISSIONS (err u113))
(define-constant ERR-SELF-VOTE (err u114))
(define-constant ERR-INVALID-PERCENTAGE (err u115))
(define-constant ERR-MILESTONE-NOT-READY (err u116))
(define-constant ERR-INVALID-JUDGE (err u117))
(define-constant ERR-JUDGING-INCOMPLETE (err u118))

;; Contest statuses
(define-constant STATUS-ACTIVE u1)
(define-constant STATUS-SUBMISSION-CLOSED u2)
(define-constant STATUS-VOTING u3)
(define-constant STATUS-JUDGING u4)
(define-constant STATUS-COMPLETED u5)
(define-constant STATUS-CANCELLED u6)

;; Milestone types
(define-constant MILESTONE-SUBMISSION u1)
(define-constant MILESTONE-FINALIST u2)
(define-constant MILESTONE-WINNER u3)

;; =================================
;; Data Variables
;; =================================

(define-data-var contest-nonce uint u0)
(define-data-var submission-nonce uint u0)
(define-data-var platform-fee-bps uint u250) ;; 2.5% in basis points
(define-data-var min-contest-amount uint u10000000) ;; 10 STX minimum
(define-data-var treasury principal CONTRACT-OWNER)

;; =================================
;; Data Maps
;; =================================

(define-map contests
    uint
    {
        creator: principal,
        title: (string-utf8 100),
        description: (string-utf8 500),
        brief-uri: (string-utf8 256),
        total-prize: uint,
        submission-deadline: uint,
        voting-deadline: uint,
        judging-deadline: uint,
        status: uint,
        category: (string-ascii 50),
        min-reputation: uint,
        submission-milestone-pct: uint,
        finalist-milestone-pct: uint,
        winner-milestone-pct: uint,
        max-submissions: uint,
        total-submissions: uint,
        finalist-count: uint,
        requires-judges: bool
    }
)

(define-map submissions
    uint
    {
        contest-id: uint,
        designer: principal,
        design-uri: (string-utf8 256),
        description: (string-utf8 300),
        submitted-at: uint,
        community-votes: uint,
        weighted-score: uint,
        judge-score: uint,
        is-finalist: bool,
        is-winner: bool,
        milestone-claimed: uint,
        nft-minted: bool
    }
)

(define-map contest-submissions
    {contest-id: uint, designer: principal}
    uint
)

(define-map community-votes
    {submission-id: uint, voter: principal}
    {weight: uint, timestamp: uint}
)

(define-map judge-votes
    {contest-id: uint, judge: principal, submission-id: uint}
    {score: uint, feedback: (string-utf8 200)}
)

(define-map contest-judges
    {contest-id: uint, judge: principal}
    bool
)

(define-map designer-stats
    principal
    {
        total-submissions: uint,
        finalist-count: uint,
        win-count: uint,
        total-earnings: uint,
        reputation-score: uint,
        nft-count: uint
    }
)

(define-map voter-stats
    principal
    {
        total-votes: uint,
        reputation-score: uint,
        voting-power: uint
    }
)

(define-map contest-milestones
    {contest-id: uint, milestone-type: uint}
    {
        amount: uint,
        recipients: (list 20 principal),
        claimed-count: uint
    }
)

(define-map milestone-claims
    {contest-id: uint, designer: principal, milestone-type: uint}
    bool
)

(define-map nft-metadata
    uint
    {
        contest-id: uint,
        submission-id: uint,
        designer: principal,
        design-uri: (string-utf8 256),
        minted-at: uint
    }
)

;; =================================
;; Private Helper Functions
;; =================================

(define-private (calculate-platform-fee (amount uint))
    (/ (* amount (var-get platform-fee-bps)) u10000)
)

(define-private (get-voting-power (voter principal))
    (let
        (
            (stats (default-to 
                {total-votes: u0, reputation-score: u0, voting-power: u1}
                (map-get? voter-stats voter)
            ))
        )
        (get voting-power stats)
    )
)

(define-private (update-designer-stats 
    (designer principal)
    (earnings uint)
    (is-finalist bool)
    (is-winner bool)
    (mint-nft bool)
)
    (let
        (
            (current (default-to
                {
                    total-submissions: u0,
                    finalist-count: u0,
                    win-count: u0,
                    total-earnings: u0,
                    reputation-score: u0,
                    nft-count: u0
                }
                (map-get? designer-stats designer)
            ))
        )
        (map-set designer-stats designer
            {
                total-submissions: (+ (get total-submissions current) u1),
                finalist-count: (if is-finalist 
                    (+ (get finalist-count current) u1) 
                    (get finalist-count current)),
                win-count: (if is-winner 
                    (+ (get win-count current) u1) 
                    (get win-count current)),
                total-earnings: (+ (get total-earnings current) earnings),
                reputation-score: (+ (get reputation-score current)
                    (+ (if is-finalist u50 u0)
                       (if is-winner u100 u0)
                       u10)),
                nft-count: (if mint-nft 
                    (+ (get nft-count current) u1) 
                    (get nft-count current))
            }
        )
    )
)

(define-private (update-voter-stats (voter principal))
    (let
        (
            (current (default-to
                {total-votes: u0, reputation-score: u0, voting-power: u1}
                (map-get? voter-stats voter)
            ))
            (new-votes (+ (get total-votes current) u1))
            (new-rep (+ (get reputation-score current) u5))
        )
        (map-set voter-stats voter
            {
                total-votes: new-votes,
                reputation-score: new-rep,
                voting-power: (+ u1 (/ new-rep u20))
            }
        )
    )
)

(define-private (validate-percentages 
    (submission-pct uint)
    (finalist-pct uint)
    (winner-pct uint)
)
    (is-eq (+ submission-pct finalist-pct winner-pct) u100)
)

;; =================================
;; Contest Management Functions
;; =================================

(define-public (create-contest
    (title (string-utf8 100))
    (description (string-utf8 500))
    (brief-uri (string-utf8 256))
    (prize-amount uint)
    (submission-period uint)
    (voting-period uint)
    (judging-period uint)
    (category (string-ascii 50))
    (min-reputation uint)
    (submission-milestone-pct uint)
    (finalist-milestone-pct uint)
    (winner-milestone-pct uint)
    (max-submissions uint)
    (finalist-count uint)
    (requires-judges bool)
)
    (let
        (
            (contest-id (+ (var-get contest-nonce) u1))
            (current-height stacks-block-height)
            (submission-deadline (+ current-height submission-period))
            (voting-deadline (+ submission-deadline voting-period))
            (judging-deadline (+ voting-deadline judging-period))
        )
        ;; Validations
        (asserts! (>= prize-amount (var-get min-contest-amount)) ERR-INVALID-AMOUNT)
        (asserts! (> submission-period u0) ERR-INVALID-PERIOD)
        (asserts! (> voting-period u0) ERR-INVALID-PERIOD)
        (asserts! (validate-percentages submission-milestone-pct finalist-milestone-pct winner-milestone-pct) 
            ERR-INVALID-PERCENTAGE)
        (asserts! (> max-submissions u0) ERR-INVALID-AMOUNT)
        (asserts! (> finalist-count u0) ERR-INVALID-AMOUNT)
        (asserts! (<= finalist-count max-submissions) ERR-INVALID-AMOUNT)
        
        ;; Transfer prize pool to contract
        (try! (stx-transfer? prize-amount tx-sender (as-contract tx-sender)))
        
        ;; Create contest
        (map-set contests contest-id
            {
                creator: tx-sender,
                title: title,
                description: description,
                brief-uri: brief-uri,
                total-prize: prize-amount,
                submission-deadline: submission-deadline,
                voting-deadline: voting-deadline,
                judging-deadline: judging-deadline,
                status: STATUS-ACTIVE,
                category: category,
                min-reputation: min-reputation,
                submission-milestone-pct: submission-milestone-pct,
                finalist-milestone-pct: finalist-milestone-pct,
                winner-milestone-pct: winner-milestone-pct,
                max-submissions: max-submissions,
                total-submissions: u0,
                finalist-count: finalist-count,
                requires-judges: requires-judges
            }
        )
        
        ;; Initialize milestone pools
        (map-set contest-milestones 
            {contest-id: contest-id, milestone-type: MILESTONE-SUBMISSION}
            {
                amount: (/ (* prize-amount submission-milestone-pct) u100),
                recipients: (list),
                claimed-count: u0
            }
        )
        (map-set contest-milestones 
            {contest-id: contest-id, milestone-type: MILESTONE-FINALIST}
            {
                amount: (/ (* prize-amount finalist-milestone-pct) u100),
                recipients: (list),
                claimed-count: u0
            }
        )
        (map-set contest-milestones 
            {contest-id: contest-id, milestone-type: MILESTONE-WINNER}
            {
                amount: (/ (* prize-amount winner-milestone-pct) u100),
                recipients: (list),
                claimed-count: u0
            }
        )
        
        (var-set contest-nonce contest-id)
        (ok contest-id)
    )
)

(define-public (add-judge (contest-id uint) (judge principal))
    (let
        (
            (contest (unwrap! (map-get? contests contest-id) ERR-CONTEST-NOT-FOUND))
        )
        (asserts! (is-eq (get creator contest) tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (get requires-judges contest) ERR-NOT-AUTHORIZED)
        (asserts! (< stacks-block-height (get submission-deadline contest)) ERR-DEADLINE-PASSED)
        
        (map-set contest-judges {contest-id: contest-id, judge: judge} true)
        (ok true)
    )
)

;; =================================
;; Submission Functions
;; =================================

(define-public (submit-design
    (contest-id uint)
    (design-uri (string-utf8 256))
    (description (string-utf8 300))
)
    (let
        (
            (contest (unwrap! (map-get? contests contest-id) ERR-CONTEST-NOT-FOUND))
            (submission-id (+ (var-get submission-nonce) u1))
            (current-height stacks-block-height)
            (designer-rep (default-to
                {
                    total-submissions: u0,
                    finalist-count: u0,
                    win-count: u0,
                    total-earnings: u0,
                    reputation-score: u0,
                    nft-count: u0
                }
                (map-get? designer-stats tx-sender)
            ))
        )
        ;; Validations
        (asserts! (is-eq (get status contest) STATUS-ACTIVE) ERR-INVALID-STATUS)
        (asserts! (< current-height (get submission-deadline contest)) ERR-DEADLINE-PASSED)
        (asserts! (>= (get reputation-score designer-rep) (get min-reputation contest)) 
            ERR-NOT-AUTHORIZED)
        (asserts! (< (get total-submissions contest) (get max-submissions contest)) 
            ERR-INVALID-AMOUNT)
        (asserts! (is-none (map-get? contest-submissions {contest-id: contest-id, designer: tx-sender}))
            ERR-ALREADY-SUBMITTED)
        
        ;; Create submission
        (map-set submissions submission-id
            {
                contest-id: contest-id,
                designer: tx-sender,
                design-uri: design-uri,
                description: description,
                submitted-at: current-height,
                community-votes: u0,
                weighted-score: u0,
                judge-score: u0,
                is-finalist: false,
                is-winner: false,
                milestone-claimed: u0,
                nft-minted: false
            }
        )
        
        ;; Track submission
        (map-set contest-submissions {contest-id: contest-id, designer: tx-sender} submission-id)
        
        ;; Update contest
        (map-set contests contest-id
            (merge contest {total-submissions: (+ (get total-submissions contest) u1)})
        )
        
        (var-set submission-nonce submission-id)
        (ok submission-id)
    )
)

;; =================================
;; Voting Functions
;; =================================

(define-public (vote-for-submission (submission-id uint))
    (let
        (
            (submission (unwrap! (map-get? submissions submission-id) ERR-SUBMISSION-NOT-FOUND))
            (contest (unwrap! (map-get? contests (get contest-id submission)) ERR-CONTEST-NOT-FOUND))
            (current-height stacks-block-height)
            (voter-power (get-voting-power tx-sender))
        )
        ;; Validations
        (asserts! (>= current-height (get submission-deadline contest)) ERR-DEADLINE-NOT-REACHED)
        (asserts! (< current-height (get voting-deadline contest)) ERR-DEADLINE-PASSED)
        (asserts! (not (is-eq (get designer submission) tx-sender)) ERR-SELF-VOTE)
        (asserts! (is-none (map-get? community-votes {submission-id: submission-id, voter: tx-sender}))
            ERR-ALREADY-VOTED)
        
        ;; Record vote
        (map-set community-votes {submission-id: submission-id, voter: tx-sender}
            {weight: voter-power, timestamp: current-height}
        )
        
        ;; Update submission scores
        (map-set submissions submission-id
            (merge submission
                {
                    community-votes: (+ (get community-votes submission) u1),
                    weighted-score: (+ (get weighted-score submission) voter-power)
                }
            )
        )
        
        ;; Update voter stats
        (update-voter-stats tx-sender)
        
        (ok true)
    )
)

(define-public (judge-submission
    (contest-id uint)
    (submission-id uint)
    (score uint)
    (feedback (string-utf8 200))
)
    (let
        (
            (contest (unwrap! (map-get? contests contest-id) ERR-CONTEST-NOT-FOUND))
            (submission (unwrap! (map-get? submissions submission-id) ERR-SUBMISSION-NOT-FOUND))
            (current-height stacks-block-height)
        )
        ;; Validations
        (asserts! (get requires-judges contest) ERR-NOT-AUTHORIZED)
        (asserts! (default-to false (map-get? contest-judges {contest-id: contest-id, judge: tx-sender}))
            ERR-INVALID-JUDGE)
        (asserts! (is-eq (get contest-id submission) contest-id) ERR-SUBMISSION-NOT-FOUND)
        (asserts! (>= current-height (get voting-deadline contest)) ERR-DEADLINE-NOT-REACHED)
        (asserts! (< current-height (get judging-deadline contest)) ERR-DEADLINE-PASSED)
        (asserts! (<= score u100) ERR-INVALID-AMOUNT)
        (asserts! (is-none (map-get? judge-votes 
            {contest-id: contest-id, judge: tx-sender, submission-id: submission-id}))
            ERR-ALREADY-VOTED)
        
        ;; Record judge vote
        (map-set judge-votes 
            {contest-id: contest-id, judge: tx-sender, submission-id: submission-id}
            {score: score, feedback: feedback}
        )
        
        ;; Update submission judge score (simplified - would need aggregation in production)
        (map-set submissions submission-id
            (merge submission {judge-score: (+ (get judge-score submission) score)})
        )
        
        (ok true)
    )
)

;; =================================
;; Contest Finalization
;; =================================

(define-public (select-finalists (contest-id uint) (finalist-ids (list 20 uint)))
    (let
        (
            (contest (unwrap! (map-get? contests contest-id) ERR-CONTEST-NOT-FOUND))
            (current-height stacks-block-height)
        )
        ;; Validations
        (asserts! (is-eq (get creator contest) tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (>= current-height (get voting-deadline contest)) ERR-DEADLINE-NOT-REACHED)
        (asserts! (is-eq (len finalist-ids) (get finalist-count contest)) ERR-INVALID-AMOUNT)
        
        ;; Mark submissions as finalists
        (map mark-as-finalist finalist-ids)
        
        ;; Update contest status
        (map-set contests contest-id
            (merge contest {status: STATUS-JUDGING})
        )
        
        (ok true)
    )
)

(define-private (mark-as-finalist (submission-id uint))
    (match (map-get? submissions submission-id)
        submission (map-set submissions submission-id
            (merge submission {is-finalist: true}))
        false
    )
)

(define-public (declare-winners (contest-id uint) (winner-ids (list 10 uint)))
    (let
        (
            (contest (unwrap! (map-get? contests contest-id) ERR-CONTEST-NOT-FOUND))
            (current-height stacks-block-height)
        )
        ;; Validations
        (asserts! (is-eq (get creator contest) tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (if (get requires-judges contest)
            (>= current-height (get judging-deadline contest))
            (>= current-height (get voting-deadline contest)))
            ERR-DEADLINE-NOT-REACHED)
        
        ;; Mark submissions as winners
        (map mark-as-winner winner-ids)
        
        ;; Update contest status
        (map-set contests contest-id
            (merge contest {status: STATUS-COMPLETED})
        )
        
        (ok true)
    )
)

(define-private (mark-as-winner (submission-id uint))
    (match (map-get? submissions submission-id)
        submission (map-set submissions submission-id
            (merge submission {is-winner: true}))
        false
    )
)

;; =================================
;; Milestone Claims
;; =================================

(define-public (claim-submission-milestone (contest-id uint))
    (let
        (
            (contest (unwrap! (map-get? contests contest-id) ERR-CONTEST-NOT-FOUND))
            (submission-id (unwrap! (map-get? contest-submissions 
                {contest-id: contest-id, designer: tx-sender}) ERR-SUBMISSION-NOT-FOUND))
            (milestone (unwrap! (map-get? contest-milestones 
                {contest-id: contest-id, milestone-type: MILESTONE-SUBMISSION}) ERR-CONTEST-NOT-FOUND))
        )
        ;; Validations
        (asserts! (is-none (map-get? milestone-claims 
            {contest-id: contest-id, designer: tx-sender, milestone-type: MILESTONE-SUBMISSION}))
            ERR-ALREADY-CLAIMED)
        (asserts! (>= stacks-block-height (get submission-deadline contest)) ERR-DEADLINE-NOT-REACHED)
        
        (let
            (
                (payout (/ (get amount milestone) (get total-submissions contest)))
            )
            ;; Transfer milestone payment
            (try! (as-contract (stx-transfer? payout tx-sender tx-sender)))
            
            ;; Mark as claimed
            (map-set milestone-claims 
                {contest-id: contest-id, designer: tx-sender, milestone-type: MILESTONE-SUBMISSION}
                true
            )
            
            ;; Update stats
            (update-designer-stats tx-sender payout false false false)
            
            (ok payout)
        )
    )
)

(define-public (claim-finalist-milestone (contest-id uint))
    (let
        (
            (contest (unwrap! (map-get? contests contest-id) ERR-CONTEST-NOT-FOUND))
            (submission-id (unwrap! (map-get? contest-submissions 
                {contest-id: contest-id, designer: tx-sender}) ERR-SUBMISSION-NOT-FOUND))
            (submission (unwrap! (map-get? submissions submission-id) ERR-SUBMISSION-NOT-FOUND))
            (milestone (unwrap! (map-get? contest-milestones 
                {contest-id: contest-id, milestone-type: MILESTONE-FINALIST}) ERR-CONTEST-NOT-FOUND))
        )
        ;; Validations
        (asserts! (get is-finalist submission) ERR-MILESTONE-NOT-READY)
        (asserts! (is-none (map-get? milestone-claims 
            {contest-id: contest-id, designer: tx-sender, milestone-type: MILESTONE-FINALIST}))
            ERR-ALREADY-CLAIMED)
        
        (let
            (
                (payout (/ (get amount milestone) (get finalist-count contest)))
            )
            ;; Transfer milestone payment
            (try! (as-contract (stx-transfer? payout tx-sender tx-sender)))
            
            ;; Mark as claimed
            (map-set milestone-claims 
                {contest-id: contest-id, designer: tx-sender, milestone-type: MILESTONE-FINALIST}
                true
            )
            
            ;; Update stats
            (update-designer-stats tx-sender payout true false false)
            
            (ok payout)
        )
    )
)

(define-public (claim-winner-milestone (contest-id uint))
    (let
        (
            (contest (unwrap! (map-get? contests contest-id) ERR-CONTEST-NOT-FOUND))
            (submission-id (unwrap! (map-get? contest-submissions 
                {contest-id: contest-id, designer: tx-sender}) ERR-SUBMISSION-NOT-FOUND))
            (submission (unwrap! (map-get? submissions submission-id) ERR-SUBMISSION-NOT-FOUND))
            (milestone (unwrap! (map-get? contest-milestones 
                {contest-id: contest-id, milestone-type: MILESTONE-WINNER}) ERR-CONTEST-NOT-FOUND))
        )
        ;; Validations
        (asserts! (get is-winner submission) ERR-MILESTONE-NOT-READY)
        (asserts! (is-eq (get status contest) STATUS-COMPLETED) ERR-INVALID-STATUS)
        (asserts! (is-none (map-get? milestone-claims 
            {contest-id: contest-id, designer: tx-sender, milestone-type: MILESTONE-WINNER}))
            ERR-ALREADY-CLAIMED)
        
        ;; Calculate winner count (simplified - would need actual winner count)
        (let
            (
                (winner-count u1)
                (payout (/ (get amount milestone) winner-count))
            )
            ;; Transfer milestone payment
            (try! (as-contract (stx-transfer? payout tx-sender tx-sender)))
            
            ;; Mark as claimed
            (map-set milestone-claims 
                {contest-id: contest-id, designer: tx-sender, milestone-type: MILESTONE-WINNER}
                true
            )
            
            ;; Update stats
            (update-designer-stats tx-sender payout false true false)
            
            (ok payout)
        )
    )
)

;; =================================
;; NFT Functions
;; =================================

(define-public (mint-winner-nft (contest-id uint))
    (let
        (
            (contest (unwrap! (map-get? contests contest-id) ERR-CONTEST-NOT-FOUND))
            (submission-id (unwrap! (map-get? contest-submissions 
                {contest-id: contest-id, designer: tx-sender}) ERR-SUBMISSION-NOT-FOUND))
            (submission (unwrap! (map-get? submissions submission-id) ERR-SUBMISSION-NOT-FOUND))
        )
        ;; Validations
        (asserts! (get is-winner submission) ERR-NOT-AUTHORIZED)
        (asserts! (not (get nft-minted submission)) ERR-ALREADY-CLAIMED)
        
        ;; Store NFT metadata
        (map-set nft-metadata submission-id
            {
                contest-id: contest-id,
                submission-id: submission-id,
                designer: tx-sender,
                design-uri: (get design-uri submission),
                minted-at: stacks-block-height
            }
        )
        
        ;; Update submission
        (map-set submissions submission-id
            (merge submission {nft-minted: true})
        )
        
        ;; Update stats
        (update-designer-stats tx-sender u0 false false true)
        
        (ok submission-id)
    )
)

;; =================================
;; Admin Functions
;; =================================

(define-public (update-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (<= new-fee u1000) ERR-INVALID-AMOUNT) ;; Max 10%
        (var-set platform-fee-bps new-fee)
        (ok true)
    )
)

(define-public (update-treasury (new-treasury principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (var-set treasury new-treasury)
        (ok true)
    )
)

;; =================================
;; Read-Only Functions
;; =================================

(define-read-only (get-contest (contest-id uint))
    (map-get? contests contest-id)
)

(define-read-only (get-submission (submission-id uint))
    (map-get? submissions submission-id)
)

(define-read-only (get-designer-stats (designer principal))
    (map-get? designer-stats designer)
)

(define-read-only (get-voter-stats (voter principal))
    (map-get? voter-stats voter)
)

(define-read-only (get-milestone (contest-id uint) (milestone-type uint))
    (map-get? contest-milestones {contest-id: contest-id, milestone-type: milestone-type})
)

(define-read-only (has-claimed-milestone (contest-id uint) (designer principal) (milestone-type uint))
    (default-to false (map-get? milestone-claims 
        {contest-id: contest-id, designer: designer, milestone-type: milestone-type}))
)

(define-read-only (is-judge (contest-id uint) (judge principal))
    (default-to false (map-get? contest-judges {contest-id: contest-id, judge: judge}))
)

(define-read-only (get-nft-metadata (submission-id uint))
    (map-get? nft-metadata submission-id)
)

(define-read-only (has-voted (submission-id uint) (voter principal))
    (is-some (map-get? community-votes {submission-id: submission-id, voter: voter}))
)

(define-read-only (get-designer-submission (contest-id uint) (designer principal))
    (map-get? contest-submissions {contest-id: contest-id, designer: designer})
)

(define-read-only (get-platform-fee)
    (var-get platform-fee-bps)
)

(define-read-only (get-min-contest-amount)
    (var-get min-contest-amount)
)