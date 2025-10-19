# PrivateEquity

A multi-signature wallet smart contract for Private Equity funds requiring multiple general partner approvals for transaction execution on the Stacks blockchain.

## Overview

PrivateEquity is a secure, transparent multi-signature wallet implementation designed specifically for PE funds. The contract ensures that all fund disbursements require approval from a configurable threshold of general partners before execution, providing enhanced security and accountability for fund management.

## Features

- **Multi-Signature Authorization**: Requires multiple general partner approvals before executing transactions
- **Configurable Approval Threshold**: Owner can set the minimum number of approvals required (must be <= total GP count)
- **General Partner Management**: Add or remove general partners with owner-only permissions
- **Transaction Lifecycle Management**: Submit, approve, execute, and revoke transaction proposals
- **STX Deposit Support**: Accept and manage STX deposits into the fund
- **Transparent Transaction Tracking**: Complete audit trail of all transactions, approvals, and executions
- **Approval Revocation**: General partners can revoke their approval before transaction execution
- **Balance Inquiry**: Real-time contract balance checking

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Contract Version**: 1.0.0
- **Network Compatibility**: Mainnet, Testnet, Devnet

### Contract Constants

- `contract-owner`: The deployer of the contract (immutable)
- Default `approval-threshold`: 2 general partners

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Caller is not the contract owner |
| u101 | err-not-gp | Caller is not a general partner |
| u102 | err-already-gp | Address is already a general partner |
| u103 | err-invalid-threshold | Invalid approval threshold value |
| u104 | err-tx-not-found | Transaction ID does not exist |
| u105 | err-already-approved | GP has already approved this transaction |
| u106 | err-already-executed | Transaction has already been executed |
| u107 | err-insufficient-approvals | Not enough approvals to execute |
| u108 | err-tx-expired | Transaction has expired |
| u109 | err-insufficient-balance | Contract has insufficient balance |
| u110 | err-invalid-amount | Invalid amount (must be > 0) |
| u111 | err-gp-not-found | General partner not found |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0.0 or later
- [Node.js](https://nodejs.org/) v18 or later (for testing)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd PrivateEquity
```

2. Navigate to the contract directory:
```bash
cd PrivateEquity_contract
```

3. Install testing dependencies:
```bash
npm install
```

4. Verify the contract compiles:
```bash
clarinet check
```

## Usage Examples

### Adding General Partners

Only the contract owner can add general partners:

```clarity
;; Add a general partner
(contract-call? .PrivateEquity add-general-partner 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Setting Approval Threshold

Configure how many approvals are required:

```clarity
;; Set threshold to 3 approvals
(contract-call? .PrivateEquity set-approval-threshold u3)
```

### Depositing STX

Any user can deposit STX to the fund:

```clarity
;; Deposit 1000 STX (1,000,000,000 micro-STX)
(contract-call? .PrivateEquity deposit u1000000000)
```

### Submitting a Transaction

General partners can submit transaction proposals:

```clarity
;; Submit a transaction to send 100 STX to a recipient
(contract-call? .PrivateEquity submit-transaction
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  u100000000
  u"Investment distribution Q4 2024")
```

### Approving a Transaction

Each general partner approves the transaction:

```clarity
;; Approve transaction with ID 0
(contract-call? .PrivateEquity approve-transaction u0)
```

### Executing a Transaction

Once threshold is met, any GP can execute:

```clarity
;; Execute transaction with ID 0
(contract-call? .PrivateEquity execute-transaction u0)
```

### Revoking an Approval

GPs can revoke their approval before execution:

```clarity
;; Revoke approval for transaction 0
(contract-call? .PrivateEquity revoke-approval u0)
```

## Contract Functions Documentation

### Public Functions

#### Owner-Only Functions

**`add-general-partner`**
```clarity
(define-public (add-general-partner (new-gp principal)) (response bool uint))
```
Adds a new general partner to the fund. Only callable by the contract owner.

**`remove-general-partner`**
```clarity
(define-public (remove-general-partner (gp principal)) (response bool uint))
```
Removes a general partner. Ensures GP count remains above the approval threshold.

**`set-approval-threshold`**
```clarity
(define-public (set-approval-threshold (new-threshold uint)) (response bool uint))
```
Updates the number of approvals required for transaction execution. Must be between 1 and the total GP count.

#### General Partner Functions

**`submit-transaction`**
```clarity
(define-public (submit-transaction (recipient principal) (amount uint) (memo (string-utf8 256))) (response uint uint))
```
Creates a new transaction proposal. Returns the transaction ID.

**`approve-transaction`**
```clarity
(define-public (approve-transaction (tx-id uint)) (response bool uint))
```
Approves a pending transaction. Each GP can only approve once per transaction.

**`execute-transaction`**
```clarity
(define-public (execute-transaction (tx-id uint)) (response bool uint))
```
Executes a transaction that has met the approval threshold. Transfers STX to the recipient.

**`revoke-approval`**
```clarity
(define-public (revoke-approval (tx-id uint)) (response bool uint))
```
Revokes a previously given approval. Only possible before execution.

#### Public Functions

**`deposit`**
```clarity
(define-public (deposit (amount uint)) (response bool uint))
```
Deposits STX into the contract. Callable by anyone.

### Read-Only Functions

**`get-approval-threshold`**
```clarity
(define-read-only (get-approval-threshold) (response uint uint))
```
Returns the current approval threshold.

**`get-gp-count`**
```clarity
(define-read-only (get-gp-count) (response uint uint))
```
Returns the total number of general partners.

**`get-transaction-nonce`**
```clarity
(define-read-only (get-transaction-nonce) (response uint uint))
```
Returns the next transaction ID to be assigned.

**`check-is-gp`**
```clarity
(define-read-only (check-is-gp (address principal)) (response bool uint))
```
Checks if an address is a general partner.

**`get-transaction`**
```clarity
(define-read-only (get-transaction (tx-id uint)) (response (optional {...}) uint))
```
Returns transaction details including recipient, amount, memo, approvals count, execution status, creation time, and creator.

**`has-approved`**
```clarity
(define-read-only (has-approved (tx-id uint) (approver principal)) (response bool uint))
```
Checks if a specific GP has approved a transaction.

**`get-balance`**
```clarity
(define-read-only (get-balance) (response uint uint))
```
Returns the current STX balance of the contract.

## Testing

Run the test suite:

```bash
npm test
```

Run tests with coverage and cost analysis:

```bash
npm run test:report
```

Run tests in watch mode:

```bash
npm run test:watch
```

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Generate and review the deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the generated plan carefully, then apply:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Post-Deployment Steps

After deployment, the contract owner should:

1. Add initial general partners using `add-general-partner`
2. Set the appropriate approval threshold using `set-approval-threshold`
3. Verify GP count matches expectations using `get-gp-count`
4. Test the complete workflow on testnet before mainnet deployment

## Security Notes

### Access Control

- **Owner Privileges**: Only the contract owner can add/remove GPs and change the approval threshold
- **GP Privileges**: Only general partners can submit, approve, and execute transactions
- **Immutable Owner**: The contract owner is set at deployment and cannot be changed

### Best Practices

1. **Threshold Configuration**: Set the approval threshold to a value that balances security with operational efficiency (typically 2-3 for small teams, higher for larger groups)

2. **GP Management**: When removing a GP, ensure the remaining GP count is greater than the approval threshold to avoid locking the contract

3. **Transaction Review**: All general partners should review transaction details before approval, including recipient address, amount, and memo

4. **Balance Monitoring**: Regularly check contract balance to ensure sufficient funds for pending transactions

5. **Testing**: Thoroughly test all workflows on devnet/testnet before mainnet deployment

### Known Limitations

- Once a transaction is submitted, the amount is locked to that transaction ID
- No transaction expiration mechanism is currently implemented (though the structure includes a `created-at` field for future enhancement)
- Contract owner cannot be transferred or updated after deployment
- No pause mechanism for emergency situations

### Security Considerations

- **Double Approval Prevention**: The contract prevents GPs from approving the same transaction twice
- **Execution Protection**: Transactions cannot be executed multiple times or before reaching the threshold
- **Balance Validation**: While transfers will fail if insufficient balance, consider checking balance before execution
- **Memo Field**: The 256-character memo limit prevents abuse while allowing transaction documentation

## Transaction Lifecycle

1. **Submission**: A GP creates a transaction proposal with recipient, amount, and memo
2. **Approval**: GPs review and approve the transaction (threshold required)
3. **Execution**: Once threshold is met, any GP can execute the transaction
4. **Completion**: STX is transferred to the recipient, and the transaction is marked as executed

GPs can revoke their approval at any point before execution if they change their mind.

## License

ISC

## Contributing

Contributions are welcome. Please ensure all tests pass and follow Clarity best practices.

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Version History

- **1.0.0** - Initial release with core multi-sig functionality
