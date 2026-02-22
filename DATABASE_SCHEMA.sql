-- OMTAE Services - Database Schema
-- PostgreSQL 14+
-- Autonomous Growth Operator System

-- ============================================================================
-- CORE ENTITIES
-- ============================================================================

-- Prospects: Potential clients discovered by the system
CREATE TABLE prospects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_name VARCHAR(255) NOT NULL,
    website_url VARCHAR(500),
    industry VARCHAR(100),
    location_city VARCHAR(100),
    location_state VARCHAR(50),
    location_country VARCHAR(50) DEFAULT 'US',
    
    -- Contact information
    primary_contact_name VARCHAR(255),
    primary_contact_email VARCHAR(255),
    primary_contact_phone VARCHAR(50),
    linkedin_url VARCHAR(500),
    
    -- Discovery metadata
    discovered_at TIMESTAMP NOT NULL DEFAULT NOW(),
    discovered_by VARCHAR(100), -- agent_id or source
    discovery_source VARCHAR(100), -- 'google_maps', 'directory', 'scraper', etc.
    
    -- Qualification
    icp_score DECIMAL(3,2), -- 0.00 to 1.00
    qualification_status VARCHAR(50), -- 'unqualified', 'qualified', 'sales_ready', 'disqualified'
    qualification_reason TEXT,
    qualified_at TIMESTAMP,
    
    -- Engagement status
    engagement_status VARCHAR(50) DEFAULT 'new', -- 'new', 'contacted', 'engaged', 'converted', 'lost', 'opted_out'
    last_contacted_at TIMESTAMP,
    last_response_at TIMESTAMP,
    
    -- Flags
    is_opted_out BOOLEAN DEFAULT FALSE,
    opted_out_at TIMESTAMP,
    is_blacklisted BOOLEAN DEFAULT FALSE,
    blacklist_reason TEXT,
    
    -- Metadata
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    -- Indexes
    CONSTRAINT unique_website UNIQUE(website_url)
);

CREATE INDEX idx_prospects_engagement_status ON prospects(engagement_status);
CREATE INDEX idx_prospects_qualification_status ON prospects(qualification_status);
CREATE INDEX idx_prospects_icp_score ON prospects(icp_score DESC);
CREATE INDEX idx_prospects_discovered_at ON prospects(discovered_at DESC);
CREATE INDEX idx_prospects_opted_out ON prospects(is_opted_out) WHERE is_opted_out = TRUE;

-- ============================================================================

-- Audits: SEO audits performed on prospect websites
CREATE TABLE audits (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    prospect_id UUID NOT NULL REFERENCES prospects(id) ON DELETE CASCADE,
    
    -- Audit metadata
    audit_type VARCHAR(50) DEFAULT 'full', -- 'full', 'quick', 'technical', 'content'
    status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'in_progress', 'completed', 'failed'
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    
    -- Scores (0-100)
    overall_score INTEGER,
    technical_score INTEGER,
    content_score INTEGER,
    backlink_score INTEGER,
    local_seo_score INTEGER,
    
    -- Technical findings
    page_speed_mobile INTEGER, -- Lighthouse score
    page_speed_desktop INTEGER,
    mobile_friendly BOOLEAN,
    https_enabled BOOLEAN,
    sitemap_exists BOOLEAN,
    robots_txt_exists BOOLEAN,
    
    -- Content findings
    total_pages INTEGER,
    indexed_pages INTEGER,
    blog_posts_count INTEGER,
    avg_content_length INTEGER,
    duplicate_content_issues INTEGER,
    
    -- Backlink findings
    total_backlinks INTEGER,
    referring_domains INTEGER,
    domain_rating INTEGER, -- Ahrefs DR
    
    -- Keyword findings
    ranking_keywords_count INTEGER,
    top_10_keywords_count INTEGER,
    organic_traffic_estimate INTEGER,
    
    -- Competitor analysis
    competitor_count INTEGER,
    avg_competitor_dr INTEGER,
    competitive_gap_score INTEGER,
    
    -- Opportunities
    quick_wins JSONB, -- Array of quick win recommendations
    priority_issues JSONB, -- Array of critical issues
    keyword_opportunities JSONB, -- Array of keyword targets
    
    -- Report
    report_url VARCHAR(500), -- S3 URL to PDF report
    report_generated_at TIMESTAMP,
    
    -- Quality control
    confidence_score DECIMAL(3,2), -- AI confidence in audit accuracy
    human_reviewed BOOLEAN DEFAULT FALSE,
    human_reviewer_id VARCHAR(100),
    human_review_notes TEXT,
    reviewed_at TIMESTAMP,
    
    -- Metadata
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_audits_prospect_id ON audits(prospect_id);
CREATE INDEX idx_audits_status ON audits(status);
CREATE INDEX idx_audits_completed_at ON audits(completed_at DESC);
CREATE INDEX idx_audits_confidence_score ON audits(confidence_score);

-- ============================================================================

-- Outreach: Communication attempts with prospects
CREATE TABLE outreach (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    prospect_id UUID NOT NULL REFERENCES prospects(id) ON DELETE CASCADE,
    
    -- Outreach details
    channel VARCHAR(50) NOT NULL, -- 'email', 'linkedin', 'sms', 'phone'
    message_type VARCHAR(50), -- 'initial', 'followup_1', 'followup_2', 'audit_delivery', etc.
    subject VARCHAR(500),
    message_body TEXT,
    
    -- Personalization
    personalization_data JSONB, -- Variables used in message
    template_id VARCHAR(100),
    
    -- Status
    status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'approved', 'sent', 'delivered', 'opened', 'clicked', 'replied', 'bounced', 'failed'
    sent_at TIMESTAMP,
    delivered_at TIMESTAMP,
    opened_at TIMESTAMP,
    clicked_at TIMESTAMP,
    replied_at TIMESTAMP,
    
    -- Response
    response_text TEXT,
    response_sentiment VARCHAR(50), -- 'positive', 'neutral', 'negative', 'opt_out'
    response_intent VARCHAR(50), -- 'interested', 'not_interested', 'more_info', 'book_call', etc.
    
    -- Approval (for bulk sends)
    requires_approval BOOLEAN DEFAULT FALSE,
    approved_by VARCHAR(100),
    approved_at TIMESTAMP,
    
    -- Metadata
    sent_by VARCHAR(100), -- agent_id
    campaign_id VARCHAR(100),
    sequence_step INTEGER,
    
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_outreach_prospect_id ON outreach(prospect_id);
CREATE INDEX idx_outreach_status ON outreach(status);
CREATE INDEX idx_outreach_channel ON outreach(channel);
CREATE INDEX idx_outreach_sent_at ON outreach(sent_at DESC);
CREATE INDEX idx_outreach_requires_approval ON outreach(requires_approval) WHERE requires_approval = TRUE;

-- ============================================================================

-- Clients: Converted prospects who are paying customers
CREATE TABLE clients (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    prospect_id UUID REFERENCES prospects(id),
    
    -- Business info
    business_name VARCHAR(255) NOT NULL,
    website_url VARCHAR(500),
    industry VARCHAR(100),
    
    -- Contact
    primary_contact_name VARCHAR(255),
    primary_contact_email VARCHAR(255) NOT NULL,
    primary_contact_phone VARCHAR(50),
    
    -- Service details
    service_tier VARCHAR(50) NOT NULL, -- 'starter_audit', 'growth_ops', 'performance_ops'
    monthly_fee DECIMAL(10,2),
    performance_bonus_rate DECIMAL(5,2), -- Percentage for performance tier
    
    -- Contract
    contract_start_date DATE NOT NULL,
    contract_end_date DATE,
    billing_cycle VARCHAR(50) DEFAULT 'monthly', -- 'monthly', 'quarterly', 'annual'
    payment_method VARCHAR(50),
    
    -- Status
    status VARCHAR(50) DEFAULT 'active', -- 'active', 'paused', 'churned', 'cancelled'
    onboarding_status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'in_progress', 'completed'
    onboarding_completed_at TIMESTAMP,
    
    -- Access credentials (encrypted)
    website_admin_credentials_encrypted TEXT,
    analytics_access_encrypted TEXT,
    gmb_access_encrypted TEXT,
    
    -- Performance baseline
    baseline_organic_traffic INTEGER,
    baseline_ranking_keywords INTEGER,
    baseline_domain_rating INTEGER,
    baseline_monthly_leads INTEGER,
    baseline_recorded_at TIMESTAMP,
    
    -- Satisfaction
    nps_score INTEGER, -- Net Promoter Score
    csat_score INTEGER, -- Customer Satisfaction Score
    last_survey_at TIMESTAMP,
    
    -- Metadata
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    churned_at TIMESTAMP,
    churn_reason TEXT
);

CREATE INDEX idx_clients_status ON clients(status);
CREATE INDEX idx_clients_service_tier ON clients(service_tier);
CREATE INDEX idx_clients_contract_start_date ON clients(contract_start_date DESC);

-- ============================================================================

-- Tasks: Work items for client delivery
CREATE TABLE tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id UUID NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
    
    -- Task details
    task_type VARCHAR(100) NOT NULL, -- 'technical_seo', 'content_creation', 'link_building', 'local_seo', etc.
    title VARCHAR(500) NOT NULL,
    description TEXT,
    priority VARCHAR(50) DEFAULT 'medium', -- 'low', 'medium', 'high', 'urgent'
    
    -- Assignment
    assigned_to VARCHAR(100), -- agent_id or human_id
    assigned_at TIMESTAMP,
    
    -- Status
    status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'in_progress', 'review', 'completed', 'blocked', 'cancelled'
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    
    -- Deliverables
    deliverable_url VARCHAR(500), -- Link to completed work
    deliverable_type VARCHAR(50), -- 'blog_post', 'technical_fix', 'backlink', etc.
    
    -- Quality control
    requires_review BOOLEAN DEFAULT FALSE,
    reviewed_by VARCHAR(100),
    review_status VARCHAR(50), -- 'approved', 'rejected', 'needs_revision'
    review_notes TEXT,
    reviewed_at TIMESTAMP,
    
    -- Scheduling
    due_date DATE,
    estimated_hours DECIMAL(5,2),
    actual_hours DECIMAL(5,2),
    
    -- Metadata
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_tasks_client_id ON tasks(client_id);
CREATE INDEX idx_tasks_status ON tasks(status);
CREATE INDEX idx_tasks_assigned_to ON tasks(assigned_to);
CREATE INDEX idx_tasks_due_date ON tasks(due_date);
CREATE INDEX idx_tasks_requires_review ON tasks(requires_review) WHERE requires_review = TRUE;

-- ============================================================================

-- Performance Metrics: Track client SEO performance over time
CREATE TABLE performance_metrics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id UUID NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
    
    -- Reporting period
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    
    -- Traffic metrics
    organic_sessions INTEGER,
    organic_users INTEGER,
    organic_pageviews INTEGER,
    avg_session_duration INTEGER, -- seconds
    bounce_rate DECIMAL(5,2),
    
    -- Ranking metrics
    total_ranking_keywords INTEGER,
    top_3_keywords INTEGER,
    top_10_keywords INTEGER,
    top_50_keywords INTEGER,
    avg_ranking_position DECIMAL(5,2),
    
    -- Backlink metrics
    total_backlinks INTEGER,
    new_backlinks INTEGER,
    lost_backlinks INTEGER,
    referring_domains INTEGER,
    domain_rating INTEGER,
    
    -- Local SEO metrics (if applicable)
    gmb_views INTEGER,
    gmb_clicks INTEGER,
    gmb_calls INTEGER,
    gmb_direction_requests INTEGER,
    
    -- Conversion metrics
    goal_completions INTEGER,
    leads_generated INTEGER,
    estimated_revenue DECIMAL(10,2),
    
    -- Comparison to baseline
    traffic_change_pct DECIMAL(5,2),
    keywords_change_pct DECIMAL(5,2),
    leads_change_pct DECIMAL(5,2),
    
    -- Report
    report_url VARCHAR(500), -- S3 URL to PDF report
    report_sent_at TIMESTAMP,
    client_viewed_at TIMESTAMP,
    
    -- Metadata
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    CONSTRAINT unique_client_period UNIQUE(client_id, period_start, period_end)
);

CREATE INDEX idx_performance_metrics_client_id ON performance_metrics(client_id);
CREATE INDEX idx_performance_metrics_period_end ON performance_metrics(period_end DESC);

-- ============================================================================
-- AGENT ZERO FRAMEWORK
-- ============================================================================

-- Skills: Reusable agent capabilities
CREATE TABLE skills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    skill_id VARCHAR(100) NOT NULL UNIQUE, -- e.g., 'lead-discovery-skill'
    name VARCHAR(255) NOT NULL,
    version VARCHAR(20) NOT NULL, -- Semantic versioning
    
    -- Definition
    purpose TEXT NOT NULL,
    input_schema JSONB NOT NULL,
    output_schema JSONB NOT NULL,
    steps JSONB NOT NULL, -- Array of step definitions
    
    -- Permissions
    tools_allowed JSONB, -- Array of tool names
    guardrails JSONB, -- Array of guardrail configs
    
    -- Metrics
    success_metrics JSONB,
    
    -- Status
    status VARCHAR(50) DEFAULT 'draft', -- 'draft', 'testing', 'active', 'deprecated'
    is_production BOOLEAN DEFAULT FALSE,
    
    -- Authorship
    created_by VARCHAR(100), -- agent_id or human_id
    approved_by VARCHAR(100),
    approved_at TIMESTAMP,
    
    -- Metadata
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    deprecated_at TIMESTAMP,
    
    CONSTRAINT unique_skill_version UNIQUE(skill_id, version)
);

CREATE INDEX idx_skills_skill_id ON skills(skill_id);
CREATE INDEX idx_skills_status ON skills(status);
CREATE INDEX idx_skills_is_production ON skills(is_production) WHERE is_production = TRUE;

-- ============================================================================

-- Skill Runs: Execution history of skills
CREATE TABLE skill_runs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    skill_id UUID NOT NULL REFERENCES skills(id),
    
    -- Execution context
    agent_id VARCHAR(100) NOT NULL,
    workflow_id UUID,
    parent_run_id UUID REFERENCES skill_runs(id), -- For nested skill calls
    
    -- Input/Output
    input_data JSONB NOT NULL,
    output_data JSONB,
    
    -- Execution
    status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'running', 'completed', 'failed', 'cancelled'
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    duration_ms INTEGER,
    
    -- Error handling
    error_message TEXT,
    error_stack TEXT,
    retry_count INTEGER DEFAULT 0,
    
    -- Performance
    steps_completed INTEGER,
    steps_total INTEGER,
    
    -- Metadata
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_skill_runs_skill_id ON skill_runs(skill_id);
CREATE INDEX idx_skill_runs_agent_id ON skill_runs(agent_id);
CREATE INDEX idx_skill_runs_workflow_id ON skill_runs(workflow_id);
CREATE INDEX idx_skill_runs_status ON skill_runs(status);
CREATE INDEX idx_skill_runs_started_at ON skill_runs(started_at DESC);

-- ============================================================================

-- Workflows: Multi-step business processes
CREATE TABLE workflows (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    workflow_type VARCHAR(100) NOT NULL, -- 'prospect_to_audit', 'audit_to_client', 'monthly_delivery', etc.
    
    -- Context
    entity_type VARCHAR(50), -- 'prospect', 'client', etc.
    entity_id UUID,
    
    -- State
    status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'running', 'completed', 'failed', 'paused'
    current_step VARCHAR(100),
    steps_completed INTEGER DEFAULT 0,
    steps_total INTEGER,
    
    -- Execution
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    paused_at TIMESTAMP,
    pause_reason TEXT,
    
    -- Data
    workflow_data JSONB, -- State and variables
    
    -- Metadata
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_workflows_workflow_type ON workflows(workflow_type);
CREATE INDEX idx_workflows_status ON workflows(status);
CREATE INDEX idx_workflows_entity ON workflows(entity_type, entity_id);
CREATE INDEX idx_workflows_started_at ON workflows(started_at DESC);

-- ============================================================================

-- Approvals: Human-in-the-loop approval queue
CREATE TABLE approvals (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Request details
    approval_type VARCHAR(100) NOT NULL, -- 'bulk_outreach', 'budget_overrun', 'quality_flag', etc.
    title VARCHAR(500) NOT NULL,
    description TEXT,
    
    -- Context
    requested_by VARCHAR(100) NOT NULL, -- agent_id
    workflow_id UUID REFERENCES workflows(id),
    entity_type VARCHAR(50),
    entity_id UUID,
    
    -- Request data
    request_data JSONB, -- Details of what needs approval
    
    -- Status
    status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'approved', 'rejected', 'expired'
    priority VARCHAR(50) DEFAULT 'normal', -- 'low', 'normal', 'high', 'urgent'
    
    -- Response
    reviewed_by VARCHAR(100),
    reviewed_at TIMESTAMP,
    decision VARCHAR(50), -- 'approve', 'reject', 'modify'
    reviewer_notes TEXT,
    
    -- Timeout
    expires_at TIMESTAMP,
    
    -- Metadata
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_approvals_status ON approvals(status);
CREATE INDEX idx_approvals_approval_type ON approvals(approval_type);
CREATE INDEX idx_approvals_priority ON approvals(priority);
CREATE INDEX idx_approvals_expires_at ON approvals(expires_at);
CREATE INDEX idx_approvals_pending ON approvals(status, priority) WHERE status = 'pending';

-- ============================================================================

-- Events: System event log for audit trail and analytics
CREATE TABLE events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Event identification
    event_type VARCHAR(100) NOT NULL,
    event_category VARCHAR(50), -- 'discovery', 'engagement', 'delivery', 'system', etc.
    
    -- Source
    source_agent VARCHAR(100),
    source_workflow_id UUID,
    
    -- Context
    entity_type VARCHAR(50),
    entity_id UUID,
    
    -- Payload
    event_data JSONB,
    
    -- Metadata
    timestamp TIMESTAMP NOT NULL DEFAULT NOW(),
    
    -- Partitioning hint: Consider partitioning by timestamp for large volumes
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_events_event_type ON events(event_type);
CREATE INDEX idx_events_timestamp ON events(timestamp DESC);
CREATE INDEX idx_events_entity ON events(entity_type, entity_id);
CREATE INDEX idx_events_source_agent ON events(source_agent);

-- ============================================================================

-- KPIs: Key Performance Indicators tracking
CREATE TABLE kpis (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- KPI definition
    kpi_name VARCHAR(100) NOT NULL,
    kpi_category VARCHAR(50), -- 'acquisition', 'delivery', 'financial', 'operational'
    
    -- Value
    value DECIMAL(15,4) NOT NULL,
    unit VARCHAR(50), -- 'count', 'percentage', 'dollars', 'seconds', etc.
    
    -- Time period
    period_type VARCHAR(50), -- 'daily', 'weekly', 'monthly', 'quarterly', 'annual'
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    
    -- Comparison
    previous_value DECIMAL(15,4),
    change_pct DECIMAL(5,2),
    target_value DECIMAL(15,4),
    
    -- Metadata
    calculated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    calculated_by VARCHAR(100),
    
    CONSTRAINT unique_kpi_period UNIQUE(kpi_name, period_start, period_end)
);

CREATE INDEX idx_kpis_kpi_name ON kpis(kpi_name);
CREATE INDEX idx_kpis_period_end ON kpis(period_end DESC);
CREATE INDEX idx_kpis_category ON kpis(kpi_category);

-- ============================================================================

-- Agent Logs: Detailed logging of agent actions
CREATE TABLE agent_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Agent identification
    agent_id VARCHAR(100) NOT NULL,
    agent_type VARCHAR(50), -- 'discovery', 'audit', 'outreach', etc.
    
    -- Action
    action VARCHAR(100) NOT NULL,
    action_category VARCHAR(50),
    
    -- Context
    workflow_id UUID,
    skill_run_id UUID,
    entity_type VARCHAR(50),
    entity_id UUID,
    
    -- Details
    log_level VARCHAR(20) DEFAULT 'info', -- 'debug', 'info', 'warning', 'error', 'critical'
    message TEXT,
    details JSONB,
    
    -- Error tracking
    error_message TEXT,
    error_stack TEXT,
    
    -- Metadata
    timestamp TIMESTAMP NOT NULL DEFAULT NOW(),
    
    -- Partitioning hint: Consider partitioning by timestamp
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_agent_logs_agent_id ON agent_logs(agent_id);
CREATE INDEX idx_agent_logs_timestamp ON agent_logs(timestamp DESC);
CREATE INDEX idx_agent_logs_log_level ON agent_logs(log_level);
CREATE INDEX idx_agent_logs_workflow_id ON agent_logs(workflow_id);

-- ============================================================================
-- UTILITY TABLES
-- ============================================================================

-- Templates: Message and content templates
CREATE TABLE templates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Template identification
    template_id VARCHAR(100) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    template_type VARCHAR(50) NOT NULL, -- 'email', 'sms', 'linkedin', 'report', 'proposal', etc.
    
    -- Content
    subject VARCHAR(500),
    body TEXT NOT NULL,
    variables JSONB, -- Array of variable names used in template
    
    -- Metadata
    category VARCHAR(50),
    tags JSONB,
    
    -- Performance
    usage_count INTEGER DEFAULT 0,
    avg_response_rate DECIMAL(5,2),
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Versioning
    version INTEGER DEFAULT 1,
    parent_template_id UUID REFERENCES templates(id),
    
    -- Metadata
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_templates_template_type ON templates(template_type);
CREATE INDEX idx_templates_is_active ON templates(is_active) WHERE is_active = TRUE;

-- ============================================================================

-- Blacklist: Domains, emails, and entities to avoid
CREATE TABLE blacklist (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Blacklist entry
    entry_type VARCHAR(50) NOT NULL, -- 'domain', 'email', 'phone', 'ip', 'business_name'
    entry_value VARCHAR(500) NOT NULL,
    
    -- Reason
    reason VARCHAR(100) NOT NULL, -- 'opted_out', 'competitor', 'spam_complaint', 'manual', etc.
    notes TEXT,
    
    -- Added by
    added_by VARCHAR(100),
    added_at TIMESTAMP NOT NULL DEFAULT NOW(),
    
    -- Expiration (optional)
    expires_at TIMESTAMP,
    
    CONSTRAINT unique_blacklist_entry UNIQUE(entry_type, entry_value)
);

CREATE INDEX idx_blacklist_entry_type ON blacklist(entry_type);
CREATE INDEX idx_blacklist_entry_value ON blacklist(entry_value);

-- ============================================================================

-- System Configuration: Key-value store for system settings
CREATE TABLE system_config (
    key VARCHAR(100) PRIMARY KEY,
    value JSONB NOT NULL,
    description TEXT,
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_by VARCHAR(100)
);

-- Insert default configurations
INSERT INTO system_config (key, value, description) VALUES
('rate_limits', '{"email_per_day": 200, "linkedin_per_day": 50, "sms_per_day": 20}', 'Outreach rate limits'),
('approval_timeouts', '{"bulk_action": 4, "budget_overrun": 24, "quality_flag": 8}', 'Approval timeout hours'),
('automation_thresholds', '{"audit_confidence_min": 0.85, "content_quality_min": 0.80}', 'Minimum scores for automation'),
('business_hours', '{"start": "08:00", "end": "20:00", "timezone": "America/New_York"}', 'Operating hours for outreach');

-- ============================================================================
-- FUNCTIONS AND TRIGGERS
-- ============================================================================

-- Auto-update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply to all tables with updated_at
CREATE TRIGGER update_prospects_updated_at BEFORE UPDATE ON prospects FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_audits_updated_at BEFORE UPDATE ON audits FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_outreach_updated_at BEFORE UPDATE ON outreach FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_clients_updated_at BEFORE UPDATE ON clients FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_tasks_updated_at BEFORE UPDATE ON tasks FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_performance_metrics_updated_at BEFORE UPDATE ON performance_metrics FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_skills_updated_at BEFORE UPDATE ON skills FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_skill_runs_updated_at BEFORE UPDATE ON skill_runs FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_workflows_updated_at BEFORE UPDATE ON workflows FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_approvals_updated_at BEFORE UPDATE ON approvals FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_templates_updated_at BEFORE UPDATE ON templates FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- VIEWS FOR COMMON QUERIES
-- ============================================================================

-- Active prospects ready for outreach
CREATE VIEW v_prospects_ready_for_outreach AS
SELECT 
    p.*,
    COUNT(o.id) as outreach_count,
    MAX(o.sent_at) as last_outreach_at
FROM prospects p
LEFT JOIN outreach o ON p.id = o.prospect_id
WHERE p.engagement_status IN ('new', 'contacted')
    AND p.is_opted_out = FALSE
    AND p.is_blacklisted = FALSE
    AND p.qualification_status IN ('qualified', 'sales_ready')
GROUP BY p.id
HAVING COUNT(o.id) < 3;

-- Client health dashboard
CREATE VIEW v_client_health AS
SELECT 
    c.id,
    c.business_name,
    c.service_tier,
    c.status,
    c.monthly_fee,
    pm.traffic_change_pct,
    pm.keywords_change_pct,
    pm.leads_change_pct,
    c.nps_score,
    c.csat_score,
    COUNT(t.id) as open_tasks,
    CASE 
        WHEN c.nps_score >= 9 THEN 'promoter'
        WHEN c.nps_score >= 7 THEN 'passive'
        ELSE 'detractor'
    END as nps_category,
    CASE
        WHEN pm.traffic_change_pct > 20 THEN 'excellent'
        WHEN pm.traffic_change_pct > 0 THEN 'good'
        WHEN pm.traffic_change_pct > -10 THEN 'fair'
        ELSE 'poor'
    END as performance_category
FROM clients c
LEFT JOIN performance_metrics pm ON c.id = pm.client_id 
    AND pm.period_end = (SELECT MAX(period_end) FROM performance_metrics WHERE client_id = c.id)
LEFT JOIN tasks t ON c.id = t.client_id AND t.status IN ('pending', 'in_progress')
WHERE c.status = 'active'
GROUP BY c.id, pm.traffic_change_pct, pm.keywords_change_pct, pm.leads_change_pct;

-- Pending approvals dashboard
CREATE VIEW v_pending_approvals AS
SELECT 
    a.*,
    EXTRACT(EPOCH FROM (a.expires_at - NOW()))/3600 as hours_until_expiry,
    CASE 
        WHEN a.expires_at < NOW() THEN 'expired'
        WHEN a.expires_at < NOW() + INTERVAL '2 hours' THEN 'urgent'
        ELSE 'normal'
    END as urgency
FROM approvals a
WHERE a.status = 'pending'
ORDER BY a.priority DESC, a.expires_at ASC;

-- ============================================================================
-- SAMPLE DATA (for development/testing)
-- ============================================================================

-- Uncomment to insert sample data
/*
INSERT INTO prospects (business_name, website_url, industry, location_city, location_state, primary_contact_email, icp_score, qualification_status)
VALUES 
('ABC Plumbing', 'https://abcplumbing.example.com', 'Plumbing', 'Austin', 'TX', 'contact@abcplumbing.example.com', 0.92, 'qualified'),
('XYZ HVAC', 'https://xyzhvac.example.com', 'HVAC', 'Dallas', 'TX', 'info@xyzhvac.example.com', 0.88, 'qualified'),
('Smith Law Firm', 'https://smithlaw.example.com', 'Legal', 'Houston', 'TX', 'admin@smithlaw.example.com', 0.75, 'qualified');
*/

-- ============================================================================
-- END OF SCHEMA
-- ============================================================================
