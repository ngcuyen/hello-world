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
