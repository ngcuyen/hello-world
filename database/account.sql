Here's the DDL for the account feature based on the provided specification:

```sql
-- Feature: account
-- Tables: accounts, account_transactions

CREATE TABLE accounts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID NOT NULL REFERENCES customers(id),
    account_number VARCHAR(50) NOT NULL UNIQUE,
    balance DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    account_type VARCHAR(20) NOT NULL CHECK (account_type IN ('CHECKING', 'SAVINGS', 'PRIMARY')),
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'FROZEN', 'CLOSED')),
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE account_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id UUID NOT NULL REFERENCES accounts(id),
    customer_id UUID NOT NULL REFERENCES customers(id),
    transaction_type VARCHAR(30) NOT NULL CHECK (
        transaction_type IN ('DEPOSIT', 'WITHDRAWAL', 'TRANSFER', 'PAYMENT', 'FEE')
    ),
    amount DECIMAL(15,2) NOT NULL,
    description VARCHAR(255) NOT NULL,
    transaction_date TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX idx_accounts_customer_id ON accounts(customer_id);
CREATE INDEX idx_accounts_account_number ON accounts(account_number);
CREATE INDEX idx_account_transactions_account_id ON account_transactions(account_id);
CREATE INDEX idx_account_transactions_customer_id ON account_transactions(customer_id);
CREATE INDEX idx_account_transactions_date ON account_transactions(transaction_date DESC);

-- Constraints
ALTER TABLE accounts ADD CONSTRAINT chk_balance_non_negative CHECK (balance >= 0.00);
ALTER TABLE account_transactions ADD CONSTRAINT chk_transaction_amount_non_zero CHECK (amount != 0.00);
```

Key design considerations:
- Supports primary account with multiple fields for status and type
- Tracks account balance at account level
- Detailed transaction tracking with type, description
- Indexes on commonly queried columns
- Constraints to enforce business rules
- Supports multiple currencies
- Timestamp with time zone for precise transaction recording
- Soft delete option for accounts
- UUIDs as primary keys with automatic generation
