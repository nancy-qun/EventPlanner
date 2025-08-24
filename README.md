# EventPlanner

EventPlanner is a decentralized voting system smart contract built on the Stacks blockchain for community event planning and selection. It enables users to propose events, vote on them, and track community preferences in a transparent and secure manner.

## Features

- **Event Proposal**: Community members can propose new events with titles and descriptions
- **Democratic Voting**: Users can vote on proposed events to show their preferences
- **Vote Tracking**: Complete transparency with vote counts and voting history
- **Event Management**: Event proposers and contract owner can open/close voting
- **Anti-Fraud Protection**: Prevents duplicate voting by the same user
- **User History**: Track individual voting patterns and participation
- **Decentralized Governance**: No single point of control for event selection

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0
- **Max Event Title Length**: 100 ASCII characters
- **Max Event Description Length**: 500 ASCII characters
- **Max User Vote History**: 50 events per user

## Installation

### Prerequisites

- [Clarinet CLI](https://docs.hiro.so/clarinet/getting-started) installed
- [Node.js](https://nodejs.org/) (v16 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd EventPlanner
```

2. Install dependencies:
```bash
cd EventPlanner_contract
npm install
```

3. Verify installation:
```bash
clarinet check
```

## Usage Examples

### Deploy the Contract

```bash
clarinet deploy --devnet
```

### Interact with the Contract

#### Propose an Event
```clarity
(contract-call? .EventPlanner propose-event "Community BBQ" "Join us for a fun community barbecue in the park this Saturday!")
```

#### Vote for an Event
```clarity
(contract-call? .EventPlanner vote-for-event u1)
```

#### Check Event Details
```clarity
(contract-call? .EventPlanner get-event u1)
```

#### Close Event Voting (Only proposer or contract owner)
```clarity
(contract-call? .EventPlanner close-event-voting u1)
```

## Contract Functions Documentation

### Public Functions

#### `propose-event`
**Signature**: `(propose-event (title (string-ascii 100)) (description (string-ascii 500)))`
- **Purpose**: Create a new event proposal
- **Parameters**: 
  - `title`: Event title (max 100 characters)
  - `description`: Event description (max 500 characters)
- **Returns**: `(response uint uint)` - Event ID on success
- **Access**: Anyone

#### `vote-for-event`
**Signature**: `(vote-for-event (event-id uint))`
- **Purpose**: Vote for an existing event
- **Parameters**: `event-id`: The ID of the event to vote for
- **Returns**: `(response bool uint)` - Success confirmation
- **Access**: Anyone (one vote per user per event)

#### `close-event-voting`
**Signature**: `(close-event-voting (event-id uint))`
- **Purpose**: Close voting for a specific event
- **Parameters**: `event-id`: The ID of the event to close
- **Returns**: `(response bool uint)` - Success confirmation
- **Access**: Event proposer or contract owner only

#### `reopen-event-voting`
**Signature**: `(reopen-event-voting (event-id uint))`
- **Purpose**: Reopen voting for a specific event
- **Parameters**: `event-id`: The ID of the event to reopen
- **Returns**: `(response bool uint)` - Success confirmation
- **Access**: Event proposer or contract owner only

### Read-Only Functions

#### `get-event`
**Signature**: `(get-event (event-id uint))`
- **Purpose**: Retrieve event details
- **Returns**: Event data including title, description, proposer, vote count, status, and block height

#### `get-total-events`
**Signature**: `(get-total-events)`
- **Purpose**: Get the total number of events created
- **Returns**: `uint` - Total event count

#### `has-user-voted`
**Signature**: `(has-user-voted (event-id uint) (user principal))`
- **Purpose**: Check if a user has voted for a specific event
- **Returns**: `bool` - True if user has voted

#### `get-user-votes`
**Signature**: `(get-user-votes (user principal))`
- **Purpose**: Get a user's complete voting history
- **Returns**: `(list 50 uint)` - List of event IDs the user has voted for

#### `get-event-vote-count`
**Signature**: `(get-event-vote-count (event-id uint))`
- **Purpose**: Get the vote count for a specific event
- **Returns**: `(optional uint)` - Vote count if event exists

#### `is-event-active`
**Signature**: `(is-event-active (event-id uint))`
- **Purpose**: Check if voting is active for an event
- **Returns**: `(optional bool)` - True if voting is active

### Error Codes

- `u100`: `ERR_UNAUTHORIZED` - User lacks permission for this action
- `u101`: `ERR_EVENT_NOT_FOUND` - Event ID does not exist
- `u102`: `ERR_ALREADY_VOTED` - User has already voted for this event
- `u103`: `ERR_VOTING_CLOSED` - Voting is closed for this event
- `u104`: `ERR_INVALID_EVENT_ID` - Invalid event ID provided
- `u105`: `ERR_EVENT_ALREADY_EXISTS` - Event already exists (future use)

## Testing

Run the test suite:

```bash
npm test
```

Run tests with coverage report:

```bash
npm run test:report
```

Watch mode for development:

```bash
npm run test:watch
```

## Deployment Guide

### Development/Testing (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contracts
```

3. Interact with functions using the console

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet publish --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet publish --mainnet
```

## Security Notes

### Security Features

- **Access Control**: Only event proposers and contract owner can manage event status
- **Vote Integrity**: Prevents double voting through mapping checks
- **Input Validation**: Enforces string length limits and validates event existence
- **Immutable Records**: Vote records are permanent once cast
- **Transparent Operations**: All actions are recorded on the blockchain

### Security Considerations

- **Event Proposer Rights**: Event proposers can close/reopen their own events
- **Contract Owner Powers**: The contract owner (deployer) has administrative privileges
- **Vote Finality**: Votes cannot be changed or removed once cast
- **Resource Limits**: User vote history is limited to 50 events
- **No Token Economics**: This contract doesn't implement token-based voting weights

### Best Practices

1. **Verify Event Details**: Always check event information before voting
2. **Understand Finality**: Votes are permanent and cannot be undone
3. **Monitor Event Status**: Check if voting is active before attempting to vote
4. **Validate Event IDs**: Ensure event IDs exist before interacting with them
5. **Regular Audits**: Monitor contract interactions for unusual patterns

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For issues and questions:
- Open an issue on GitHub
- Check the Clarinet documentation
- Review the Clarity language reference

## Version History

- **v1.0.0**: Initial release with core voting functionality
  - Event proposal system
  - Democratic voting mechanism
  - Vote tracking and history
  - Access control for event management