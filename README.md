# 🗳️ Decentralized Voting System

A secure, transparent, and feature-rich blockchain voting system built with Solidity. Supports both weighted and quadratic voting mechanisms with vote delegation capabilities.

## 🌟 Features

### Core Functionality
- ✅ **Weighted Voting** - Voters have different voting power based on assigned weights
- ✅ **Quadratic Voting** - Fair voting mechanism where vote cost = votes² (prevents vote buying)
- ✅ **Vote Delegation** - Delegate your voting power to trusted addresses
- ✅ **Proposal Management** - Create and manage proposals with deadlines
- ✅ **Transparent Results** - All votes and results visible on-chain
- ✅ **Admin Controls** - Secure admin functions for voter registration and proposal creation

### Security Features
- 🔒 Prevents double voting
- 🔒 Delegation loop detection
- 🔒 Time-bound voting periods
- 🔒 Admin-only sensitive functions

## 📋 Contract Details

- **Network**: Flow EVM Testnet (Chain ID: 545)
- **Solidity Version**: ^0.8.0
- **License**: MIT

## 🚀 Getting Started

### Prerequisites
- MetaMask or compatible Web3 wallet
- Flow testnet tokens (get from [Flow Testnet Faucet](https://testnet-faucet.onflow.org/))
- Access to [Remix IDE](https://remix.ethereum.org/)

### Deployment Steps

1. **Open Remix IDE**
   - Navigate to https://remix.ethereum.org/

2. **Create Contract File**
   - Create new file: `DecentralizedVoting.sol`
   - Paste the contract code

3. **Compile**
   - Solidity Compiler → Select version 0.8.0+
   - Click "Compile DecentralizedVoting.sol"

4. **Deploy**
   - Deploy & Run Transactions tab
   - Environment: Injected Provider (MetaMask)
   - Set `_useQuadraticVoting`: `true` or `false`
   - Click "Deploy"
   - Confirm transaction in MetaMask

## 📖 Usage Guide

### For Administrators

#### 1. Register Voters
```solidity
registerVoter(voterAddress, weight)
```
- `voterAddress`: Address of the voter
- `weight`: Voting power (e.g., 100, 50, 25)

**Example:**
```
registerVoter(0x123..., 100)  // Voter can cast up to 10 votes in quadratic mode
```

#### 2. Create Proposals
```solidity
createProposal(description, votingPeriod)
```
- `description`: Proposal text
- `votingPeriod`: Duration in seconds

**Example:**
```
createProposal("Should we upgrade the protocol?", 604800)  // 7 days
```

#### 3. Execute Proposals
```solidity
executeProposal(proposalId)
```
- Call after voting period ends
- Only executable once per proposal

#### 4. Toggle Voting
```solidity
toggleVoting()
```
- Enable/disable voting system-wide

### For Voters

#### 1. Cast Your Vote
```solidity
vote(proposalId, voteAmount)
```

**Weighted Voting Mode:**
```
vote(1, 50)  // Cast 50 votes (must have weight >= 50)
```

**Quadratic Voting Mode:**
```
vote(1, 10)  // Cast 10 votes (costs 100 weight: 10² = 100)
```

#### 2. Delegate Your Vote
```solidity
delegateVote(delegateAddress)
```
- Transfers your voting power to another registered voter
- Cannot be undone for current voting session
- Prevents delegation loops

**Example:**
```
delegateVote(0x456...)  // Delegate to trusted address
```

### View Functions
<img width="1440" height="877" alt="image" src="https://github.com/user-attachments/assets/ba1caffe-2d7c-4e6c-9b31-7244673e5853" />

#### Get Proposal Details
```solidity
getProposal(proposalId)
```
Returns: id, description, voteCount, deadline, executed

#### Check Voter Information
```solidity
getVoterInfo(voterAddress)
```
Returns: weight, delegate, hasRegistered

#### Check Vote Status
```solidity
hasVoted(proposalId, voterAddress)
```
Returns: true/false

## 🎮 Example Workflow

### Scenario: Community DAO Vote

1. **Setup** (Admin)
```solidity
// Deploy with quadratic voting
Constructor: _useQuadraticVoting = true

// Register 5 community members
registerVoter(0xAlice, 100)   // Can cast up to 10 votes
registerVoter(0xBob, 64)      // Can cast up to 8 votes
registerVoter(0xCarol, 36)    // Can cast up to 6 votes
registerVoter(0xDave, 25)     // Can cast up to 5 votes
registerVoter(0xEve, 16)      // Can cast up to 4 votes
```

2. **Create Proposal** (Admin)
```solidity
createProposal("Allocate 10,000 tokens for marketing campaign?", 259200)  // 3 days
```

3. **Voting Period**
```solidity
// Alice votes strongly in favor
vote(1, 9)  // Costs 81 weight

// Bob delegates to Carol
delegateVote(0xCarol)  // Carol now has 100 weight (64 + 36)

// Carol votes
vote(1, 10)  // Costs 100 weight (using combined power)

// Dave votes against (on a different proposal)
vote(2, 5)  // Costs 25 weight
```

4. **Results & Execution** (Admin)
```solidity
// After 3 days, check results
getProposal(1)  // Returns vote count and status

// Execute if passed
executeProposal(1)
```

## 🔧 Configuration Options

### Voting Modes

| Mode | Description | Use Case |
|------|-------------|----------|
| **Weighted** | Direct weight → votes | Token holders, shareholders |
| **Quadratic** | Cost = votes² | Community governance, preventing plutocracy |

### Time Periods

Common voting periods:
- **1 hour**: `3600`
- **1 day**: `86400`
- **1 week**: `604800`
- **1 month**: `2592000`

## 🛡️ Security Considerations

### Best Practices
1. ✅ Only register trusted voters
2. ✅ Set appropriate voting periods (not too short)
3. ✅ Review proposals before execution
4. ✅ Use quadratic voting for fair community decisions
5. ✅ Keep admin key secure (consider multi-sig)

### Known Limitations
- Admin has significant power (consider decentralizing)
- No vote removal/changing after casting
- Delegation cannot be revoked during active voting
- Execution logic is symbolic (implement your own)

## 📊 Gas Estimates

Approximate gas costs on Flow EVM Testnet:

| Function | Gas Cost |
|----------|----------|
| Deploy | ~2,500,000 |
| registerVoter | ~50,000 |
| createProposal | ~100,000 |
| vote | ~70,000 |
| delegateVote | ~50,000 |
| executeProposal | ~40,000 |

## 🔗 Useful Links

- **Flow EVM Testnet Explorer**: https://evm-testnet.flowscan.io/
- **Flow Testnet Faucet**: https://testnet-faucet.onflow.org/
- **Remix IDE**: https://remix.ethereum.org/
- **Flow Documentation**: https://developers.flow.com/

## 🧪 Testing

### Test Scenarios

1. **Basic Voting**
   - Register 3 voters with different weights
   - Create a proposal
   - Have all voters cast votes
   - Verify vote counts

2. **Delegation**
   - Register 2 voters
   - Voter A delegates to Voter B
   - Verify Voter B's weight increased
   - Voter B votes with combined power

3. **Quadratic vs Weighted**
   - Deploy two contracts (one each mode)
   - Test same voting scenario
   - Compare outcomes

4. **Edge Cases**
   - Try double voting (should fail)
   - Try voting after deadline (should fail)
   - Try delegating to yourself (should fail)
   - Try creating delegation loop (should fail)

## 🤝 Contributing

Feel free to fork, modify, and improve this contract! Some ideas:
- Add vote removal/changing functionality
- Implement quorum requirements
- Add multiple choice voting
- Create proposal categories
- Implement time-weighted voting
- Add snapshot functionality

## 📄 License

MIT License - feel free to use for your projects!

## ⚠️ Disclaimer

This contract is provided as-is for educational purposes. Audit thoroughly before using in production. The developers assume no liability for any losses or damages.

## 📞 Support

- Open an issue on GitHub
- Check Flow community forums
- Review Solidity documentation

---

**Built with ❤️ on Flow EVM Testnet**
