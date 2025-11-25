# Letterpress Print Shop Type Inventory Management

A comprehensive blockchain-based platform for cataloging metal type, managing font inventory, coordinating print jobs, maintaining press equipment, and preserving printing heritage.

## Overview

This smart contract system provides traditional printing operations with a decentralized solution for managing letterpress inventory, tracking print jobs, and maintaining historic equipment. The platform ensures transparency, immutability, and efficient coordination of printing resources.

## Features

### Metal Type Cataloging
- Register and track individual metal type pieces by font, size, and style
- Document type condition and location within the shop
- Track usage history and availability status
- Maintain detailed records of rare and historic typefaces

### Font Inventory Management
- Comprehensive inventory system for complete font sets
- Track character availability and quantity per font
- Monitor missing or damaged characters
- Coordinate type restocking and acquisitions

### Print Job Coordination
- Create and manage custom print job requests
- Allocate metal type resources to active projects
- Track job progress from setup to completion
- Calculate material usage and costs per job

### Press Equipment Maintenance
- Register printing presses and equipment
- Schedule and log maintenance activities
- Track equipment condition and repair history
- Ensure operational safety and quality standards

### Heritage Preservation
- Document historic printing equipment and techniques
- Maintain provenance records for antique type and presses
- Archive completed print jobs and design specifications
- Preserve traditional printing knowledge and craftsmanship

## Smart Contract Architecture

The system uses a single comprehensive contract that manages all aspects of letterpress operations:

- **Type Registry**: Catalog of metal type inventory with detailed metadata
- **Job Management**: Print job creation, tracking, and completion workflow
- **Equipment Tracking**: Press and tool maintenance scheduling and logging
- **Resource Allocation**: Type assignment and availability management
- **Historical Archive**: Preservation of printing heritage and techniques

## Use Cases

- **Print Shop Operations**: Daily management of inventory and production
- **Custom Printing Projects**: Client job tracking and resource coordination
- **Equipment Maintenance**: Preventive care and repair scheduling
- **Educational Programs**: Teaching traditional printing techniques
- **Historical Preservation**: Archiving rare type and equipment documentation

## Technical Stack

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Data Storage**: On-chain storage for critical inventory and job data

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for contract deployment

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Letterpress-print-shop-type-inventory-management

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Running Tests

```bash
# Execute contract tests
clarinet test

# Run specific test file
clarinet test tests/<test-file>_test.ts
```

## Contract Deployment

1. Configure deployment settings in `Clarinet.toml`
2. Set up network configurations in `settings/` directory
3. Deploy to devnet for testing:
   ```bash
   clarinet integrate
   ```
4. Deploy to testnet/mainnet using Clarinet or deployment tools

## Usage Examples

### Registering Metal Type
```clarity
;; Register a new metal type entry
(contract-call? .letterpress-inventory-manager register-type 
  "Caslon Bold" 
  u12 
  "uppercase-a" 
  u50)
```

### Creating Print Job
```clarity
;; Create a new print job
(contract-call? .letterpress-inventory-manager create-print-job 
  "Wedding Invitation Suite" 
  "Caslon Bold, Baskerville Italic" 
  u1000)
```

### Scheduling Equipment Maintenance
```clarity
;; Schedule press maintenance
(contract-call? .letterpress-inventory-manager schedule-maintenance 
  "Vandercook SP-15" 
  "Annual inspection and roller replacement")
```

## Data Models

### Type Entry
- Type ID (unique identifier)
- Font name and classification
- Size (points) and style
- Quantity available
- Condition assessment
- Location in shop
- Historical notes

### Print Job
- Job ID
- Client information
- Type requirements
- Quantity and specifications
- Status (pending, active, completed)
- Allocated resources
- Completion date

### Equipment Record
- Equipment ID
- Equipment type (press, cutter, etc.)
- Manufacturer and model
- Installation date
- Maintenance schedule
- Condition logs
- Safety certifications

## Security Considerations

- Access control for inventory modifications
- Authorization checks for job creation and type allocation
- Validation of equipment maintenance records
- Protection against unauthorized deletions or tampering
- Audit trail for all inventory transactions

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with clear description

## License

This project is open source and available under the MIT License.

## Support

For issues, questions, or contributions, please open an issue in the GitHub repository.

## Acknowledgments

Built for the traditional printing community to preserve and advance letterpress craftsmanship through modern technology.
