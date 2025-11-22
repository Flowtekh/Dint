# Dint - Decentralized Design Contest Platform

A next-generation Web3 platform for crowdsourced design competitions featuring multi-tier judging, milestone-based payments, reputation systems, and NFT rewards for winning designs.

## Overview

Dint transforms creative competitions by introducing a trustless, transparent platform where designers compete through community voting and professional judging, earn milestone payments throughout the process, and mint NFTs for winning designs. The platform creates sustainable incentives for both designers and voters through reputation systems and progressive rewards.

## Novel DeFi/Web3 Innovations

### 1. Triple-Milestone Payment System
Unlike traditional winner-takes-all contests, Dint distributes rewards at three critical milestones:
- **Submission Milestone**: All valid submissions receive proportional payment
- **Finalist Milestone**: Top-voted designs receive additional rewards
- **Winner Milestone**: Final winners receive the largest prize pool share

This approach reduces risk for designers and encourages broader participation.

### 2. Hybrid Voting Architecture
Combines community-driven and expert evaluation:
- **Community Voting**: Reputation-weighted votes from the broader community
- **Expert Judging**: Optional professional judging panel with detailed feedback
- **Hybrid Scoring**: Blends both mechanisms for balanced outcomes

### 3. Progressive Reputation Economics
Two-sided reputation system that grows with participation:
- **Designers**: Build reputation through submissions, finalist placements, and wins
- **Voters**: Earn reputation and voting power through consistent participation
- **Dynamic Weights**: Voting power increases with reputation (1 + reputation/20)

### 4. NFT-Backed Design Ownership
Winners can mint their designs as NFTs:
- Permanent on-chain record of winning designs
- Verifiable provenance and authenticity
- Future royalty and licensing potential
- Portfolio building for designers

### 5. Flexible Contest Economics
Creators customize prize distribution:
- Configurable milestone percentages
- Adjustable finalist counts
- Optional expert judging requirements
- Category-based organization

## Core Features

### Contest Lifecycle Management

**Creation Phase**
- Creator deposits prize pool (minimum 10 STX)
- Defines submission, voting, and judging periods
- Sets milestone distribution percentages
- Specifies maximum submissions and finalist count
- Optionally adds expert judges

**Submission Phase**
- Designers submit entries with design URIs and descriptions
- One submission per designer per contest
- Reputation-gated participation
- Real-time submission tracking

**Voting Phase**
- Community members cast reputation-weighted votes
- No self-voting or double-voting allowed
- Transparent vote counting
- Voting power based on historical participation

**Judging Phase (Optional)**
- Expert judges evaluate finalist submissions
- Scored evaluations (0-100) with written feedback
- Multi-judge consensus mechanisms
- Professional quality assessment

**Finalization Phase**
- Creator selects finalists based on votes
- Declares final winners
- Milestone payments unlocked
- NFT minting enabled for winners

### Milestone Payment System

**Submission Milestone**
- Distributed equally among all valid submissions
- Claimable after submission deadline
- Rewards participation and effort
- Reduces designer risk

**Finalist Milestone**
- Distributed equally among selected finalists
- Unlocked when finalists are announced
- Rewards high-quality submissions
- Incentivizes excellence

**Winner Milestone**
- Distributed among final winners
- Largest share of prize pool
- Unlocked at contest completion
- Rewards winning designs

### Reputation Systems

**Designer Reputation**
Tracks:
- Total submissions across all contests
- Finalist placements
- Win count
- Total earnings
- Overall reputation score
- NFT count

Reputation increases through:
- Each submission: +10 points
- Finalist placement: +50 points
- Winning: +100 points

**Voter Reputation**
Tracks:
- Total votes cast
- Reputation score
- Voting power multiplier

Reputation increases through:
- Each vote: +5 points
- Voting power formula: 1 + (reputation / 20)

### NFT Functionality

Winners can mint commemorative NFTs:
- Stores design URI and metadata
- Records contest and designer information
- Minting timestamp for provenance
- One NFT per winning submission
- Permanent on-chain record

## Technical Architecture

### Data Structures

**Contest Record**
```clarity
{
    creator: principal,
    title: string-utf8,
    description: string-utf8,
    brief-uri: string-utf8,
    total-prize: uint,
    submission-deadline: uint,
    voting-deadline: uint,
    judging-deadline: uint,
    status: uint,
    category: string-ascii,
    min-reputation: uint,
    submission-milestone-pct: uint,
    finalist-milestone-pct: uint,
    winner-milestone-pct: uint,
    max-submissions: uint,
    total-submissions: uint,
    finalist-count: uint,
    requires-judges: bool
}
```

**Submission Record**
```clarity
{
    contest-id: uint,
    designer: principal,
    design-uri: string-utf8,
    description: string-utf8,
    submitted-at: uint,
    community-votes: uint,
    weighted-score: uint,
    judge-score: uint,
    is-finalist: bool,
    is-winner: bool,
    milestone-claimed: uint,
    nft-minted: bool
}
```

**Designer Statistics**
```clarity
{
    total-submissions: uint,
    finalist-count: uint,
    win-count: uint,
    total-earnings: uint,
    reputation-score: uint,
    nft-count: uint
}
```

**Voter Statistics**
```clarity
{
    total-votes: uint,
    reputation-score: uint,
    voting-power: uint
}
```

### Contest Status Flow

```
ACTIVE (1) → SUBMISSION_CLOSED (2) → VOTING (3) → JUDGING (4) → COMPLETED (5)
                                                         ↓
                                                  CANCELLED (6)
```

### Milestone Types

- `MILESTONE-SUBMISSION` (1): Payment for all submissions
- `MILESTONE-FINALIST` (2): Payment for finalists
- `MILESTONE-WINNER` (3): Payment for winners

## Use Cases

### 1. Brand Identity Contests
Companies crowdsource logo designs, brand guidelines, or complete visual identities with transparent community voting and expert designer evaluation.

### 2. NFT Collection Art
NFT projects run design contests for collection artwork with winning designs automatically minted as commemorative NFTs with verifiable provenance.

### 3. DAO Visual Assets
Decentralized organizations source marketing materials, website designs, or promotional content with community-driven selection and milestone payments.

### 4. Product Design Competitions
Hardware or software companies crowdsource UX/UI designs, product mockups, or interface concepts with multi-stage evaluation.

### 5. Event Branding
Conferences, hackathons, or community events run design contests for visual identity with milestone payments reducing designer risk.

### 6. Open Source Project Assets
GitHub projects and developer tools source professional designs for documentation, logos, or landing pages with transparent evaluation.

### 7. Educational Design Challenges
Design schools run student competitions with real prizes, professional feedback from judges, and portfolio-building NFTs.

### 8. Charity Campaign Materials
Non-profits crowdsource awareness campaign designs with community voting determining winning concepts for implementation.

## Economic Model

### Prize Pool Distribution

Example 100 STX contest with:
- 30% submission milestone (30 STX)
- 30% finalist milestone (30 STX)
- 40% winner milestone (40 STX)

If 10 submissions, 3 finalists, 1 winner:
- Each submission earns: 3 STX (30 STX / 10)
- Each finalist earns additional: 10 STX (30 STX / 3)
- Winner earns additional: 40 STX

Total for winner: 3 + 10 + 40 = 53 STX

### Platform Economics

**Platform Fees**
- Default: 2.5% (250 basis points)
- Maximum: 10% (1000 basis points)
- Adjustable by contract owner
- Supports platform development

**Minimum Contest Amount**
- Default: 10 STX
- Ensures meaningful prize pools
- Reduces spam contests
- Encourages quality competitions

### Reputation Economics

**Designer Incentives**
- Immediate submission payment reduces risk
- Finalist bonus encourages quality
- Winner prize rewards excellence
- Reputation unlocks future opportunities
- NFT minting for portfolio building

**Voter Incentives**
- Reputation building through participation
- Increased voting power over time
- Influence on contest outcomes
- Community engagement rewards
- Future governance potential

**Creator Incentives**
- Access to global designer talent
- Transparent, verifiable process
- Flexible milestone configuration
- Optional expert judging
- Automated payment distribution

## Integration Guide

### Creating a Contest

```clarity
(contract-call? .dint create-contest
    u"Mobile App UI Design"
    u"Design a modern mobile app interface for DeFi trading..."
    u"ipfs://QmBriefDocument..."
    u100000000  ;; 100 STX prize
    u1440       ;; 10 days submission period
    u720        ;; 5 days voting period
    u360        ;; 2.5 days judging period
    "ui-ux"
    u0          ;; 0 minimum reputation
    u30         ;; 30% submission milestone
    u30         ;; 30% finalist milestone
    u40         ;; 40% winner milestone
    u20         ;; max 20 submissions
    u5          ;; 5 finalists
    true        ;; requires judges
)
```

### Adding Expert Judges

```clarity
(contract-call? .dint add-judge
    u1  ;; contest-id
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; judge principal
)
```

### Submitting a Design

```clarity
(contract-call? .dint submit-design
    u1  ;; contest-id
    u"ipfs://QmDesignFiles..."
    u"My design features a clean, intuitive interface with..."
)
```

### Community Voting

```clarity
(contract-call? .dint vote-for-submission
    u5  ;; submission-id
)
```

### Expert Judging

```clarity
(contract-call? .dint judge-submission
    u1   ;; contest-id
    u5   ;; submission-id
    u92  ;; score (0-100)
    u"Excellent composition and color theory. Minor improvements needed in typography."
)
```

### Selecting Finalists

```clarity
(contract-call? .dint select-finalists
    u1  ;; contest-id
    (list u5 u7 u12 u18 u20)  ;; finalist submission IDs
)
```

### Declaring Winners

```clarity
(contract-call? .dint declare-winners
    u1  ;; contest-id
    (list u5 u12 u18)  ;; winner submission IDs
)
```

### Claiming Milestones

```clarity
;; Claim submission milestone
(contract-call? .dint claim-submission-milestone u1)

;; Claim finalist milestone
(contract-call? .dint claim-finalist-milestone u1)

;; Claim winner milestone
(contract-call? .dint claim-winner-milestone u1)
```

### Minting Winner NFT

```clarity
(contract-call? .dint mint-winner-nft u1)
```

### Querying Information

```clarity
;; Get contest details
(contract-call? .dint get-contest u1)

;; Get submission details
(contract-call? .dint get-submission u5)

;; Get designer stats
(contract-call? .dint get-designer-stats 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Get voter stats
(contract-call? .dint get-voter-stats 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Check if milestone claimed
(contract-call? .dint has-claimed-milestone u1 'SP2J6ZY... u1)

;; Check if address is judge
(contract-call? .dint is-judge u1 'SP2J6ZY...)

;; Get NFT metadata
(contract-call? .dint get-nft-metadata u5)
```

## Frontend Integration

### Recommended Tech Stack

**Off-Chain Storage**
- IPFS for design files and contest briefs
- Arweave for permanent archival
- Design URIs stored on-chain

**Metadata Standards**
```json
{
  "contest_id": 1,
  "submission_id": 5,
  "designer": "SP2J6ZY...",
  "title": "Modern App Interface",
  "description": "Clean, intuitive design...",
  "design_files": {
    "preview": "ipfs://Qm.../preview.png",
    "full_resolution": "ipfs://Qm.../design.png",
    "source_files": "ipfs://Qm.../source.fig",
    "mockups": [
      "ipfs://Qm.../mockup1.png",
      "ipfs://Qm.../mockup2.png"
    ]
  },
  "categories": ["ui", "mobile", "defi"],
  "tools_used": ["Figma", "Adobe XD"],
  "timestamp": 1234567890
}
```

**User Interface Components**
- Contest browser with category filtering
- Submission gallery with lightbox viewer
- Voting interface with reputation display
- Judge dashboard with scoring interface
- Designer profile with portfolio and stats
- Milestone claim interface
- NFT minting and viewing

### Event Monitoring

Track blockchain events for:
- New contest creation
- Submission additions
- Vote casting
- Judge scoring
- Finalist announcements
- Winner declarations
- Milestone claims
- NFT minting

### Real-Time Updates

Implement WebSocket connections for:
- Live vote counting
- Submission notifications
- Deadline countdowns
- Milestone unlock alerts
- Winner announcements

## Advanced Features

### Hybrid Voting System

**Community Phase**
- Open voting weighted by reputation
- Broad participation encouraged
- Democratic selection process
- Transparent scoring

**Expert Phase**
- Professional designer evaluation
- Detailed feedback provided
- Scored assessments (0-100)
- Quality assurance layer

**Combined Scoring**
Future enhancement could blend:
- 60% community weighted votes
- 40% expert judge scores
- Balanced outcome approach

### Progressive Milestones

**Risk Reduction**
- Submission payment covers basic costs
- Finalist payment rewards quality
- Winner payment for excellence
- Encourages participation at all skill levels

**Engagement Optimization**
- Multiple touchpoints maintain interest
- Regular rewards sustain motivation
- Clear progression pathway
- Transparent advancement criteria

### Reputation Portability

**Cross-Contest Benefits**
- Reputation persists across contests
- Higher reputation unlocks premium contests
- Voting power increases with participation
- Portfolio building through stats

**Quality Signals**
- Win rate indicates excellence
- Finalist rate shows consistency
- Total earnings demonstrate value
- NFT count proves achievement

## Security Features

### Access Control

**Contest Creator Rights**
- Add/remove judges
- Select finalists
- Declare winners
- Contest configuration

**Judge Permissions**
- Score submissions
- Provide feedback
- View all entries
- No financial control

**Designer Rights**
- Submit designs
- Claim milestones
- Mint winner NFTs
- View own stats

**Voter Rights**
- Cast weighted votes
- Build reputation
- View submissions
- No multiple voting

### Economic Security

**Prize Pool Protection**
- Funds locked in contract escrow
- Released only through milestone claims
- No unauthorized withdrawals
- Anti-reentrancy safeguards

**Milestone Safeguards**
- Single claim per milestone per designer
- Status checks before distribution
- Deadline enforcement
- Winner verification

**Reputation Integrity**
- No reputation manipulation
- Organic growth only
- Historical tracking
- Transparent calculations

### Voting Security

**Double-Vote Prevention**
- One vote per submission per voter
- Tracked in votes map
- Immediate validation
- Error on duplicate attempt

**Self-Vote Prevention**
- Cannot vote for own submission
- Designer principal check
- Enforced at vote time
- Maintains fairness

**Vote Weight Protection**
- Calculated from reputation
- Bounded growth formula
- Cannot be manipulated
- Transparent computation

## Gas Optimization

### Efficient Data Structures

**Consolidated Maps**
- Contest data in single map
- Submission data centralized
- Minimal map lookups
- Optimized storage

**Indexed Access**
- Direct ID-based retrieval
- O(1) lookup complexity
- Efficient validation
- Fast queries

### Batching Opportunities

**Finalist Selection**
- Batch process up to 20 finalists
- Single transaction
- Gas-efficient marking
- List-based input

**Winner Declaration**
- Batch process up to 10 winners
- Single transaction
- Efficient status update
- List-based input

### Calculation Optimization

**Lazy Evaluation**
- Milestone amounts calculated on-demand
- No pre-computation storage
- Division-based distribution
- Efficient arithmetic

**Early Validation**
- Check failures fast
- Short-circuit evaluation
- Minimal wasted computation
- Clear error returns

## Testing Strategy

### Unit Test Coverage

**Contest Creation**
- Valid parameter combinations
- Invalid amount rejection
- Period validation
- Percentage validation
- Status initialization

**Submission Management**
- Valid submission acceptance
- Duplicate prevention
- Deadline enforcement
- Reputation gating
- Max submission limits

**Voting Mechanics**
- Weight calculation
- Double-vote prevention
- Self-vote prevention
- Deadline enforcement
- Score accumulation

**Milestone Claims**
- Authorization checks
- Single claim enforcement
- Amount calculations
- Status requirements
- Payment execution

**NFT Minting**
- Winner verification
- Duplicate prevention
- Metadata storage
- Stat updates

### Integration Tests

**Full Contest Lifecycle**
1. Create contest with prize pool
2. Multiple designers submit
3. Community voting period
4. Judge evaluations
5. Finalist selection
6. Winner declaration
7. Milestone claims
8. NFT minting

**Multi-User Scenarios**
- Concurrent submissions
- Simultaneous voting
- Parallel judging
- Race condition testing

**Edge Cases**
- Zero submissions
- Single submission
- Tied votes
- Judge disagreements
- Deadline boundaries

### Security Testing

**Attack Vectors**
- Reentrancy attempts
- Authorization bypass
- Double claim attempts
- Overflow scenarios
- Deadline manipulation

**Economic Exploits**
- Prize pool draining
- Reputation gaming
- Vote manipulation
- Milestone abuse

## Error Code Reference

- `u100`: Not authorized for operation
- `u101`: Contest not found
- `u102`: Invalid contest status
- `u103`: Submission not found
- `u104`: Already submitted to contest
- `u105`: Already voted
- `u106`: Invalid amount
- `u107`: Deadline has passed
- `u108`: Deadline not yet reached
- `u109`: Insufficient funds
- `u110`: Invalid winner
- `u111`: Already claimed
- `u112`: Invalid time period
- `u113`: No submissions
- `u114`: Cannot self-vote
- `u115`: Invalid percentage
- `u116`: Milestone not ready
- `u117`: Invalid judge
- `u118`: Judging incomplete

## Governance and Future Development

### Platform Parameters

**Adjustable Settings**
- Platform fee percentage (default 2.5%)
- Minimum contest amount (default 10 STX)
- Treasury address
- Future: Reputation formulas
- Future: Vote weight calculations

### Planned Enhancements

**Phase 2: Advanced Features**
- Multi-round elimination contests
- Team-based submissions
- Collaborative design tools
- Designer collective contracts
- Automated royalty distribution

**Phase 3: DAO Integration**
- Community governance tokens
- Parameter voting
- Treasury management
- Dispute resolution
- Platform upgrades

**Phase 4: Cross-Chain**
- Bridge to other blockchains
- Multi-chain contests
- Cross-platform reputation
- Universal designer profiles

## Ecosystem Impact

### Designer Benefits

**Income Opportunities**
- Multiple revenue streams per contest
- Milestone payments reduce risk
- Portfolio building through NFTs
- Reputation unlocks opportunities
- Global market access

**Professional Development**
- Expert feedback on work
- Community engagement
- Skill improvement pathway
- Industry recognition
- Networking opportunities

### Organization Benefits

**Cost Efficiency**
- Lower costs than traditional agencies
- Pay only for results
- Transparent pricing
- No intermediary fees
- Global talent access

**Quality Assurance**
- Community validation
- Expert evaluation
- Multiple options
- Transparent process
- Verifiable outcomes

### Platform Economy

**Network Effects**
- More designers attract contests
- More contests attract designers
- Quality contests build reputation
- Reputation attracts quality
- Virtuous growth cycle

**Value Creation**
- Direct designer-to-organization connections
- Reduced friction in creative work
- Transparent competition
- Fair compensation
- Innovation incentives

## Comparison with Traditional Platforms

### Advantages Over Centralized Platforms

**Transparency**
- On-chain voting records
- Verifiable winner selection
- Public prize distribution
- Auditable reputation
- Immutable history

**Fairness**
- Algorithmic winner selection
- No platform bias
- Community-driven outcomes
- Expert validation option
- Equal opportunity access

**Economic Efficiency**
- Lower platform fees (2.5% vs 15-20%)
- Direct payments
- Milestone distribution
- No payment holds
- Instant settlements

**Designer Rights**
- Portable reputation
- NFT ownership
- Clear IP terms
- Fair compensation
- No platform lock-in

### Unique Web3 Innovations

**NFT Integration**
- Winning designs as NFTs
- Verifiable provenance
- Portfolio building
- Future royalties
- Secondary markets

**Reputation Systems**
- Cross-contest portability
- Transparent calculation
- Immutable history
- Progressive benefits
- Community validation

**Programmable Economics**
- Flexible milestones
- Customizable distribution
- Automated payments
- Smart escrow
- Transparent fees

**Hybrid Governance**
- Community voting
- Expert judging
- Creator control
- Future DAO potential
- Decentralized disputes

## Best Practices

### For Contest Creators

**Contest Design**
- Clear, detailed briefs
- Realistic timelines
- Fair milestone distribution
- Appropriate prize amounts
- Quality judge selection

**Community Engagement**
- Respond to questions
- Provide feedback
- Timely finalist selection
- Prompt winner declaration
- Professional communication

### For Designers

**Submission Quality**
- Follow brief requirements
- Provide detailed descriptions
- High-quality presentations
- Original work only
- Professional standards

**Platform Participation**
- Build reputation consistently
- Vote on other contests
- Engage with community
- Respect deadlines
- Learn from feedback

### For Voters

**Evaluation Criteria**
- Consider brief requirements
- Assess technical quality
- Evaluate creativity
- Judge feasibility
- Vote objectively

**Community Contribution**
- Consistent participation
- Thoughtful evaluation
- Build reputation
- Support quality work
- Provide constructive feedback

## Conclusion

Dint represents a paradigm shift in creative crowdsourcing by introducing milestone-based payments, hybrid voting systems, reputation economics, and NFT rewards. The platform reduces designer risk through progressive payments while maintaining quality through community voting and optional expert judging. By leveraging blockchain technology, Dint creates a transparent, fair, and efficient marketplace for design work that benefits creators, organizations, and the broader creative economy.

The triple-milestone payment system ensures designers are compensated throughout the contest lifecycle, not just winners. The hybrid voting architecture balances democratic community input with professional expertise. The reputation system creates sustainable incentives for long-term participation. And NFT integration provides permanent recognition of excellence. Together, these innovations position Dint as a next-generation platform for crowdsourced creative work in the Web3 era.