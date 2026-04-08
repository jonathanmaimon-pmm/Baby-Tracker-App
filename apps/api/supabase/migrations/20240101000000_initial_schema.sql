-- Lullaby: Initial database schema
-- All activity domains as a Postgres enum
CREATE TYPE activity_domain AS ENUM (
  'sleep',
  'feed_breast',
  'feed_bottle',
  'feed_solid',
  'pump',
  'diaper',
  'mood',
  'health',
  'medication',
  'vaccine',
  'milestone',
  'growth',
  'environment',
  'teething',
  'disruption',
  'note'
);

CREATE TYPE confidence_level AS ENUM ('low', 'medium', 'high');
CREATE TYPE insight_reaction AS ENUM ('helpful', 'not_helpful', 'hid');
CREATE TYPE credibility_tier AS ENUM ('tier_1', 'tier_2', 'tier_3');

-- Families
CREATE TABLE families (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Caregivers (linked to Supabase auth.users)
CREATE TABLE caregivers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  family_id uuid NOT NULL REFERENCES families(id) ON DELETE CASCADE,
  display_name text NOT NULL,
  role text NOT NULL DEFAULT 'parent',
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, family_id)
);

CREATE INDEX idx_caregivers_user_id ON caregivers(user_id);
CREATE INDEX idx_caregivers_family_id ON caregivers(family_id);

-- Babies
CREATE TABLE babies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  family_id uuid NOT NULL REFERENCES families(id) ON DELETE CASCADE,
  name text NOT NULL,
  date_of_birth date NOT NULL,
  timezone text NOT NULL DEFAULT 'UTC',
  health_notes text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_babies_family_id ON babies(family_id);

-- Activities: the core log table
CREATE TABLE activities (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  baby_id uuid NOT NULL REFERENCES babies(id) ON DELETE CASCADE,
  caregiver_id uuid NOT NULL REFERENCES caregivers(id) ON DELETE SET NULL,
  domain activity_domain NOT NULL,
  started_at timestamptz NOT NULL,
  ended_at timestamptz,
  payload jsonb NOT NULL DEFAULT '{}',
  notes text,
  tags text[] NOT NULL DEFAULT '{}',
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Primary index for the correlation engine: baby + domain + time range queries
CREATE INDEX idx_activities_baby_domain_time ON activities(baby_id, domain, started_at DESC);
CREATE INDEX idx_activities_baby_time ON activities(baby_id, started_at DESC);
CREATE INDEX idx_activities_caregiver ON activities(caregiver_id);

-- Baselines: rolling statistics per baby per domain
CREATE TABLE baselines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  baby_id uuid NOT NULL REFERENCES babies(id) ON DELETE CASCADE,
  domain activity_domain NOT NULL,
  metric_name text NOT NULL,
  mean double precision NOT NULL,
  stddev double precision NOT NULL,
  daily_pattern jsonb NOT NULL DEFAULT '{}',
  window_days integer NOT NULL DEFAULT 30,
  computed_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (baby_id, domain, metric_name)
);

CREATE INDEX idx_baselines_baby_domain ON baselines(baby_id, domain);

-- Correlations: detected cross-domain patterns
CREATE TABLE correlations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  baby_id uuid NOT NULL REFERENCES babies(id) ON DELETE CASCADE,
  primary_domain activity_domain NOT NULL,
  secondary_domain activity_domain NOT NULL,
  strength double precision NOT NULL,
  lag_days integer NOT NULL DEFAULT 0,
  data_window_start timestamptz NOT NULL,
  data_window_end timestamptz NOT NULL,
  metadata jsonb NOT NULL DEFAULT '{}',
  detected_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_correlations_baby ON correlations(baby_id, detected_at DESC);
CREATE INDEX idx_correlations_domains ON correlations(baby_id, primary_domain, secondary_domain);

-- Insights: human-readable insights generated from correlations
CREATE TABLE insights (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  baby_id uuid NOT NULL REFERENCES babies(id) ON DELETE CASCADE,
  correlation_id uuid REFERENCES correlations(id) ON DELETE SET NULL,
  category text NOT NULL,
  title text NOT NULL,
  body text NOT NULL,
  citations text[] NOT NULL DEFAULT '{}',
  confidence_level confidence_level NOT NULL DEFAULT 'low',
  reviewed_by_user boolean NOT NULL DEFAULT false,
  reaction insight_reaction,
  generated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_insights_baby ON insights(baby_id, generated_at DESC);
CREATE INDEX idx_insights_correlation ON insights(correlation_id);

-- Knowledge articles: curated content library
CREATE TABLE knowledge_articles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug text NOT NULL UNIQUE,
  title text NOT NULL,
  body text NOT NULL,
  source_url text NOT NULL,
  source_name text NOT NULL,
  credibility_tier credibility_tier NOT NULL,
  age_range_months_min integer NOT NULL DEFAULT 0,
  age_range_months_max integer NOT NULL DEFAULT 18,
  domain_tags activity_domain[] NOT NULL DEFAULT '{}',
  last_verified date NOT NULL DEFAULT CURRENT_DATE,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_knowledge_articles_domain_tags ON knowledge_articles USING gin(domain_tags);
CREATE INDEX idx_knowledge_articles_slug ON knowledge_articles(slug);

-- Insight generation debug log (audit quality for first 3 months)
CREATE TABLE insight_debug_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  insight_id uuid REFERENCES insights(id) ON DELETE SET NULL,
  baby_id uuid NOT NULL REFERENCES babies(id) ON DELETE CASCADE,
  correlation_data jsonb NOT NULL,
  knowledge_context jsonb NOT NULL DEFAULT '{}',
  prompt_sent text NOT NULL,
  llm_response text NOT NULL,
  model_used text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_insight_debug_logs_baby ON insight_debug_logs(baby_id, created_at DESC);

-- =============================================================
-- Row-Level Security Policies
-- =============================================================

ALTER TABLE families ENABLE ROW LEVEL SECURITY;
ALTER TABLE caregivers ENABLE ROW LEVEL SECURITY;
ALTER TABLE babies ENABLE ROW LEVEL SECURITY;
ALTER TABLE activities ENABLE ROW LEVEL SECURITY;
ALTER TABLE baselines ENABLE ROW LEVEL SECURITY;
ALTER TABLE correlations ENABLE ROW LEVEL SECURITY;
ALTER TABLE insights ENABLE ROW LEVEL SECURITY;
ALTER TABLE knowledge_articles ENABLE ROW LEVEL SECURITY;
ALTER TABLE insight_debug_logs ENABLE ROW LEVEL SECURITY;

-- Helper: get family IDs for the current authenticated user
CREATE OR REPLACE FUNCTION get_user_family_ids()
RETURNS SETOF uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
  SELECT family_id FROM caregivers WHERE user_id = auth.uid();
$$;

-- Families: users can only see families they belong to
CREATE POLICY "Users can view their own families"
  ON families FOR SELECT
  USING (id IN (SELECT get_user_family_ids()));

CREATE POLICY "Users can insert families"
  ON families FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Users can update their own families"
  ON families FOR UPDATE
  USING (id IN (SELECT get_user_family_ids()));

-- Caregivers: users can see caregivers in their family
CREATE POLICY "Users can view caregivers in their family"
  ON caregivers FOR SELECT
  USING (family_id IN (SELECT get_user_family_ids()));

CREATE POLICY "Users can insert caregivers for their family"
  ON caregivers FOR INSERT
  WITH CHECK (family_id IN (SELECT get_user_family_ids()) OR
    NOT EXISTS (SELECT 1 FROM caregivers WHERE user_id = auth.uid()));

CREATE POLICY "Users can update their own caregiver profile"
  ON caregivers FOR UPDATE
  USING (user_id = auth.uid());

-- Babies: users can see babies in their family
CREATE POLICY "Users can view babies in their family"
  ON babies FOR SELECT
  USING (family_id IN (SELECT get_user_family_ids()));

CREATE POLICY "Users can insert babies in their family"
  ON babies FOR INSERT
  WITH CHECK (family_id IN (SELECT get_user_family_ids()));

CREATE POLICY "Users can update babies in their family"
  ON babies FOR UPDATE
  USING (family_id IN (SELECT get_user_family_ids()));

-- Activities: users can access activities for babies in their family
CREATE POLICY "Users can view activities for their family's babies"
  ON activities FOR SELECT
  USING (baby_id IN (
    SELECT id FROM babies WHERE family_id IN (SELECT get_user_family_ids())
  ));

CREATE POLICY "Users can insert activities for their family's babies"
  ON activities FOR INSERT
  WITH CHECK (baby_id IN (
    SELECT id FROM babies WHERE family_id IN (SELECT get_user_family_ids())
  ));

CREATE POLICY "Users can update activities for their family's babies"
  ON activities FOR UPDATE
  USING (baby_id IN (
    SELECT id FROM babies WHERE family_id IN (SELECT get_user_family_ids())
  ));

CREATE POLICY "Users can delete activities for their family's babies"
  ON activities FOR DELETE
  USING (baby_id IN (
    SELECT id FROM babies WHERE family_id IN (SELECT get_user_family_ids())
  ));

-- Baselines: read-only for users (computed by backend)
CREATE POLICY "Users can view baselines for their family's babies"
  ON baselines FOR SELECT
  USING (baby_id IN (
    SELECT id FROM babies WHERE family_id IN (SELECT get_user_family_ids())
  ));

-- Correlations: read-only for users (detected by backend)
CREATE POLICY "Users can view correlations for their family's babies"
  ON correlations FOR SELECT
  USING (baby_id IN (
    SELECT id FROM babies WHERE family_id IN (SELECT get_user_family_ids())
  ));

-- Insights: users can view and react to insights
CREATE POLICY "Users can view insights for their family's babies"
  ON insights FOR SELECT
  USING (baby_id IN (
    SELECT id FROM babies WHERE family_id IN (SELECT get_user_family_ids())
  ));

CREATE POLICY "Users can update insights for their family's babies"
  ON insights FOR UPDATE
  USING (baby_id IN (
    SELECT id FROM babies WHERE family_id IN (SELECT get_user_family_ids())
  ));

-- Knowledge articles: readable by any authenticated user
CREATE POLICY "Authenticated users can view knowledge articles"
  ON knowledge_articles FOR SELECT
  USING (auth.role() = 'authenticated');

-- Debug logs: not accessible to regular users (service role only)
CREATE POLICY "No direct access to debug logs"
  ON insight_debug_logs FOR SELECT
  USING (false);
