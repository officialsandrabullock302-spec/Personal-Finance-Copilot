# Smart Contracts for Personal Finance Management

## Overview

This pull request introduces two comprehensive smart contracts that form the foundation of the Personal Finance Copilot system on the Stacks blockchain.

## Contracts Added

### 1. data-hub.clar (340 lines)

Manages all financial data aggregation and transaction processing.

**Key Features:**
- **Bank Account Management**: Add, sync, and manage multiple bank accounts
- **Transaction Recording**: Store transactions with automatic categorization
- **Duplicate Detection**: Hash-based duplicate transaction prevention
- **Category Management**: User-defined spending categories with limits
- **Balance Tracking**: Real-time account balance updates
- **Sync Status**: Track synchronization history and errors

**Public Functions:**
- `add-bank-account` - Register new bank accounts
- `add-transaction` - Record financial transactions
- `update-transaction-category` - Recategorize transactions
- `mark-duplicate` - Flag duplicate transactions
- `sync-account` - Update account sync status
- `setup-category` - Configure spending categories
- `deactivate-account` - Disable bank accounts

**Data Structures:**
- Bank accounts with balance and sync tracking
- Transactions with categorization and timestamps
- Category limits and spending totals
- Hash-based duplicate detection
- Sync status with error logging

### 2. plans-and-automation.clar (484 lines)

Handles financial planning, goals, alerts, and automated actions.

**Key Features:**
- **Goal Management**: Create and track savings goals with progress monitoring
- **Alert System**: Configurable alerts for spending limits and account events
- **Bill Autopay**: Schedule automatic recurring bill payments
- **Round-up Savings**: Automatically save transaction round-ups
- **Goal Contributions**: Track contributions with optional round-up linking
- **Payment History**: Maintain bill payment records

**Public Functions:**
- `create-goal` - Set up financial goals with targets and deadlines
- `contribute-to-goal` - Add funds to goals
- `create-alert` - Configure spending and balance alerts
- `toggle-alert` - Enable/disable alerts
- `setup-bill` - Schedule recurring bill payments
- `process-bill-payment` - Execute scheduled payments
- `enable-roundup` - Activate round-up savings
- `process-roundup` - Calculate and save round-ups
- `pause-goal` / `resume-goal` - Manage goal status
- `cancel-bill` - Stop automatic bill payments

**Data Structures:**
- Financial goals with status tracking
- Alert configurations with threshold management
- Bill schedules with frequency settings
- Round-up settings with goal linking
- Contribution and payment history

## Technical Details

**Language**: Clarity  
**Lines of Code**: 824 (combined)  
**Test Coverage**: Unit test scaffolds included  
**Validation**: All contracts pass `clarinet check` ✓

## Design Principles

1. **User-Centric**: All data structures keyed by user principal
2. **No Cross-Contract Dependencies**: Contracts operate independently
3. **Input Validation**: Comprehensive validation on all user inputs
4. **Error Handling**: Descriptive error codes for all failure cases
5. **Immutable Records**: Transaction history preserved on-chain
6. **Flexible Automation**: User-controlled automation settings

## Security Considerations

- Principal-based access control on all functions
- Amount and category validation
- Duplicate transaction prevention
- Safe balance update logic with overflow protection
- Status checks before state modifications

## Use Cases Enabled

1. Track spending across multiple bank accounts
2. Set and achieve savings goals
3. Automate bill payments
4. Save automatically with round-ups
5. Monitor budgets with category limits
6. Receive alerts for financial events
7. View complete transaction history

## Testing

Both contracts include TypeScript test scaffolds in the `tests/` directory for comprehensive unit testing.

```bash
clarinet check  # ✓ Passes
npm test        # Run full test suite
```

## Next Steps

- Implement comprehensive test suites
- Add integration tests
- Develop frontend interface
- Document API endpoints
- Add deployment scripts

## Impact

This implementation provides a complete decentralized personal finance management system, enabling users to manage their finances transparently and securely on the blockchain without intermediaries.
