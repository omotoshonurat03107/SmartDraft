# Drag-and-Drop Smart Contract Creator

A decentralized no-code platform for creating, customizing, and deploying smart contracts on the Stacks blockchain without any programming knowledge.

## 🌟 Features

### Core Functionality
- **No-Code Contract Creation**: Build smart contracts using a drag-and-drop interface
- **Pre-built Templates**: Ready-to-use templates for tokens, NFTs, DAOs, DeFi, and marketplaces
- **Modular Components**: Reusable contract components that can be mixed and matched
- **One-Click Deployment**: Deploy contracts directly to the Stacks blockchain
- **Gas Estimation**: Get accurate gas cost estimates before deployment

### Business Features
- **Subscription Tiers**: Basic, Pro, and Enterprise subscription plans
- **Template Marketplace**: Buy and sell custom contract templates
- **User Profiles**: Track contract creation and deployment history
- **Platform Fees**: Revenue sharing model for template creators

## 🏗️ Architecture

### Contract Components

#### Template System
- **Categories**: Token, NFT, DAO, DeFi, Marketplace templates
- **Pricing**: Basic templates (0.5 STX) and Premium templates (2 STX)
- **Usage Tracking**: Monitor template popularity and ratings

#### Component Library
- **Function Components**: Pre-built contract functions
- **Variable Components**: State variables and constants
- **Map Components**: Data storage structures
- **Trait Components**: Interface definitions

#### User Management
- **Profile System**: Track user activity and subscription status
- **Credit System**: Allocate usage credits based on subscription tier
- **Contract Registry**: Store all user-created contracts

## 💰 Pricing Structure

| Feature | Cost | Description |
|---------|------|-------------|
| Basic Template | 0.5 STX | Simple contract templates |
| Premium Template | 2 STX | Advanced contract templates |
| Deployment | 1 STX | Deploy contract to blockchain |
| Subscription | Variable | Tier-based monthly/yearly plans |

### Subscription Tiers

| Tier | Credits | Features |
|------|---------|----------|
| Basic | 10 | Basic templates, limited deployments |
| Pro | 50 | All templates, priority support |
| Enterprise | 200 | Custom components, white-label |

## 🚀 Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for payments and deployments
- Clarinet CLI for local development

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/your-repo/stx-visual-smart-contract
cd stx-visual-smart-contract
```

2. **Install Clarinet**
```bash
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.5.4/clarinet-linux-x64.tar.gz | tar xz
```

3. **Deploy locally**
```bash
clarinet console
```

### Basic Usage

#### 1. Create a Contract Template
```clarity
;; Create a basic token template
(contract-call? .stx-visual-smart-contract create-template
  "My Token Template"
  u1  ;; TEMPLATE_TOKEN
  "A simple fungible token"
  (list u1 u2 u3)  ;; component IDs
  false  ;; not premium
)
```

#### 2. Build a Contract
```clarity
;; Build a contract using components
(contract-call? .stx-visual-smart-contract build-contract
  "MyToken"
  u1  ;; template ID
  (list u1 u2)  ;; components to use
  "{\"name\": \"MyToken\", \"symbol\": \"MTK\"}"  ;; parameters
)
```

#### 3. Deploy the Contract
```clarity
;; Deploy the built contract
(contract-call? .stx-visual-smart-contract deploy-contract u1)
```

## 📚 API Reference

### Public Functions

#### Template Management
- `create-template` - Create a new contract template
- `get-template-info` - Get template details
- `get-templates-by-category` - List templates by category

#### Component Management
- `create-component` - Create a reusable component
- `get-component-info` - Get component details

#### Contract Building
- `build-contract` - Build a contract from templates and components
- `deploy-contract` - Deploy a built contract to blockchain
- `get-contract-info` - Get contract details

#### Marketplace
- `purchase-template` - Buy a template from marketplace
- `get-marketplace-listing` - Get marketplace listing details

#### Subscriptions
- `subscribe` - Purchase a subscription plan
- `get-user-profile` - Get user profile and subscription status

#### Admin Functions
- `set-platform-fee` - Set platform fee percentage (owner only)
- `pause-platform` / `unpause-platform` - Platform controls (owner only)
- `withdraw-platform-fees` - Withdraw collected fees (owner only)

### Read-Only Functions

All getter functions are read-only and don't require gas:
- `get-contract-info`
- `get-template-info`  
- `get-component-info`
- `get-user-profile`
- `get-templates-by-category`
- `get-marketplace-listing`

### Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | ERR_UNAUTHORIZED | Insufficient permissions |
| u101 | ERR_INVALID_TEMPLATE | Template not found |
| u102 | ERR_INSUFFICIENT_PAYMENT | Payment amount too low |
| u103 | ERR_CONTRACT_EXISTS | Contract already deployed |
| u104 | ERR_INVALID_COMPONENT | Component validation failed |
| u105 | ERR_DEPLOYMENT_FAILED | Deployment process failed |

## 🧪 Testing

### Run Tests
```bash
npm test
```

### Test Coverage
- ✅ Contract initialization and default data
- ✅ Template creation and management
- ✅ Component creation and validation
- ✅ Contract building workflow
- ✅ Deployment process
- ✅ Subscription management
- ✅ Marketplace functionality
- ✅ Admin controls
- ✅ Error conditions and edge cases

### Example Test
```typescript
import { describe, expect, it } from "vitest";

describe("Template Creation", () => {
  it("should create a basic template", () => {
    const result = mockClarinet.callPublicFn(
      contractIdentifier,
      "create-template",
      [
        stringAscii("Test Template"),
        uint(1), // TEMPLATE_TOKEN
        stringAscii("A test template"),
        list([uint(1), uint(2)]),
        bool(false) // not premium
      ],
      accounts.wallet_1
    );
    
    expect(result.result.type).toBe("ok");
  });
});
```

## 🛡️ Security Considerations

### Access Control
- Contract owner has administrative privileges
- Users can only modify their own contracts
- Subscription validation for premium features

### Payment Security
- All payments are atomic (succeed or fail completely)
- Platform fees are automatically calculated and distributed
- No funds are held in escrow (immediate transfers)

### Data Validation
- Component compatibility checking
- Parameter validation for all inputs
- Gas estimation to prevent out-of-gas errors

## 🔧 Development

### Local Development
```bash
# Start local blockchain
clarinet integrate

# Deploy contracts
clarinet deployments apply --devnet

# Run console
clarinet console
```

### Contract Structure
```
contracts/
├── stx-visual-smart-contract.clar  # Main contract
tests/
├── contract.test.ts                # Test suite
Clarinet.toml                       # Project configuration
```

### Adding New Templates

1. **Define Template**
```clarity
(map-set contract-templates template-id {
  name: "New Template",
  category: TEMPLATE_CATEGORY,
  description: "Template description",
  components: (list u1 u2 u3),
  premium: false,
  creator: tx-sender,
  usage-count: u0,
  rating: u0
})
```

2. **Create Components**
```clarity
(map-set contract-components component-id {
  name: "Component Name",
  component-type: COMPONENT_TYPE,
  code-template: "Clarity code template",
  parameters: (list "param1" "param2"),
  description: "Component description",
  gas-cost: u1000
})
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

### Contribution Guidelines
- Follow Clarity best practices
- Add tests for new features
- Update documentation
- Ensure all tests pass

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔗 Links

- **Documentation**: [Full API Docs](https://docs.example.com)
- **Explorer**: [Contract on Stacks Explorer](https://explorer.stacks.co)
- **Community**: [Discord Server](https://discord.gg/example)
- **Support**: [GitHub Issues](https://github.com/your-repo/issues)

## 🙏 Acknowledgments

- Built on [Stacks Blockchain](https://stacks.co)
- Powered by [Clarity Smart Contracts](https://clarity-lang.org)
- Testing with [Clarinet](https://github.com/hirosystems/clarinet)
- UI framework inspired by modern no-code platforms

---

**Made with ❤️ for the Stacks ecosystem**