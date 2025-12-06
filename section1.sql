CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE leads (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    owner TEXT,
    stage TEXT
);

CREATE INDEX idx_leads_owner_stage_created_at ON leads(owner, stage, created_at);

CREATE TABLE applications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    lead_id UUID NOT NULL REFERENCES leads(id) ON DELETE CASCADE
);

CREATE INDEX idx_applications_lead_id ON applications(lead_id);

CREATE TABLE tasks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    related_id UUID NOT NULL REFERENCES applications(id) ON DELETE CASCADE,
    due_at TIMESTAMPTZ,
    type TEXT CHECK (type IN ('call', 'email', 'review')),
    status TEXT DEFAULT 'pending',
    
    CONSTRAINT check_due_at_after_created_at CHECK (due_at >= created_at)
);

CREATE INDEX idx_tasks_due_at ON tasks(due_at);
