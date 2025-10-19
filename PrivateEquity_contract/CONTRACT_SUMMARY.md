# PrivateEquity Multi-Signature Wallet Contract

## Overview
A multi-signature wallet smart contract for Private Equity funds that requires multiple general partner approvals before executing transactions.

## Key Features

### 1. **General Partner Management**
- Contract owner can add/remove general partners (GPs)
- Tracks total number of GPs
- Only the contract deployer has admin privileges

### 2. **Configurable Approval Threshold**
- Default: 2 approvals required
- Owner can update threshold (must be ≤ total GP count)
- Ensures minimum security level

### 3. **Transaction Workflow**
1. **Submit**: Any GP can propose a transaction (recipient, amount, memo)
2. **Approve**: GPs review and approve transactions
3. **Execute**: Once threshold is met, any GP can execute the transaction
4. **Revoke**: GPs can revoke approval before execution

### 4. **Deposit Management**
- Anyone can deposit STX to the contract
- Contract holds funds securely
- Funds can only be withdrawn via approved transactions

## Public Functions

### Administrative Functions
- `add-general-partner(principal)` - Add a new GP (owner only)
- `remove-general-partner(principal)` - Remove a GP (owner only)
- `set-approval-threshold(uint)` - Update required approvals (owner only)

### Transaction Functions
- `deposit(amount)` - Deposit STX to the wallet
- `submit-transaction(recipient, amount, memo)` - Propose a transaction (GP only)
- `approve-transaction(tx-id)` - Approve a pending transaction (GP only)
- `execute-transaction(tx-id)` - Execute an approved transaction (GP only)
- `revoke-approval(tx-id)` - Revoke your approval (GP only)

### Read-Only Functions
- `get-approval-threshold()` - Get current threshold
- `get-gp-count()` - Get number of GPs
- `get-transaction-nonce()` - Get next transaction ID
- `check-is-gp(address)` - Check if address is a GP
- `get-transaction(tx-id)` - Get transaction details
- `has-approved(tx-id, approver)` - Check if GP approved a transaction
- `get-balance()` - Get contract STX balance

## Error Codes
- `u100` - Only owner can perform this action
- `u101` - Caller is not a general partner
- `u102` - Address is already a general partner
- `u103` - Invalid approval threshold
- `u104` - Transaction not found
- `u105` - Already approved (or not approved for revoke)
- `u106` - Transaction already executed
- `u107` - Insufficient approvals to execute
- `u108` - Transaction expired
- `u109` - Insufficient balance
- `u110` - Invalid amount (must be > 0)
- `u111` - General partner not found

## Security Features
- Only GPs can submit/approve/execute transactions
- Double-approval prevention (can't approve twice)
- Execution protection (can't execute without threshold)
- Immutable execution (can't modify after execution)
- Owner-only administrative functions
- GP removal requires maintaining threshold

## Usage Example

```clarity
;; 1. Owner adds general partners
(contract-call? .PrivateEquity add-general-partner 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
(contract-call? .PrivateEquity add-general-partner 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)

;; 2. Set approval threshold
(contract-call? .PrivateEquity set-approval-threshold u2)

;; 3. Deposit funds
(contract-call? .PrivateEquity deposit u1000000)

;; 4. GP1 submits transaction
(contract-call? .PrivateEquity submit-transaction 'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC u500000 u"Investment in StartupX")
;; Returns: (ok u0) - transaction ID 0

;; 5. GP2 approves transaction
(contract-call? .PrivateEquity approve-transaction u0)

;; 6. Any GP executes (threshold met)
(contract-call? .PrivateEquity execute-transaction u0)
```

## Compilation Status
✅ Contract compiles successfully with Clarinet
⚠️ 2 warnings (expected - unchecked user input for recipient/memo)

## Version
1.0.0 - Initial release
