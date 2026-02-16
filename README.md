# CarbonSink

A Clarity smart contract for tokenizing carbon credits from direct air capture (DAC) and carbon removal projects on the Stacks blockchain. CarbonSink enables transparent, verifiable carbon credit issuance, trading, and retirement through blockchain technology.

## Overview

CarbonSink is a synthetic instrument that brings carbon removal credits on-chain, enabling:

- Transparent carbon removal project registration and verification
- Tokenized carbon credits as SIP-010 fungible tokens
- Verifiable credit issuance and batch tracking
- Permanent retirement of carbon credits
- Decentralized verification system

## Features

- **SIP-010 Compliance**: Full implementation of the Stacks fungible token standard
- **Project Registry**: Register and manage carbon removal projects with detailed metadata
- **Verification System**: Multi-party verifier authorization for project validation
- **Credit Issuance**: Mint tokenized carbon credits tied to specific project batches
- **Batch Tracking**: Track credit batches with vintage year and verification standards
- **Credit Retirement**: Permanently retire credits with on-chain proof
- **Access Control**: Role-based permissions for contract owner, verifiers, and project owners
- **Transparency**: Complete on-chain history of all credits issued and retired

## Technical Specifications

### Token Details

- **Token Name**: CarbonSink Credit
- **Token Symbol**: CSC
- **Decimals**: 6
- **Standard**: SIP-010 Fungible Token
- **Blockchain**: Stacks
- **Language**: Clarity v3

### Contract Architecture

The contract maintains several key data structures:

- **Projects**: Registry of carbon removal projects with metadata
- **Credit Batches**: Individual issuances of carbon credits
- **Retired Credits**: Record of permanently retired credits
- **Verifiers**: Authorized third-party verifiers
- **Project Owners**: Access control for project management

### Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | err-owner-only | Action requires contract owner |
| u101 | err-not-authorized | Caller not authorized for this action |
| u102 | err-project-not-found | Project ID does not exist |
| u103 | err-project-already-exists | Project ID already registered |
| u104 | err-invalid-amount | Amount must be greater than zero |
| u105 | err-insufficient-balance | Insufficient token balance |
| u106 | err-project-not-verified | Project must be verified before issuing credits |
| u107 | err-already-verified | Project already verified |
| u108 | err-invalid-project | Project is not active |
| u109 | err-credit-already-retired | Credit batch already retired |
| u110 | err-transfer-failed | Token transfer failed |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- [Node.js](https://nodejs.org/) (v16 or later)
- [Stacks Wallet](https://www.hiro.so/wallet) for mainnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CarbonSink
```

2. Navigate to the contract directory:
```bash
cd CarbonSink_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Project Registration

Register a new carbon removal project:

```clarity
(contract-call? .CarbonSink register-project
    "Direct Air Capture Plant - Iceland"
    "Reykjavik, Iceland"
    "Direct Air Capture"
    u10000)  ;; 10,000 tons per year capacity
```

### Authorize a Verifier

Contract owner authorizes a third-party verifier:

```clarity
(contract-call? .CarbonSink authorize-verifier
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    "Climate Verification International")
```

### Verify a Project

Authorized verifier validates a project:

```clarity
(contract-call? .CarbonSink verify-project u1)
```

### Issue Carbon Credits

Project owner issues credits after verification:

```clarity
(contract-call? .CarbonSink issue-credits
    u1                          ;; project-id
    u5000000000                 ;; 5,000 tons (with 6 decimals)
    u2024                       ;; vintage year
    "Gold Standard VER")        ;; verification standard
```

### Transfer Credits

Transfer carbon credits between accounts:

```clarity
(contract-call? .CarbonSink transfer
    u1000000000                 ;; 1,000 tons
    tx-sender
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    none)                       ;; optional memo
```

### Retire Credits

Permanently retire credits to claim carbon offset:

```clarity
(contract-call? .CarbonSink retire-credits
    u1                          ;; batch-id
    u500000000                  ;; 500 tons
    "Corporate carbon neutrality offset - Q1 2024")
```

## Contract Functions Documentation

### Administrative Functions

#### `authorize-verifier`
Authorizes a principal as a project verifier.
- **Access**: Contract owner only
- **Parameters**:
  - `verifier` (principal): Address to authorize
  - `name` (string-ascii 128): Verifier organization name
- **Returns**: `(ok bool)`

#### `revoke-verifier`
Revokes verifier authorization.
- **Access**: Contract owner only
- **Parameters**:
  - `verifier` (principal): Address to revoke
- **Returns**: `(ok bool)`

### Project Management Functions

#### `register-project`
Registers a new carbon removal project.
- **Access**: Public
- **Parameters**:
  - `name` (string-ascii 256): Project name
  - `location` (string-ascii 256): Geographic location
  - `technology` (string-ascii 128): Carbon removal technology type
  - `capacity-tons-per-year` (uint): Annual removal capacity
- **Returns**: `(ok uint)` - project ID

#### `verify-project`
Verifies a registered project.
- **Access**: Authorized verifiers only
- **Parameters**:
  - `project-id` (uint): Project to verify
- **Returns**: `(ok bool)`

### Credit Issuance Functions

#### `issue-credits`
Issues carbon credits for a verified project.
- **Access**: Project owner only
- **Parameters**:
  - `project-id` (uint): Project issuing credits
  - `amount` (uint): Credit amount (with 6 decimals)
  - `vintage` (uint): Year of carbon removal
  - `verification-standard` (string-ascii 64): Standard used (e.g., "Gold Standard")
- **Returns**: `(ok uint)` - batch ID

### Credit Retirement Functions

#### `retire-credits`
Permanently retires carbon credits.
- **Access**: Credit holder
- **Parameters**:
  - `batch-id` (uint): Batch to retire from
  - `amount` (uint): Amount to retire
  - `reason` (string-ascii 256): Retirement reason/purpose
- **Returns**: `(ok bool)`

### SIP-010 Token Functions

#### `transfer`
Transfers tokens between accounts.
- **Parameters**:
  - `amount` (uint): Amount to transfer
  - `sender` (principal): Sender address
  - `recipient` (principal): Recipient address
  - `memo` (optional buff 34): Optional transfer memo
- **Returns**: `(ok bool)`

#### `get-balance`
Gets token balance for an account.
- **Parameters**: `account` (principal)
- **Returns**: `(ok uint)`

#### `get-total-supply`
Gets total supply of carbon credits.
- **Returns**: `(ok uint)`

#### `get-name`
Returns token name.
- **Returns**: `(ok "CarbonSink Credit")`

#### `get-symbol`
Returns token symbol.
- **Returns**: `(ok "CSC")`

#### `get-decimals`
Returns token decimals.
- **Returns**: `(ok u6)`

#### `get-token-uri`
Returns token metadata URI.
- **Returns**: `(some u"https://carbonsink.io/metadata")`

### Read-Only Functions

#### `get-project`
Retrieves project details.
- **Parameters**: `project-id` (uint)
- **Returns**: Project data or none

#### `get-credit-batch`
Retrieves credit batch details.
- **Parameters**: `batch-id` (uint)
- **Returns**: Batch data or none

#### `get-retired-credits`
Retrieves retirement record.
- **Parameters**:
  - `owner` (principal)
  - `batch-id` (uint)
- **Returns**: Retirement data or none

#### `is-verifier`
Checks if address is authorized verifier.
- **Parameters**: `verifier` (principal)
- **Returns**: bool

#### `is-project-owner`
Checks project ownership.
- **Parameters**:
  - `owner` (principal)
  - `project-id` (uint)
- **Returns**: bool

#### `get-total-projects`
Returns total number of registered projects.
- **Returns**: `(ok uint)`

#### `get-total-credits-issued`
Returns total credits issued across all projects.
- **Returns**: `(ok uint)`

#### `get-total-credits-retired`
Returns total credits permanently retired.
- **Returns**: `(ok uint)`

#### `get-contract-owner`
Returns contract owner address.
- **Returns**: `(ok principal)`

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `CarbonSink_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
cd CarbonSink_contract
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

3. Verify deployment on [Stacks Explorer (Testnet)](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Update mainnet configuration in `CarbonSink_contract/settings/Mainnet.toml`

2. Ensure the SIP-010 trait is properly imported (uncomment line 10 in contract):
```clarity
(use-trait sip-010-trait 'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE.sip-010-trait-ft-standard.sip-010-trait)
```

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the deployment plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

6. Verify on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment Steps

1. Authorize initial verifiers using `authorize-verifier`
2. Update token metadata URI if needed
3. Document the deployed contract address
4. Set up monitoring and event tracking

## Security Considerations

### Access Control

- **Contract Owner**: Has exclusive rights to authorize/revoke verifiers
- **Verifiers**: Can only verify projects, not issue credits
- **Project Owners**: Can only issue credits for their verified projects
- **Credit Holders**: Can transfer or retire credits they own

### Key Security Features

1. **Verification Requirement**: Projects must be verified before issuing credits
2. **Ownership Validation**: Only project owners can issue credits for their projects
3. **Balance Checks**: Retirement requires sufficient token balance
4. **Immutable Records**: All issuances and retirements are permanently recorded on-chain
5. **No Double Retirement**: Prevents retiring the same credits multiple times
6. **No Minting After Retirement**: Retired credits are permanently burned

### Best Practices

- Always verify project legitimacy before authorization
- Use established verification standards (Gold Standard, Verra VCS, etc.)
- Implement off-chain verification processes before on-chain verification
- Monitor credit issuance rates against project capacity
- Maintain detailed off-chain documentation for all projects
- Regular audits of verifier activities
- Implement multi-signature wallet for contract owner operations

### Known Limitations

- No built-in oracle integration for automated verification
- Project capacity limits are not enforced on-chain
- Vintage year validation is not enforced (relies on verifiers)
- Token URI is static and requires contract upgrade to modify

## Development

### Contract Structure

```
CarbonSink_contract/
├── contracts/
│   └── CarbonSink.clar          # Main contract
├── settings/
│   ├── Devnet.toml              # Development network config
│   ├── Testnet.toml             # Testnet config
│   └── Mainnet.toml             # Mainnet config
├── Clarinet.toml                # Project configuration
├── package.json                 # Node dependencies
└── tsconfig.json                # TypeScript configuration
```

### Testing

Create test files in `tests/` directory:

```bash
clarinet test
```

### Code Analysis

Run the Clarity checker:

```bash
clarinet check
```

### Local Console

Start an interactive Clarity console:

```bash
clarinet console
```

## Contributing

Contributions are welcome. Please ensure:

- All tests pass
- Code follows Clarity best practices
- Security implications are documented
- Changes maintain SIP-010 compliance

## License

This project's license should be specified by the repository owner.

## Support

For issues, questions, or contributions, please refer to the project repository.

---

**Disclaimer**: This smart contract handles carbon credits which may have regulatory implications. Ensure compliance with local regulations and obtain proper legal advice before deployment and use in production environments.
