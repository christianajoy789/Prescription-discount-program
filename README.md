# Prescription Discount Program

A blockchain-based pharmaceutical savings platform that aggregates discount programs and negotiates group rates for uninsured patients, providing transparent and verifiable medication cost tracking.

## Overview

The Prescription Discount Program is a decentralized smart contract system built on the Stacks blockchain using Clarity. This platform helps uninsured patients access affordable medications by:

- Aggregating multiple discount programs into a single platform
- Negotiating group rates based on collective purchasing power
- Verifying patient eligibility for discount programs
- Processing and tracking savings across transactions
- Maintaining transparent medication cost records

## Features

### Core Functionality

- **Discount Program Management**: Register and manage multiple pharmaceutical discount programs with varying discount rates and eligibility criteria
- **Eligibility Verification**: Verify patient eligibility for discount programs based on income level and insurance status
- **Group Rate Negotiation**: Leverage collective purchasing power to negotiate better rates with pharmaceutical providers
- **Savings Processing**: Calculate and apply discounts to prescription purchases in real-time
- **Cost Tracking**: Maintain comprehensive records of medication costs, savings, and transaction history
- **Patient Registration**: Secure patient enrollment with privacy-preserving eligibility verification

## Smart Contracts

### discount-coordinator

The main contract that coordinates all discount program operations, including:

- Discount program registration and management
- Patient eligibility verification and enrollment
- Prescription purchase processing with discount application
- Group rate calculation and negotiation
- Savings tracking and reporting
- Cost history maintenance

## Technical Architecture

### Data Structures

- **Discount Programs**: Store program details including discount rates, eligibility requirements, and active status
- **Patient Records**: Maintain eligibility status, enrolled programs, and total savings
- **Prescriptions**: Track medication details, original prices, discounted prices, and savings
- **Group Rates**: Record negotiated rates based on patient volume and purchasing power

### Security Features

- Owner-only administrative functions
- Eligibility verification before discount application
- Immutable transaction history
- Program activation/deactivation controls
- Secure patient data handling

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Stacks Wallet](https://www.hiro.so/wallet) - For interacting with deployed contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/christianajoy789/Prescription-discount-program.git
cd Prescription-discount-program

# Install dependencies
npm install

# Run tests
clarinet test

# Check contract syntax
clarinet check
```

### Development

```bash
# Start Clarinet console
clarinet console

# Deploy to devnet
clarinet integrate
```

## Usage Examples

### Register a Discount Program

```clarity
(contract-call? .discount-coordinator register-program 
  "Generic Medication Discount" 
  u25  ;; 25% discount
  u30000)  ;; Max income for eligibility
```

### Enroll Patient

```clarity
(contract-call? .discount-coordinator enroll-patient 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
  u25000  ;; Patient income
  false)  ;; Has insurance
```

### Process Prescription Purchase

```clarity
(contract-call? .discount-coordinator process-prescription
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  "Metformin 500mg"
  u100  ;; Original price
  u1)  ;; Program ID
```

## Benefits

### For Patients

- **Cost Savings**: Access to multiple discount programs and negotiated group rates
- **Transparency**: Clear visibility into medication costs and savings
- **No Insurance Required**: Designed specifically for uninsured patients
- **Easy Access**: Simplified enrollment and eligibility verification
- **Privacy**: Secure handling of personal and financial information

### For Healthcare Providers

- **Increased Access**: Help more patients afford necessary medications
- **Simplified Administration**: Automated discount calculation and application
- **Verified Eligibility**: Built-in verification reduces fraud
- **Comprehensive Reporting**: Track program effectiveness and savings

### For Pharmaceutical Companies

- **Market Expansion**: Reach price-sensitive patients who might otherwise forgo treatment
- **Volume-Based Pricing**: Negotiate group rates based on aggregate demand
- **Program Management**: Efficiently manage multiple discount programs
- **Compliance**: Transparent and auditable discount distribution

## Contract Functions

### Administrative Functions

- `register-program`: Add new discount programs to the platform
- `update-program-status`: Activate or deactivate discount programs
- `update-program-discount`: Modify discount rates for existing programs

### Patient Functions

- `enroll-patient`: Register patients and verify eligibility
- `update-patient-status`: Modify patient eligibility status
- `get-patient-savings`: Retrieve total savings for a patient

### Transaction Functions

- `process-prescription`: Apply discounts and record prescription purchases
- `calculate-discount`: Compute discount amount for a given purchase
- `get-prescription-details`: Retrieve specific prescription information

### Query Functions

- `get-program-info`: View discount program details
- `get-patient-info`: Access patient enrollment and savings data
- `get-total-programs`: Count registered discount programs
- `get-total-prescriptions`: Count processed prescriptions

## Roadmap

- [ ] Integration with pharmacy point-of-sale systems
- [ ] Multi-medication bundle discounts
- [ ] Pharmacy network partnerships
- [ ] Mobile application for patients
- [ ] Advanced analytics dashboard
- [ ] Automatic eligibility re-verification
- [ ] Prescription refill reminders
- [ ] Drug interaction checking

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs, feature requests, or documentation improvements.

## License

MIT License - see LICENSE file for details

## Support

For questions, issues, or support, please open an issue on GitHub or contact the development team.

## Acknowledgments

Built with Clarity for the Stacks blockchain, leveraging Bitcoin's security for transparent and verifiable pharmaceutical discount management.
