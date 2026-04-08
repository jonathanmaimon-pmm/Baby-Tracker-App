export type {
  ActivityDomain,
  ConfidenceLevel,
  InsightReaction,
  CredibilityTier,
  DomainPayloadMap,
} from './domains.js';

export {
  ActivityDomain as ActivityDomainSchema,
  ConfidenceLevel as ConfidenceLevelSchema,
  InsightReaction as InsightReactionSchema,
  CredibilityTier as CredibilityTierSchema,
} from './domains.js';

export interface Family {
  id: string;
  name: string;
  created_at: string;
}

export interface Caregiver {
  id: string;
  user_id: string;
  family_id: string;
  display_name: string;
  role: string;
  created_at: string;
}

export interface Baby {
  id: string;
  family_id: string;
  name: string;
  date_of_birth: string;
  timezone: string;
  health_notes: string | null;
  created_at: string;
}

export interface Activity {
  id: string;
  baby_id: string;
  caregiver_id: string;
  domain: import('./domains.js').ActivityDomain;
  started_at: string;
  ended_at: string | null;
  payload: Record<string, unknown>;
  notes: string | null;
  tags: string[];
  created_at: string;
}

export interface Baseline {
  id: string;
  baby_id: string;
  domain: import('./domains.js').ActivityDomain;
  metric_name: string;
  mean: number;
  stddev: number;
  daily_pattern: Record<string, unknown>;
  window_days: number;
  computed_at: string;
}

export interface Correlation {
  id: string;
  baby_id: string;
  primary_domain: import('./domains.js').ActivityDomain;
  secondary_domain: import('./domains.js').ActivityDomain;
  strength: number;
  lag_days: number;
  data_window_start: string;
  data_window_end: string;
  detected_at: string;
}

export interface Insight {
  id: string;
  baby_id: string;
  correlation_id: string | null;
  category: string;
  title: string;
  body: string;
  citations: string[];
  confidence_level: import('./domains.js').ConfidenceLevel;
  reviewed_by_user: boolean;
  reaction: import('./domains.js').InsightReaction | null;
  generated_at: string;
}

export interface KnowledgeArticle {
  id: string;
  slug: string;
  title: string;
  body: string;
  source_url: string;
  source_name: string;
  credibility_tier: import('./domains.js').CredibilityTier;
  age_range_months_min: number;
  age_range_months_max: number;
  domain_tags: import('./domains.js').ActivityDomain[];
  last_verified: string;
}
