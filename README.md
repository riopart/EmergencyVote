# EmergencyVote

EmergencyVote is a decentralized voting system smart contract built on the Stacks blockchain for emergency response decision-making. It enables authorized participants to create and vote on critical emergency proposals with time-bounded voting periods.

## Features

- **Authorized Voting System**: Only pre-authorized voters can participate in emergency decisions
- **Time-Bounded Proposals**: Emergency votes have configurable duration limits
- **Transparent Voting**: All votes are recorded on-chain with full transparency
- **Proposal Management**: Create, vote on, and close emergency proposals
- **Vote Tracking**: Prevents double voting and tracks participation
- **Owner Controls**: Contract owner can manage authorized voter list
- **Real-time Results**: Query vote results and status at any time

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) CLI tool
- Node.js (for development)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd EmergencyVote
```

2. Navigate to the contract directory:
```bash
cd EmergencyVote_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Contract Initialization

```clarity
;; Initialize the contract (only contract owner)
(contract-call? .EmergencyVote initialize)
```

### Managing Authorized Voters

```clarity
;; Add an authorized voter (only contract owner)
(contract-call? .EmergencyVote add-authorized-voter 'SP1EXAMPLE...)

;; Remove an authorized voter (only contract owner)
(contract-call? .EmergencyVote remove-authorized-voter 'SP1EXAMPLE...)

;; Check if user is authorized
(contract-call? .EmergencyVote is-authorized-voter 'SP1EXAMPLE...)
```

### Creating Emergency Votes

```clarity
;; Create an emergency vote (authorized voters only)
(contract-call? .EmergencyVote create-vote
    "Emergency Budget Allocation"
    "Approve emergency funding for disaster response operations"
    u1440) ;; Duration in blocks (approximately 10 days)
```

### Casting Votes

```clarity
;; Vote YES on proposal ID 1
(contract-call? .EmergencyVote cast-vote u1 true)

;; Vote NO on proposal ID 1
(contract-call? .EmergencyVote cast-vote u1 false)
```

### Checking Vote Status

```clarity
;; Get vote details
(contract-call? .EmergencyVote get-vote u1)

;; Get vote results
(contract-call? .EmergencyVote get-vote-results u1)

;; Check if vote is still active
(contract-call? .EmergencyVote is-vote-active u1)
```

## Contract Functions Documentation

### Public Functions

#### `initialize()`
- **Description**: Initializes the contract and authorizes the contract owner as the first voter
- **Access**: Contract owner only
- **Returns**: `(ok true)` on success

#### `add-authorized-voter(voter: principal)`
- **Description**: Adds a new authorized voter to the system
- **Parameters**: `voter` - The principal address to authorize
- **Access**: Contract owner only
- **Returns**: `(ok true)` on success

#### `remove-authorized-voter(voter: principal)`
- **Description**: Removes an authorized voter from the system
- **Parameters**: `voter` - The principal address to remove
- **Access**: Contract owner only
- **Returns**: `(ok true)` on success

#### `create-vote(title: string-ascii 100, description: string-ascii 500, duration: uint)`
- **Description**: Creates a new emergency vote proposal
- **Parameters**:
  - `title` - Vote title (max 100 characters)
  - `description` - Vote description (max 500 characters)
  - `duration` - Voting period in blocks
- **Access**: Authorized voters only
- **Returns**: `(ok vote-id)` with the new vote ID

#### `cast-vote(vote-id: uint, vote: bool)`
- **Description**: Casts a vote on an active proposal
- **Parameters**:
  - `vote-id` - The ID of the vote to participate in
  - `vote` - true for YES, false for NO
- **Access**: Authorized voters only (one vote per voter per proposal)
- **Returns**: `(ok true)` on success

#### `close-vote(vote-id: uint)`
- **Description**: Manually closes an active vote
- **Parameters**: `vote-id` - The ID of the vote to close
- **Access**: Vote creator or contract owner
- **Returns**: `(ok true)` on success

### Read-Only Functions

#### `is-authorized-voter(voter: principal)`
- **Description**: Checks if a principal is an authorized voter
- **Returns**: `true` if authorized, `false` otherwise

#### `get-vote(vote-id: uint)`
- **Description**: Retrieves complete vote details
- **Returns**: Vote data structure or `none`

#### `get-vote-results(vote-id: uint)`
- **Description**: Gets vote results and statistics
- **Returns**: Results object with vote counts and status

#### `has-user-voted(voter: principal, vote-id: uint)`
- **Description**: Checks if a user has already voted on a proposal
- **Returns**: `true` if voted, `false` otherwise

#### `get-vote-counter()`
- **Description**: Gets the current vote counter (total votes created)
- **Returns**: Current vote counter value

#### `is-vote-active(vote-id: uint)`
- **Description**: Checks if a vote is currently active and accepting votes
- **Returns**: `true` if active, `false` otherwise

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract in console:
```clarity
::deploy_contract EmergencyVote
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet publish --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet publish --mainnet
```

## Security Notes

### Access Control
- Only the contract owner can manage authorized voters
- Only authorized voters can create and participate in votes
- Vote creators and contract owner can close votes early

### Voting Integrity
- Each authorized voter can only vote once per proposal
- Votes cannot be changed once cast
- Vote results are immutable and transparent

### Time Constraints
- Votes have configurable duration limits
- Votes automatically become inactive after the end block
- Duration must be greater than 0 blocks

### Error Handling
The contract includes comprehensive error handling:
- `ERR_UNAUTHORIZED (100)`: Unauthorized access attempt
- `ERR_VOTE_ALREADY_EXISTS (101)`: Vote already exists
- `ERR_VOTE_NOT_FOUND (102)`: Vote ID not found
- `ERR_VOTE_CLOSED (103)`: Vote is closed or expired
- `ERR_ALREADY_VOTED (104)`: User has already voted
- `ERR_NOT_AUTHORIZED (105)`: User is not an authorized voter
- `ERR_INVALID_DURATION (106)`: Invalid vote duration

### Best Practices
- Initialize the contract immediately after deployment
- Carefully manage the authorized voter list
- Set appropriate vote durations for emergency situations
- Monitor vote activity and results regularly
- Consider vote closure timing for urgent decisions

## Data Structures

### Vote Structure
```clarity
{
    title: (string-ascii 100),
    description: (string-ascii 500),
    creator: principal,
    start-block: uint,
    end-block: uint,
    yes-votes: uint,
    no-votes: uint,
    is-active: bool
}
```

### Vote Results Structure
```clarity
{
    yes-votes: uint,
    no-votes: uint,
    total-votes: uint,
    is-active: bool,
    has-ended: bool
}
```

## License

This project is licensed under the terms specified in the repository license file.

## Contributing

Please read the contributing guidelines before submitting pull requests or issues.