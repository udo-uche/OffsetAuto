# OffsetAuto

A Stacks blockchain smart contract that automatically purchases carbon offsets based on user-defined environmental impact triggers. OffsetAuto enables individuals and organizations to automate their carbon neutrality efforts by setting thresholds that trigger automatic offset purchases when exceeded.

## Overview

OffsetAuto allows users to configure automated carbon offset purchases that execute when environmental impact reaches predefined thresholds. Users deposit funds into the contract, set their impact triggers, and the system automatically purchases offsets when conditions are met, ensuring continuous environmental responsibility without manual intervention.

## Features

- **Automated Trigger System**: Set carbon impact thresholds that automatically trigger offset purchases
- **Flexible Configuration**: Users can configure threshold amounts and auto-purchase quantities
- **Manual Purchases**: Option to manually purchase offsets in addition to automated purchases
- **Fund Management**: Secure deposit and withdrawal of STX tokens for offset purchases
- **Impact Tracking**: Record and track cumulative environmental impact over time
- **Purchase History**: Complete audit trail of all offset purchases with block height timestamps
- **Active/Inactive Triggers**: Enable or disable automation without losing configuration
- **Administrative Controls**: Contract owner can adjust pricing and pause operations
- **Transparent Pricing**: View current offset prices and calculate costs before purchasing

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Contract Name**: OffsetAuto
- **Version**: 1.0.0

### Contract Architecture

The contract utilizes four primary data structures:

1. **user-triggers**: Stores trigger configurations including thresholds, current impact, and purchase settings
2. **user-balances**: Tracks deposited STX for each user
3. **purchase-history**: Records all offset purchases with metadata
4. **user-purchase-count**: Maintains purchase ID counters per user

### Default Parameters

- **Offset Price**: 1,000,000 micro-STX per ton of CO2 (1 STX/ton)
- **Total Offsets Purchased**: Tracked globally across all users
- **Contract Status**: Active by default (can be paused by owner)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v14 or higher (optional, for testing)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd OffsetAuto
```

2. Navigate to the contract directory:
```bash
cd OffsetAuto_contract
```

3. Install dependencies:
```bash
clarinet integrate
```

4. Run tests:
```bash
clarinet test
```

5. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Setting Up Automated Offsets

1. **Configure Your Trigger**

Set a threshold of 10 tons CO2 and auto-purchase 5 tons when triggered:

```clarity
(contract-call? .OffsetAuto set-trigger u10 u5)
```

2. **Deposit Funds**

Deposit 10 STX to fund automatic purchases:

```clarity
(contract-call? .OffsetAuto deposit-funds u10000000)
```

3. **Record Environmental Impact**

Record 8 tons of CO2 impact:

```clarity
(contract-call? .OffsetAuto record-impact u8)
```

4. **Automatic Purchase Trigger**

When cumulative impact reaches 10 tons, the contract automatically:
- Purchases 5 tons of offsets
- Deducts cost from your balance
- Resets impact counter to 0
- Records the transaction in purchase history

### Manual Operations

**Manual Offset Purchase**:
```clarity
(contract-call? .OffsetAuto purchase-offsets u3)
```

**Check Your Balance**:
```clarity
(contract-call? .OffsetAuto get-user-balance tx-sender)
```

**View Trigger Configuration**:
```clarity
(contract-call? .OffsetAuto get-user-trigger tx-sender)
```

**Calculate Purchase Cost**:
```clarity
(contract-call? .OffsetAuto calculate-offset-cost u5)
```

**Deactivate Automation**:
```clarity
(contract-call? .OffsetAuto deactivate-trigger)
```

**Reactivate Automation**:
```clarity
(contract-call? .OffsetAuto activate-trigger)
```

**Withdraw Funds**:
```clarity
(contract-call? .OffsetAuto withdraw-funds u5000000)
```

### Query Functions

**View Purchase History**:
```clarity
(contract-call? .OffsetAuto get-purchase-history tx-sender u0)
```

**Get Total Purchase Count**:
```clarity
(contract-call? .OffsetAuto get-user-purchase-count tx-sender)
```

**Check Current Offset Price**:
```clarity
(contract-call? .OffsetAuto get-offset-price)
```

**View Total Offsets Purchased (All Users)**:
```clarity
(contract-call? .OffsetAuto get-total-offsets-purchased)
```

**Check Contract Status**:
```clarity
(contract-call? .OffsetAuto is-contract-paused)
```

## Contract Functions Documentation

### Public Functions

#### `set-trigger`
```clarity
(define-public (set-trigger (threshold-tons uint) (auto-purchase-amount uint)))
```
Initialize or update trigger configuration. Sets the CO2 threshold and auto-purchase amount.

**Parameters**:
- `threshold-tons`: CO2 impact threshold in tons that triggers auto-purchase
- `auto-purchase-amount`: Number of tons to automatically purchase when triggered

**Returns**: `(ok true)` on success

**Errors**:
- `err-invalid-amount (u103)`: If either parameter is 0

---

#### `deactivate-trigger`
```clarity
(define-public (deactivate-trigger))
```
Deactivate automatic purchases while preserving configuration.

**Returns**: `(ok true)` on success

**Errors**:
- `err-not-found (u101)`: If no trigger exists for user

---

#### `activate-trigger`
```clarity
(define-public (activate-trigger))
```
Reactivate automatic purchases using existing configuration.

**Returns**: `(ok true)` on success

**Errors**:
- `err-not-found (u101)`: If no trigger exists for user

---

#### `deposit-funds`
```clarity
(define-public (deposit-funds (amount uint)))
```
Deposit STX tokens to fund offset purchases.

**Parameters**:
- `amount`: Amount in micro-STX to deposit

**Returns**: `(ok true)` on success

**Errors**:
- `err-invalid-amount (u103)`: If amount is 0
- STX transfer errors

---

#### `withdraw-funds`
```clarity
(define-public (withdraw-funds (amount uint)))
```
Withdraw STX tokens from your balance.

**Parameters**:
- `amount`: Amount in micro-STX to withdraw

**Returns**: `(ok true)` on success

**Errors**:
- `err-invalid-amount (u103)`: If amount is 0
- `err-insufficient-balance (u102)`: If balance is insufficient
- STX transfer errors

---

#### `record-impact`
```clarity
(define-public (record-impact (impact-tons uint)))
```
Record environmental impact and automatically trigger purchase if threshold is met.

**Parameters**:
- `impact-tons`: CO2 impact in tons to add to current total

**Returns**: `(ok true)` on success

**Errors**:
- `err-not-found (u101)`: If no trigger exists
- `err-trigger-not-active (u104)`: If trigger is deactivated
- `err-insufficient-balance (u102)`: If auto-purchase triggered but balance insufficient
- `err-unauthorized (u106)`: If contract is paused

---

#### `purchase-offsets`
```clarity
(define-public (purchase-offsets (amount-tons uint)))
```
Manually purchase carbon offsets.

**Parameters**:
- `amount-tons`: Number of tons of CO2 offsets to purchase

**Returns**: `(ok purchase-id)` - ID of the purchase record

**Errors**:
- `err-invalid-amount (u103)`: If amount is 0
- `err-insufficient-balance (u102)`: If balance insufficient
- `err-unauthorized (u106)`: If contract is paused

---

#### `set-offset-price`
```clarity
(define-public (set-offset-price (new-price uint)))
```
**Admin only**: Update the price per ton of CO2 offsets.

**Parameters**:
- `new-price`: New price in micro-STX per ton

**Returns**: `(ok true)` on success

**Errors**:
- `err-owner-only (u100)`: If caller is not contract owner
- `err-invalid-amount (u103)`: If price is 0

---

#### `set-contract-paused`
```clarity
(define-public (set-contract-paused (paused bool)))
```
**Admin only**: Pause or unpause contract operations.

**Parameters**:
- `paused`: true to pause, false to unpause

**Returns**: `(ok true)` on success

**Errors**:
- `err-owner-only (u100)`: If caller is not contract owner

---

### Read-Only Functions

#### `get-user-trigger`
```clarity
(define-read-only (get-user-trigger (user principal)))
```
Retrieve user's trigger configuration.

**Returns**: Optional trigger configuration object or none

---

#### `get-user-balance`
```clarity
(define-read-only (get-user-balance (user principal)))
```
Get user's current balance in micro-STX.

**Returns**: `(ok balance)`

---

#### `get-purchase-history`
```clarity
(define-read-only (get-purchase-history (user principal) (purchase-id uint)))
```
Retrieve specific purchase record.

**Returns**: Optional purchase record or none

---

#### `get-user-purchase-count`
```clarity
(define-read-only (get-user-purchase-count (user principal)))
```
Get total number of purchases by user.

**Returns**: `(ok count)`

---

#### `get-offset-price`
```clarity
(define-read-only (get-offset-price))
```
Get current price per ton in micro-STX.

**Returns**: `(ok price)`

---

#### `get-total-offsets-purchased`
```clarity
(define-read-only (get-total-offsets-purchased))
```
Get total tons of offsets purchased by all users.

**Returns**: `(ok total)`

---

#### `is-contract-paused`
```clarity
(define-read-only (is-contract-paused))
```
Check if contract is currently paused.

**Returns**: `(ok bool)`

---

#### `calculate-offset-cost`
```clarity
(define-read-only (calculate-offset-cost (amount-tons uint)))
```
Calculate cost for specified amount of offsets.

**Parameters**:
- `amount-tons`: Number of tons

**Returns**: `(ok cost)` in micro-STX

---

## Deployment Guide

### Testnet Deployment

1. Configure testnet settings in `OffsetAuto_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `OffsetAuto_contract/settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

5. Verify contract on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment

1. **Set Initial Price**: If default price (1 STX/ton) needs adjustment:
```clarity
(contract-call? .OffsetAuto set-offset-price u<new-price>)
```

2. **Test Basic Flow**:
   - Create test trigger
   - Deposit small amount
   - Test manual purchase
   - Test impact recording

3. **Monitor Contract**: Track total offsets purchased and user activity

## Security Notes

### Access Control

- **Contract Owner**: Only the deploying address can:
  - Modify offset pricing
  - Pause/unpause contract operations

- **User Permissions**: Each user can only:
  - Modify their own trigger configuration
  - Withdraw their own funds
  - View their own purchase history

### Safety Mechanisms

1. **Balance Checks**: All purchases verify sufficient balance before execution
2. **Amount Validation**: Prevents zero or invalid amounts in all operations
3. **Pause Functionality**: Owner can halt purchases in emergency situations
4. **STX Transfer Security**: Uses Clarity's built-in `stx-transfer?` with proper error handling

### Best Practices

- **Fund Management**: Only deposit what you intend to spend on offsets
- **Trigger Configuration**: Set realistic thresholds based on expected impact patterns
- **Regular Monitoring**: Check balance and purchase history periodically
- **Price Awareness**: Monitor offset price changes (if owner adjusts pricing)
- **Withdrawal Strategy**: Withdraw unused funds if no longer using automation

### Known Limitations

1. **Price Centralization**: Offset price is set by contract owner, not market-determined
2. **No Refunds**: Purchases are final and cannot be reversed
3. **Impact Reporting**: System relies on honest self-reporting of environmental impact
4. **No External Oracle**: Contract does not verify actual offset delivery or retirement
5. **Single Token**: Only supports STX for payments (no other tokens)

### Audit Status

This contract has not been formally audited. Users should:
- Review the code thoroughly before depositing significant funds
- Start with small amounts to test functionality
- Understand the automated purchase mechanism before enabling triggers
- Be aware this is a demonstration contract for carbon offset automation concepts

## License

This project is open source. Please check the repository for specific license terms.

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## Support

For issues, questions, or contributions:
- Open an issue on the project repository
- Review existing documentation and code comments
- Check Clarity language documentation for syntax questions

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. This project demonstrates automated environmental responsibility mechanisms using blockchain technology.
