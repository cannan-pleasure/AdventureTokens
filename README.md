# AdventureTokens

A token reward distribution smart contract for tourism activity participation rewards built on the Stacks blockchain using Clarity.

## Overview

AdventureTokens is a comprehensive reward system that incentivizes tourism activity participation through the distribution of Adventure Tokens (ADV). The contract enables tourism activity providers to create activities and reward participants with tokens upon completion, creating a decentralized ecosystem for tourism engagement.

## Features

### 🪙 SIP-010 Compliant Token
- **Name**: Adventure Token (ADV)
- **Decimals**: 6
- **Max Supply**: 1,000,000,000 ADV tokens
- Full SIP-010 standard compliance for interoperability

### 🏃‍♀️ Activity Management
- Create and manage tourism activities
- Set custom reward amounts for each activity
- Activate/deactivate activities as needed
- Track activity completion status per user

### 👥 Provider Authorization
- Multi-tier access control system
- Contract owner can authorize activity providers
- Providers can create and manage their own activities
- Secure reward distribution mechanism

### 📊 Reward Tracking
- Automatic token minting upon activity completion
- Track total rewards earned per user
- Prevent duplicate reward claims
- Timestamp-based completion records

### 🔒 Security Features
- Owner-only administrative functions
- Provider authorization checks
- Duplicate completion prevention
- Input validation and error handling

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Token Standard**: SIP-010 Fungible Token
- **Testing Framework**: Vitest with Clarinet SDK

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Node.js](https://nodejs.org/) (v16 or later)
- [Stacks CLI](https://docs.stacks.co/stacks-cli)

### Setup
```bash
# Clone the repository
git clone https://github.com/your-username/AdventureTokens.git
cd AdventureTokens

# Navigate to contract directory
cd AdventureTokens_contract

# Install dependencies
npm install

# Run tests
npm test

# Run tests with coverage
npm run test:report
```

## Usage Examples

### For Contract Owners

#### Add Activity Provider
```clarity
;; Add a new activity provider
(contract-call? .AdventureTokens add-activity-provider 'SP2EXAMPLE...)

;; Remove an activity provider
(contract-call? .AdventureTokens remove-activity-provider 'SP2EXAMPLE...)
```

#### Mint Tokens (Emergency/Initial Distribution)
```clarity
(contract-call? .AdventureTokens mint-tokens u1000000 'SP2RECIPIENT...)
```

### For Activity Providers

#### Create Activity
```clarity
;; Create a hiking activity with 100 ADV reward
(contract-call? .AdventureTokens create-activity "Mountain Hiking Tour" u100000000)

;; Create a museum visit activity with 50 ADV reward
(contract-call? .AdventureTokens create-activity "City Museum Visit" u50000000)
```

#### Complete Activity for User
```clarity
;; Mark activity as completed for a user and distribute reward
(contract-call? .AdventureTokens complete-activity 'SP2USER... u1)
```

#### Deactivate Activity
```clarity
(contract-call? .AdventureTokens deactivate-activity u1)
```

### For Users

#### Check Token Balance
```clarity
(contract-call? .AdventureTokens get-balance 'SP2USER...)
```

#### Transfer Tokens
```clarity
(contract-call? .AdventureTokens transfer u1000000 tx-sender 'SP2RECIPIENT... none)
```

## Contract Functions Documentation

### Public Functions

#### Token Functions (SIP-010)
- `transfer(amount, from, to, memo)` - Transfer tokens between addresses
- `get-name()` - Returns token name
- `get-symbol()` - Returns token symbol
- `get-decimals()` - Returns token decimals
- `get-balance(user)` - Get user's token balance
- `get-total-supply()` - Get total token supply
- `get-token-uri()` - Get token metadata URI
- `set-token-uri(new-uri)` - Set token metadata URI (owner only)

#### Administrative Functions
- `add-activity-provider(provider)` - Authorize activity provider (owner only)
- `remove-activity-provider(provider)` - Remove activity provider (owner only)
- `mint-tokens(amount, recipient)` - Mint tokens (owner only)

#### Activity Management
- `create-activity(name, reward-amount)` - Create new activity (providers only)
- `deactivate-activity(activity-id)` - Deactivate activity (provider/owner only)
- `complete-activity(user, activity-id)` - Mark activity complete and reward user

### Read-Only Functions

- `is-activity-provider(provider)` - Check if address is authorized provider
- `get-activity(activity-id)` - Get activity details
- `has-completed-activity(user, activity-id)` - Check completion status
- `get-user-total-rewards(user)` - Get total rewards earned by user
- `get-total-activities()` - Get total number of activities created
- `get-activity-completion-timestamp(user, activity-id)` - Get completion timestamp

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Function restricted to contract owner |
| u101 | `err-not-token-owner` | Not authorized to transfer tokens |
| u102 | `err-insufficient-balance` | Insufficient token balance |
| u103 | `err-activity-not-found` | Activity does not exist or is inactive |
| u104 | `err-activity-already-completed` | User already completed this activity |
| u105 | `err-invalid-amount` | Invalid reward amount (must be > 0) |
| u106 | `err-activity-provider-not-authorized` | Not authorized as activity provider |

## Deployment Guide

### Testnet Deployment
```bash
# Deploy to testnet
clarinet deployments generate --testnet

# Apply deployment
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment
```bash
# Generate mainnet deployment plan
clarinet deployments generate --mainnet

# Review deployment plan carefully
cat deployments/default.mainnet-plan.yaml

# Apply to mainnet (requires sufficient STX for fees)
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Post-Deployment Setup
1. Add initial activity providers using `add-activity-provider`
2. Set token URI for metadata using `set-token-uri`
3. Create initial activities using `create-activity`
4. Test reward distribution with small amounts

## Security Considerations

### Access Control
- Only contract owner can add/remove providers and mint tokens
- Activity providers can only manage their own activities
- Users cannot self-reward or duplicate completions

### Best Practices
- Always validate activity IDs before completion
- Monitor for unusual reward distribution patterns
- Regularly audit activity provider permissions
- Implement rate limiting in frontend applications

### Known Limitations
- No built-in reward caps per user
- Activity deactivation doesn't refund unused allocations
- No automatic token burning mechanism

## Development and Testing

### Running Tests
```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for development
npm run test:watch
```

### Test Coverage
The test suite covers:
- Token operations (transfer, balance, supply)
- Activity provider management
- Activity creation and management
- Reward distribution logic
- Error conditions and edge cases

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the ISC License - see the LICENSE file for details.

## Support

For support and questions:
- Open an issue on GitHub
- Contact the development team
- Review the Clarity documentation: https://docs.stacks.co/clarity

## Roadmap

- [ ] SIP-010 trait implementation
- [ ] Multi-signature provider management
- [ ] Reward cap mechanisms
- [ ] Integration with tourism platforms
- [ ] Mobile app SDK
- [ ] Analytics dashboard

---

Built with ❤️ on Stacks blockchain