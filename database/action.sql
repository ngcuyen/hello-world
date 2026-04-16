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
