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
