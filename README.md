# Personal Finance Copilot

A decentralized personal finance management system built on the Stacks blockchain using Clarity smart contracts. This project enables users to aggregate financial accounts, manage budgets, set goals, and automate financial actions in a trustless and transparent manner.

## Overview

Personal Finance Copilot provides a comprehensive suite of financial management tools through two core smart contracts that work together to deliver a complete personal finance solution on the blockchain.

## Features

### Account Aggregation & Data Management
- **Bank Account Synchronization**: Connect and sync multiple bank accounts securely
- **Transaction Categorization**: Automatically categorize transactions for better insights
- **Duplicate Detection & Merging**: Identify and merge duplicate transactions
- **Transaction History**: Maintain a complete, immutable record of financial activities

### Financial Planning & Automation
- **Goal Setting**: Define and track financial goals with milestone tracking
- **Smart Alerts**: Receive notifications for important financial events
- **Bill Autopay**: Automate recurring bill payments
- **Round-Up Savings**: Automatically round up transactions and save the difference
- **Budget Management**: Set and monitor spending limits by category

## Smart Contracts

### 1. data-hub
**Purpose**: Bank sync, categorization, duplicate merge

This contract handles all data aggregation and management functions:
- Stores transaction data with categorization
- Manages account connections and sync status
- Implements duplicate detection algorithms
- Provides data retrieval and filtering capabilities

### 2. plans-and-automation
**Purpose**: Goals, alerts, bill autopay, round-ups

This contract manages financial planning and automated actions:
- Creates and tracks financial goals with progress monitoring
- Configures alert rules for spending thresholds and account events
- Schedules and executes automatic bill payments
- Implements round-up savings logic
- Manages user preferences and automation settings

## Architecture

The system is designed with modularity and security in mind:
- **Isolated Contracts**: Each contract handles distinct functionality without cross-contract dependencies
- **User-Centric Design**: All data and settings are tied to user principals
- **Immutable Records**: Transaction history and goal tracking leverage blockchain immutability
- **Transparent Automation**: All automated actions are verifiable on-chain

## Use Cases

1. **Personal Budget Management**: Track spending across categories and stay within budget limits
2. **Savings Automation**: Set up automatic savings with round-ups and goal-based transfers
3. **Bill Management**: Never miss a payment with automated bill pay
4. **Financial Goal Tracking**: Set savings targets for vacations, purchases, or emergency funds
5. **Spending Insights**: Understand spending patterns through categorized transaction history

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test suite

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm (for testing utilities)
- Git for version control

### Installation

```bash
# Clone the repository
git clone https://github.com/officialsandrabullock302-spec/Personal-Finance-Copilot.git

# Navigate to project directory
cd Personal-Finance-Copilot

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Development

### Contract Structure
```
contracts/
├── data-hub.clar              # Data aggregation and management
└── plans-and-automation.clar  # Goals, alerts, and automation
```

### Testing
All contracts include comprehensive test coverage to ensure reliability and security.

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check
```

## Security Considerations

- **Access Control**: All functions validate caller identity
- **Data Privacy**: Sensitive financial data is encrypted or hashed
- **Authorization**: Users must explicitly authorize automated actions
- **Input Validation**: All user inputs are validated before processing

## Roadmap

- [ ] Integration with popular bank APIs
- [ ] Advanced analytics and spending insights
- [ ] Multi-signature support for shared accounts
- [ ] Investment tracking and portfolio management
- [ ] Tax reporting and export features

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Contact

For questions, issues, or suggestions, please open an issue on GitHub.

## Acknowledgments

Built with Clarity on the Stacks blockchain, enabling secure and transparent personal finance management for everyone.
