
GrantAI is a decentralized smart contract system built on Stacks blockchain that automates the selection of impactful grant proposals using AI-powered scoring mechanisms. The system provides a transparent, fair, and efficient way to allocate funding to deserving projects while minimizing human bias in the selection process.

## Features

### Core Functionality
- **Automated Proposal Submission**: Developers and organizations can submit grant proposals with detailed project information
- **AI-Powered Scoring**: Each proposal is evaluated using multiple criteria including innovation, technical feasibility, and potential impact
- **Transparent Allocation**: All scoring and allocation decisions are recorded on-chain for full transparency
- **Multi-Round Funding**: Support for multiple funding rounds with different budgets and criteria
- **Stakeholder Voting**: Community members can participate in the evaluation process through weighted voting
- **Anti-Fraud Protection**: Built-in mechanisms to prevent duplicate submissions and gaming the system

### Key Components
1. **Proposal Management**: Submit, update, and track grant proposals
2. **Scoring Engine**: AI-driven evaluation system with configurable weights
3. **Fund Management**: Secure handling of grant funds with multi-sig controls
4. **Governance System**: Decentralized decision-making for system parameters
5. **Audit Trail**: Complete history of all decisions and transactions

## System Architecture

### Smart Contract Structure
```
GrantAI/
├── contracts/
│   └── grant-allocation.clar    # Main contract handling all grant operations
├── tests/                       # Contract test files
├── settings/                   # Network configuration
└── docs/                      # Project documentation
```

### Data Models

#### Proposals
- Unique proposal ID
- Submitter principal
- Project title and description
- Funding amount requested
- Technical requirements
- Timeline and milestones
- Submission timestamp

#### Scoring Criteria
- Innovation Score (0-100)
- Technical Feasibility (0-100)
- Impact Potential (0-100)
- Team Experience (0-100)
- Resource Efficiency (0-100)

#### Fund Pools
- Total available funding
- Allocated amounts
- Remaining balance
- Distribution history

## How It Works

### 1. Proposal Submission
Organizations submit detailed grant proposals including:
- Project description and objectives
- Technical implementation plan
- Team qualifications
- Budget breakdown
- Expected outcomes and impact

### 2. AI-Powered Evaluation
The system evaluates proposals using:
- **Innovation Analysis**: Assesses uniqueness and creative approach
- **Feasibility Check**: Evaluates technical and resource requirements
- **Impact Scoring**: Measures potential benefits to the ecosystem
- **Risk Assessment**: Identifies and weighs potential challenges

### 3. Transparent Allocation
Based on scoring results:
- Proposals are ranked by total weighted score
- Funding is allocated to top-ranked proposals
- All decisions are recorded on-chain
- Community can audit the entire process

### 4. Grant Distribution
Successful proposals receive:
- Initial funding tranche
- Milestone-based payments
- Performance monitoring
- Final evaluation and reporting

## Getting Started

### Prerequisites
- Node.js (v16 or higher)
- Clarinet CLI
- Stacks wallet for testing

### Installation
```bash
# Clone the repository
git clone <repository-url>
cd GrantAI

# Install dependencies
npm install

# Check contracts
clarinet check

# Run tests
npm test
```

### Usage Examples

#### Submit a Proposal
```clarity
;; Submit a new grant proposal
(contract-call? .grant-allocation submit-proposal
    "Revolutionary DeFi Protocol"
    "Building next-generation decentralized finance tools"
    u1000000  ;; 1M microSTX
    "Technical details..."
    (list u30 u60 u90))  ;; Milestone timeline
```

#### Check Proposal Status
```clarity
;; Get proposal information
(contract-call? .grant-allocation get-proposal u1)
```

## Configuration

### Scoring Weights
The system allows configuration of scoring weights:
- Innovation: 25%
- Technical Feasibility: 25%
- Impact Potential: 30%
- Team Experience: 15%
- Resource Efficiency: 5%

### Governance Parameters
- Minimum proposal amount: 10,000 STX
- Maximum proposal amount: 1,000,000 STX
- Evaluation period: 14 days
- Voting threshold: 51%

## Security Features

- **Access Control**: Role-based permissions for different user types
- **Fund Protection**: Multi-signature requirements for large allocations
- **Anti-Gaming**: Prevents duplicate submissions and manipulation
- **Audit Logging**: Immutable record of all system interactions

## Testing

The project includes comprehensive tests covering:
- Proposal submission and validation
- Scoring algorithm accuracy
- Fund allocation mechanisms
- Access control enforcement
- Edge cases and error handling

Run tests with:
```bash
clarinet test
```

## Contributing

We welcome contributions to improve the GrantAI system:
1. Fork the repository
2. Create a feature branch
3. Implement your changes
4. Add comprehensive tests
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or support:
- Create an issue on GitHub
- Join our Discord community
- Email: support@grantai.org

## Roadmap

### Phase 1 (Current)
- ✅ Core smart contract implementation
- ✅ Basic proposal and scoring system
- ✅ Fund allocation mechanism

### Phase 2 (Next)
- 🔄 Advanced AI scoring algorithms
- 🔄 Integration with external data sources
- 🔄 Mobile application interface

### Phase 3 (Future)
- 📋 Cross-chain compatibility
- 📋 Advanced analytics dashboard
- 📋 Automated milestone verification

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Consensus**: Proof of Transfer (PoX)
- **Token**: STX
- **Development Framework**: Clarinet

---

*GrantAI - Democratizing grant allocation through AI-powered transparency and fairness.*