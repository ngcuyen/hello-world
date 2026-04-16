# Account Balance and Transactions

## Overview
Displays customer's primary account balance and recent transaction history, enabling customers to quickly view their financial status and recent activity.

## Use Cases
- UC-1: Customer views current account balance
- UC-2: Customer sees last 5 recent transactions
- UC-3: Customer navigates to full transaction history
- UC-4: Customer manually refreshes account information

## Business Rules
- BR-1: Show only primary account balance
- BR-2: Display most recent 5 transactions, sorted by date descending
- BR-3: Balance displayed must match latest system records
- BR-4: Transaction amount shows in account's primary currency
- BR-5: Refresh rate limited to once per 10 seconds
- BR-6: Transaction data cached for performance optimization

## Acceptance Criteria
- [ ] AC-1: Primary account balance displayed prominently
- [ ] AC-2: 5 most recent transactions shown with date, description, amount
- [ ] AC-3: Transaction amounts match bank's official records
- [ ] AC-4: Manual refresh button enabled after 10-second cooldown
- [ ] AC-5: Transactions sorted by most recent first
- [ ] AC-6: Navigation link to full transaction history works correctly
- [ ] AC-7: Balance updates within 30 seconds of actual transaction

## Dependencies
- Customer authentication — to retrieve personal account details
- Session management — to maintain user context

## Open Questions
- How to handle transactions from multiple currencies?
- Specific time zone for transaction timestamps?
