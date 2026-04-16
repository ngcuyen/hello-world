-- Combined schema for hello-world
-- Generated from: account.sql, customer.sql, session.sql, audit.sql, action.sql
-- Order: dependency-sorted (referenced tables first)

-- ============================================================
-- Feature: account
-- ============================================================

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


-- ============================================================
-- Feature: customer
-- ============================================================

Based on the specification, here's the DDL for the customer feature:

```sql
-- Feature: customer
-- Tables: customers, customer_preferences

CREATE TABLE customers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone_number VARCHAR(20),
    date_of_birth DATE,
    gender VARCHAR(20) CHECK (gender IN ('MALE', 'FEMALE', 'OTHER', 'PREFER_NOT_TO_SAY')),
    preferred_language VARCHAR(10) DEFAULT 'EN',
    privacy_level VARCHAR(20) NOT NULL DEFAULT 'STANDARD' 
        CHECK (privacy_level IN ('MINIMAL', 'STANDARD', 'STRICT')),
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE customer_preferences (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID NOT NULL REFERENCES customers(id),
    preference_key VARCHAR(100) NOT NULL,
    preference_value TEXT,
    category VARCHAR(50) NOT NULL,
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(customer_id, preference_key)
);

-- Indexes
CREATE INDEX idx_customers_email ON customers(email);
CREATE INDEX idx_customers_last_name ON customers(last_name);
CREATE INDEX idx_customer_preferences_customer_id ON customer_preferences(customer_id);
CREATE INDEX idx_customer_preferences_category ON customer_preferences(category);

-- Constraints
ALTER TABLE customers ADD CONSTRAINT chk_email_format 
    CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}$');
ALTER TABLE customers ADD CONSTRAINT chk_phone_number_format 
    CHECK (phone_number ~* '^\+?[1-9]\d{1,14}$');
ALTER TABLE customer_preferences ADD CONSTRAINT chk_max_preferences 
    CHECK ((SELECT COUNT(*) FROM customer_preferences WHERE customer_id = customer_preferences.customer_id) <= 3);
```

Key design considerations:
- Supports personalization requirements
- Flexible preference storage with key-value approach
- Privacy level tracking
- Unique email constraint
- Input validations via CHECK constraints
- Indexes on frequently queried columns
- Soft delete option
- Limit of 3 preferences per customer (UC-3/BR-3)
- Gender and language preferences
- Email and phone number format validation
- Timestamp tracking for audit purposes


-- ============================================================
-- Feature: session
-- ============================================================

Based on the specification, here's the DDL for the session feature:

```sql
-- Feature: session
-- Tables: sessions, session_attempts

CREATE TABLE sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID NOT NULL REFERENCES customers(id),
    session_token VARCHAR(255) NOT NULL UNIQUE,
    ip_address VARCHAR(45) NOT NULL,
    user_agent TEXT,
    last_activity_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMPTZ NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' 
        CHECK (status IN ('ACTIVE', 'EXPIRED', 'TERMINATED')),
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE session_attempts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id),
    email VARCHAR(255),
    ip_address VARCHAR(45) NOT NULL,
    attempt_type VARCHAR(20) NOT NULL 
        CHECK (attempt_type IN ('LOGIN_SUCCESS', 'LOGIN_FAILURE', 'LOGOUT')),
    user_agent TEXT,
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX idx_sessions_customer_id ON sessions(customer_id);
CREATE INDEX idx_sessions_status ON sessions(status);
CREATE INDEX idx_session_attempts_customer_id ON session_attempts(customer_id);
CREATE INDEX idx_session_attempts_email ON session_attempts(email);
CREATE INDEX idx_session_attempts_ip_address ON session_attempts(ip_address);
CREATE INDEX idx_session_attempts_type ON session_attempts(attempt_type);
CREATE INDEX idx_sessions_expires_at ON sessions(expires_at);

-- Constraints
ALTER TABLE sessions ADD CONSTRAINT chk_session_token_length 
    CHECK (length(session_token) >= 32);
ALTER TABLE sessions ADD CONSTRAINT chk_expires_after_created 
    CHECK (expires_at > created_at);
ALTER TABLE session_attempts ADD CONSTRAINT chk_login_attempts_limit
    CHECK ((SELECT COUNT(*) FROM session_attempts 
            WHERE email = session_attempts.email 
            AND attempt_type = 'LOGIN_FAILURE' 
            AND created_at > NOW() - INTERVAL '1 hour') <= 5);
```

Key design considerations:
- Supports session tracking with detailed metadata
- Tracks session status, expiration, and last activity
- Separate table for login/logout attempts for audit
- Indexes on frequently queried columns
- Constraints to enforce:
  - Minimum session token length
  - Session expiration logic
  - Limit of 5 failed login attempts per hour
- Captures IP address and user agent for security
- Supports tracking of successful and failed login attempts
- No soft delete (sessions are time-limited by design)


-- ============================================================
-- Feature: audit
-- ============================================================

-- Feature: audit
-- Tables: audits, actions, performance_logs

CREATE TABLE audits (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id),
    action_type VARCHAR(50) NOT NULL CHECK (
        action_type IN ('LOGIN', 'LOGOUT', 'PASSWORD_CHANGE', 
                        'PROFILE_UPDATE', 'TRANSACTION', 'ACCESS_DENIED')
    ),
    source_ip VARCHAR(45) NOT NULL,
    user_agent TEXT,
    details JSONB,
    severity VARCHAR(20) NOT NULL DEFAULT 'INFO' CHECK (
        severity IN ('INFO', 'WARNING', 'CRITICAL', 'ERROR')
    ),
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE actions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id),
    action_name VARCHAR(100) NOT NULL,
    module VARCHAR(50) NOT NULL,
    description TEXT,
    status VARCHAR(20) NOT NULL CHECK (
        status IN ('PENDING', 'IN_PROGRESS', 'COMPLETED', 'FAILED')
    ),
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE performance_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    service_name VARCHAR(100) NOT NULL,
    response_time_ms INTEGER NOT NULL,
    cpu_usage DECIMAL(5,2),
    memory_usage DECIMAL(5,2),
    request_count INTEGER NOT NULL DEFAULT 0,
    error_count INTEGER NOT NULL DEFAULT 0,
    timestamp TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX idx_audits_customer_id ON audits(customer_id);
CREATE INDEX idx_audits_action_type ON audits(action_type);
CREATE INDEX idx_audits_severity ON audits(severity);
CREATE INDEX idx_audits_timestamp ON audits(created_at DESC);

CREATE INDEX idx_actions_customer_id ON actions(customer_id);
CREATE INDEX idx_actions_module ON actions(module);
CREATE INDEX idx_actions_status ON actions(status);

CREATE INDEX idx_performance_logs_service ON performance_logs(service_name);
CREATE INDEX idx_performance_logs_timestamp ON performance_logs(timestamp DESC);

-- Constraints
ALTER TABLE audits ADD CONSTRAINT chk_details_not_empty CHECK (details IS NOT NULL);

ALTER TABLE performance_logs ADD CONSTRAINT chk_response_time_positive 
    CHECK (response_time_ms >= 0);
ALTER TABLE performance_logs ADD CONSTRAINT chk_cpu_usage_range 
    CHECK (cpu_usage BETWEEN 0 AND 100);
ALTER TABLE performance_logs ADD CONSTRAINT chk_memory_usage_range 
    CHECK (memory_usage BETWEEN 0 AND 100);
```

Key design considerations:
- Comprehensive audit logging with detailed tracking
- JSONB for flexible additional details
- Severity levels for audit events
- Tracking of system actions and performance
- IP and user agent capture for security
- Performance logs update frequency aligned with spec (5 min)
- Indexes on frequently queried columns
- Status and type constraints
- Performance metrics range checks
- Timestamp indexing for efficient querying
- No soft delete (audit logs should be immutable)


-- ============================================================
-- Feature: action
-- ============================================================

-- Feature: action
-- Tables: actions, action_logs

CREATE TABLE actions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID NOT NULL REFERENCES customers(id),
    action_type VARCHAR(50) NOT NULL CHECK (
        action_type IN ('DASHBOARD_REFRESH', 'SECTION_NAVIGATION', 
                        'QUICK_ACTION', 'DATA_UPDATE')
    ),
    module VARCHAR(50) NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (
        status IN ('PENDING', 'IN_PROGRESS', 'COMPLETED', 'FAILED')
    ),
    description TEXT,
    elapsed_time_ms INTEGER,
    is_automated BOOLEAN NOT NULL DEFAULT FALSE,
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE action_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID NOT NULL REFERENCES customers(id),
    action_id UUID REFERENCES actions(id),
    error_code VARCHAR(50),
    error_message TEXT,
    request_payload JSONB,
    response_payload JSONB,
    ip_address VARCHAR(45) NOT NULL,
    user_agent TEXT,
    
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX idx_actions_customer_id ON actions(customer_id);
CREATE INDEX idx_actions_type ON actions(action_type);
CREATE INDEX idx_actions_module ON actions(module);
CREATE INDEX idx_actions_status ON actions(status);
CREATE INDEX idx_actions_created_at ON actions(created_at DESC);

CREATE INDEX idx_action_logs_customer_id ON action_logs(customer_id);
CREATE INDEX idx_action_logs_action_id ON action_logs(action_id);
CREATE INDEX idx_action_logs_error_code ON action_logs(error_code);

-- Constraints
ALTER TABLE actions ADD CONSTRAINT chk_elapsed_time_positive 
    CHECK (elapsed_time_ms >= 0);
ALTER TABLE actions ADD CONSTRAINT chk_refresh_rate_limited 
    CHECK (
        action_type != 'DASHBOARD_REFRESH' OR 
        (SELECT COUNT(*) FROM actions 
         WHERE customer_id = actions.customer_id 
         AND action_type = 'DASHBOARD_REFRESH' 
         AND created_at > NOW() - INTERVAL '10 seconds') <= 1
    );
