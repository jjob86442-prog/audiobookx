
## Overview

AudioBookX revolutionizes the audiobook industry by eliminating intermediaries and ensuring authors receive fair compensation for their work. Listeners can purchase audiobooks directly using STX tokens, with all transactions recorded on-chain for complete transparency.

## Core Features

### For Authors
- **Register Audiobooks**: Upload metadata including title, description, duration, and pricing
- **Set Custom Pricing**: Control your audiobook prices in microSTX
- **Withdraw Earnings**: Direct access to accumulated revenue without platform fees
- **Update Content**: Modify audiobook details and availability
- **Track Sales**: Monitor purchase statistics and revenue in real-time

### For Listeners
- **Browse Catalog**: Discover available audiobooks with detailed information
- **Purchase Access**: Buy permanent access rights to audiobooks
- **Verify Ownership**: Cryptographically proven ownership on the blockchain
- **Gift Audiobooks**: Transfer access rights to other users
- **Leave Reviews**: Rate and review audiobooks with on-chain attestation

### Platform Features
- **Revenue Tracking**: Transparent earnings distribution
- **Access Control**: Verify listener ownership before content delivery
- **Statistics Dashboard**: View platform-wide metrics
- **Author Verification**: Identity management for content creators
- **Dispute Resolution**: On-chain record of all transactions

## Technical Architecture

The smart contract manages:
- Audiobook registry with metadata storage
- Purchase records and ownership tracking
- Author revenue accumulation and withdrawal
- Access rights verification
- Review and rating system
- Sales statistics and analytics

## Data Structures

### Audiobook Record
- Unique identifier
- Author principal
- Title and description
- Duration in seconds
- Price in microSTX
- Total purchases
- Revenue tracking
- Active status

### Purchase Record
- Listener principal
- Audiobook identifier
- Purchase timestamp
- Amount paid
- Access status

### Review System
- Reviewer principal
- Audiobook identifier
- Rating (1-5 stars)
- Review text
- Timestamp

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet
- Basic understanding of Clarity smart contracts

### Installation

```bash
git clone <repository-url>
cd audiobookx
clarinet check
```

### Running Tests

```bash
clarinet test
```

### Deployment

```bash
clarinet deploy
```

## Usage Examples

### Register an Audiobook
Authors call the `register-audiobook` function with metadata and pricing information.

### Purchase an Audiobook
Listeners send STX to purchase permanent access rights.

### Withdraw Earnings
Authors retrieve accumulated revenue directly to their wallet.

### Verify Access
Off-chain services query ownership before streaming content.

## Security Considerations

- Author-only modifications to their audiobooks
- Immutable purchase records
- Protected withdrawal functions
- Overflow-safe arithmetic operations
- Input validation on all public functions

## Revenue Model

- Direct author-to-listener transactions
- Zero platform fees (optional governance fee can be added)
- Instant settlement
- Transparent accounting

## Future Enhancements

- Multi-author collaborations
- Subscription models
- Fractional ownership
- Royalty splits
- Enhanced discovery algorithms
- Integration with IPFS for content storage

## License

MIT License

## Contributing

Contributions welcome. Please submit pull requests with clear descriptions and tests.

## Support

For issues and questions, please open a GitHub issue or contact the development team.

---

Built with Clarity on Stacks blockchain.
