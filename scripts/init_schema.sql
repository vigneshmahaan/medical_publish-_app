-- ClinResearch PostgreSQL Schema for NeonDB

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  title TEXT NOT NULL DEFAULT '',
  institution TEXT NOT NULL DEFAULT '',
  department TEXT NOT NULL DEFAULT '',
  specialty TEXT NOT NULL DEFAULT '',
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL DEFAULT '••••••••••••',
  avatar_initials TEXT NOT NULL DEFAULT 'MD',
  bio TEXT NOT NULL DEFAULT '',
  is_verified BOOLEAN NOT NULL DEFAULT true,
  role TEXT NOT NULL DEFAULT 'researcher',
  research_keywords TEXT[] NOT NULL DEFAULT '{}',
  active_projects INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS projects (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  clinical_area TEXT NOT NULL DEFAULT '',
  observation_text TEXT NOT NULL DEFAULT '',
  ai_clarified_question TEXT NOT NULL DEFAULT '',
  clarity_score DOUBLE PRECISION NOT NULL DEFAULT 80.0,
  mesh_keywords TEXT[] NOT NULL DEFAULT '{}',
  current_stage INTEGER NOT NULL DEFAULT 1,
  owner_id TEXT NOT NULL DEFAULT '',
  owner_name TEXT NOT NULL DEFAULT '',
  assigned_specialist_id TEXT,
  assigned_specialist_name TEXT,
  pico JSONB NOT NULL DEFAULT '{}'::jsonb,
  feasibility JSONB NOT NULL DEFAULT '{}'::jsonb,
  study_plan JSONB NOT NULL DEFAULT '{}'::jsonb,
  specialist_request JSONB,
  last_updated TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS chat_messages (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  sender_id TEXT NOT NULL,
  sender_name TEXT NOT NULL,
  sender_role TEXT NOT NULL DEFAULT 'researcher',
  text TEXT NOT NULL DEFAULT '',
  is_voice_note BOOLEAN NOT NULL DEFAULT false,
  voice_duration_seconds INTEGER,
  timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS protocol_versions (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  version_tag TEXT NOT NULL,
  title TEXT NOT NULL DEFAULT '',
  synopsis TEXT NOT NULL DEFAULT '',
  author_name TEXT NOT NULL DEFAULT '',
  status TEXT NOT NULL DEFAULT 'inReview',
  reviewer_feedback TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS iec_items (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  label TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  is_checked BOOLEAN NOT NULL DEFAULT false,
  category TEXT NOT NULL DEFAULT 'Ethics & Safety'
);

CREATE TABLE IF NOT EXISTS audit_events (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  performed_by TEXT NOT NULL DEFAULT 'System',
  severity TEXT NOT NULL DEFAULT 'INFO',
  timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_projects_last_updated ON projects(last_updated DESC);
CREATE INDEX IF NOT EXISTS idx_chat_messages_project_ts ON chat_messages(project_id, timestamp ASC);
CREATE INDEX IF NOT EXISTS idx_protocol_versions_project ON protocol_versions(project_id, created_at ASC);
CREATE INDEX IF NOT EXISTS idx_iec_items_project ON iec_items(project_id);
CREATE INDEX IF NOT EXISTS idx_audit_events_ts ON audit_events(timestamp DESC);

INSERT INTO audit_events (id, title, description, performed_by, severity, timestamp)
VALUES (
  'AUD-0001',
  'NeonDB Production Database Initialized',
  'Linked Neon PostgreSQL schema initialized and ready for live clinical studies.',
  'System Sentinel Engine',
  'COMPLIANCE',
  NOW()
)
ON CONFLICT (id) DO NOTHING;
