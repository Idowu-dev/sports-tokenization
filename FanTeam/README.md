# ⚽ FanTeam - Sports Team Tokenization Platform

A revolutionary Stacks blockchain smart contract that enables fans to buy, own, and govern their favorite sports teams through tokenization and decentralized governance.

## 📋 Overview

FanTeam transforms sports fan engagement by allowing supporters to purchase team tokens, participate in team governance, and earn rewards based on team performance. Each sports team can issue their own tokens, creating a new economy where fans become true stakeholders.

## ✨ Features

- **Team Token Creation**: Sports teams issue their own fungible tokens
- **Fan Ownership**: Supporters buy tokens to become partial team owners
- **Democratic Governance**: Token holders vote on team decisions and proposals
- **Performance Tracking**: On-chain recording of wins, losses, and statistics
- **Reward Distribution**: Performance-based profit sharing with token holders
- **Secondary Markets**: Tradeable team ownership tokens
- **Transparent Operations**: All governance and performance data on-chain

## 🚀 Quick Start

### Deploy Contract
```bash
clarinet check
clarinet test
clarinet deploy
```

### Core Workflow

1. **Team Creation**: Manager creates team and issues initial tokens
2. **Fan Investment**: Supporters purchase team tokens
3. **Governance**: Token holders create and vote on proposals
4. **Performance**: Teams record game results on-chain
5. **Rewards**: Successful teams distribute profits to token holders

## ⚽ Key Functions

### For Platform Owner
- `initialize()` - Initialize the platform
- `add-manager(principal)` - Authorize team managers

### For Team Managers
- `create-team(name, symbol, initial-tokens)` - Launch team tokens
- `update-performance(team-id, wins, losses)` - Record game results
- `distribute-rewards(team-id, season, amount)` - Share profits with fans

### For Fans
- `buy-tokens(team-id, amount)` - Purchase team ownership
- `transfer-tokens(team-id, amount, recipient)` - Trade tokens
- `create-proposal(team-id, title, description)` - Suggest changes
- `vote-proposal(proposal-id, support)` - Participate in governance

### Analytics & Queries
- `get-team(team-id)` - Get team details and stats
- `get-team-balance(team-id, holder)` - Check ownership amount
- `get-win-percentage(team-id)` - Calculate team performance
- `get-proposal(proposal-id)` - View governance proposals
- `get-platform-stats()` - Platform-wide metrics

## 📊 Data Models

### Team Structure
```clarity
{
  name: string-ascii,
  symbol: string-ascii,
  manager: principal,
  total-tokens: uint,
  wins: uint,
  losses: uint,
  active: bool,
  created-at: uint
}
```

### Governance Proposal
```clarity
{
  team-id: uint,
  title: string-ascii,
  description: string-ascii,
  proposer: principal,
  votes-for: uint,
  votes-against: uint,
  voting-ends: uint,
  executed: bool,
  min-tokens-required: uint
}
```

## 🏆 Use Cases

### Real-World Applications
- **Professional Sports**: NBA, NFL, MLB, soccer clubs
- **College Athletics**: University team funding and decisions
- **Esports Teams**: Gaming organization governance
- **Local Leagues**: Community sports democratization
- **Youth Sports**: Parent and community involvement

### Governance Examples
- Vote on coaching staff changes
- Decide on player trades and acquisitions
- Choose team uniforms and merchandise
- Stadium naming rights and sponsorships
- Budget allocation for team improvements

## 💰 Economic Model

### Token Value Drivers
- **Team Performance**: Winning teams = higher token value
- **Reward Distributions**: Share in team profits and revenues
- **Governance Rights**: Voting power in team decisions
- **Exclusive Benefits**: Access to events, merchandise, experiences

### Revenue Streams
- Token sales to fans
- Performance-based rewards
- Merchandise and licensing rights
- Stadium and sponsorship revenues

## 🔒 Security Features

- **Role-Based Access**: Managers control team operations
- **Voting Validation**: Token-weighted governance system
- **Transfer Protection**: Secure token ownership transfers
- **Proposal Safeguards**: Minimum token requirements for proposals
- **Performance Integrity**: Manager-only stat updates

## 🧪 Example Usage

```clarity
;; 1. Initialize platform
(contract-call? .sports-team-tokens initialize)

;; 2. Add team manager
(contract-call? .sports-team-tokens add-manager 'SP1MANAGER...)

;; 3. Create team
(contract-call? .sports-team-tokens create-team 
  "Manchester Stacks" "MAN" u1000000)

;; 4. Fan buys tokens
(contract-call? .sports-team-tokens buy-tokens u1 u10000)

;; 5. Create governance proposal
(contract-call? .sports-team-tokens create-proposal u1
  "New Coach Hire" "Should we hire Coach Johnson?" u1000)

;; 6. Vote on proposal
(contract-call? .sports-team-tokens vote-proposal u1 true)

;; 7. Update team performance
(contract-call? .sports-team-tokens update-performance u1 u15 u5)

;; 8. Check win percentage
(contract-call? .sports-team-tokens get-win-percentage u1)
```

## 🎯 Revolutionary Benefits

### For Fans
- **Real Ownership**: Actual stake in team success
- **Voice in Decisions**: Democratic participation in team choices
- **Financial Returns**: Earn rewards from team performance
- **Enhanced Engagement**: Deeper connection to team

### For Teams
- **New Revenue Streams**: Token sales and fan investment
- **Community Building**: Stronger fan loyalty and engagement
- **Transparent Operations**: Open governance builds trust
- **Global Reach**: Access to worldwide supporter base

### for Sports Industry
- **Democratized Ownership**: Break traditional ownership barriers
- **Fan-Centric Model**: Put supporters at center of decisions
- **Performance Incentives**: Align fan and team interests
- **Innovation Platform**: New sports business models

## 🧪 Testing

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check

# Run specific test
clarinet test tests/sports-team-tests.ts
```

## 🛠️ Development

### Prerequisites
- Clarinet CLI
- Stacks blockchain knowledge
- Understanding of sports economics

### Project Structure
```
stacks-sports-tokenization/
├── contracts/
│   └── sports-team-tokens.clar
├── tests/
│   └── sports-team-tests.ts
├── Clarinet.toml
└── README.md
```

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/team-management`)
3. Add comprehensive tests
4. Ensure all tests pass
5. Submit pull request

## 📄 License

MIT License - see LICENSE file for details

## 🌟 Future Enhancements

- Multi-sport league support
- Advanced analytics dashboard
- Player token integration
- Fantasy sports integration
- Mobile app interface
- Cross-chain compatibility