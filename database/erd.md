# Entity Relationship Diagram

```mermaid
erDiagram
    customers ||--o{ accounts : "has"
    customers ||--o{ sessions : "creates"
    customers ||--o{ audits : "generates"
    customers ||--o{ actions : "performs"
    accounts ||--o{ account_transactions : "has"
    sessions ||--o{ session_attempts : "tracks"
    actions ||--o{ action_logs : "logs"
    customers ||--o{ customer_preferences : "configures"
```

## Table Summary

| Table | Feature | Description |
|-------|---------|-------------|
| customers | customer | Customer profile and personal details |
| accounts | account | Customer bank account information |
| account_transactions | account | Transaction records for accounts |
| sessions | session | User authentication and session tracking |
| session_attempts | session | Login and logout attempt records |
| audits | audit | System and user interaction logging |
| actions | action | User actions and interactions |
| action_logs | action | Detailed logs for user actions |
| customer_preferences | customer | Customer-specific preference settings |
