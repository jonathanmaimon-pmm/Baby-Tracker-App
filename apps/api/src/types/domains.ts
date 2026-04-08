import { z } from 'zod';

export const ActivityDomain = z.enum([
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
  'note',
]);

export type ActivityDomain = z.infer<typeof ActivityDomain>;

// Domain-specific payload schemas

export const SleepPayload = z.object({
  type: z.enum(['nap', 'night']),
  wake_events: z.number().int().nonnegative().optional(),
  time_to_settle_minutes: z.number().nonnegative().optional(),
  location: z.string().optional(),
  sleep_aids: z.array(z.string()).optional(),
});

export const FeedBreastPayload = z.object({
  duration_minutes: z.number().nonnegative().optional(),
  side: z.enum(['left', 'right', 'both']).optional(),
  latch_notes: z.string().optional(),
});

export const FeedBottlePayload = z.object({
  volume_ml: z.number().nonnegative().optional(),
  content: z.enum(['breast_milk', 'formula']).optional(),
  formula_type: z.string().optional(),
  finished: z.boolean().optional(),
});

export const FeedSolidPayload = z.object({
  foods: z.array(z.string()).optional(),
  quantity: z.enum(['taste', 'some', 'most', 'all']).optional(),
  reaction: z.enum(['liked', 'neutral', 'disliked', 'refused']).optional(),
  new_food: z.boolean().optional(),
});

export const PumpPayload = z.object({
  duration_minutes: z.number().nonnegative().optional(),
  volume_ml: z.number().nonnegative().optional(),
  side: z.enum(['left', 'right', 'both']).optional(),
});

export const DiaperPayload = z.object({
  type: z.enum(['wet', 'dirty', 'mixed']),
  consistency: z.string().optional(),
  color_notes: z.string().optional(),
});

export const MoodPayload = z.object({
  mood: z.enum(['happy', 'content', 'fussy', 'crying', 'distressed']),
  context: z.string().optional(),
});

export const HealthPayload = z.object({
  temperature_celsius: z.number().optional(),
  symptoms: z.array(z.string()).optional(),
  diagnosis: z.string().optional(),
});

export const MedicationPayload = z.object({
  name: z.string(),
  dose: z.string().optional(),
  reason: z.string().optional(),
});

export const VaccinePayload = z.object({
  vaccine_name: z.string(),
  scheduled: z.boolean().optional(),
  side_effects: z.array(z.string()).optional(),
});

export const MilestonePayload = z.object({
  milestone: z.string(),
  category: z
    .enum([
      'motor_gross',
      'motor_fine',
      'language',
      'social',
      'cognitive',
    ])
    .optional(),
});

export const GrowthPayload = z.object({
  weight_kg: z.number().nonnegative().optional(),
  height_cm: z.number().nonnegative().optional(),
  head_circumference_cm: z.number().nonnegative().optional(),
});

export const EnvironmentPayload = z.object({
  room_temperature_celsius: z.number().optional(),
  noise_level: z.enum(['quiet', 'moderate', 'loud']).optional(),
  caregiver_present: z.string().optional(),
  travel: z.boolean().optional(),
});

export const TeethingPayload = z.object({
  status: z.enum(['suspected', 'confirmed']),
  tooth: z.string().optional(),
  symptoms: z.array(z.string()).optional(),
});

export const DisruptionPayload = z.object({
  type: z.enum([
    'daycare_start',
    'travel',
    'visitors',
    'house_move',
    'other',
  ]),
  description: z.string().optional(),
});

export const NotePayload = z.object({
  content: z.string(),
});

export const DomainPayloadMap = {
  sleep: SleepPayload,
  feed_breast: FeedBreastPayload,
  feed_bottle: FeedBottlePayload,
  feed_solid: FeedSolidPayload,
  pump: PumpPayload,
  diaper: DiaperPayload,
  mood: MoodPayload,
  health: HealthPayload,
  medication: MedicationPayload,
  vaccine: VaccinePayload,
  milestone: MilestonePayload,
  growth: GrowthPayload,
  environment: EnvironmentPayload,
  teething: TeethingPayload,
  disruption: DisruptionPayload,
  note: NotePayload,
} as const;

export type DomainPayloadMap = {
  [K in ActivityDomain]: z.infer<(typeof DomainPayloadMap)[K]>;
};

export const ConfidenceLevel = z.enum(['low', 'medium', 'high']);
export type ConfidenceLevel = z.infer<typeof ConfidenceLevel>;

export const InsightReaction = z.enum(['helpful', 'not_helpful', 'hid']);
export type InsightReaction = z.infer<typeof InsightReaction>;

export const CredibilityTier = z.enum(['tier_1', 'tier_2', 'tier_3']);
export type CredibilityTier = z.infer<typeof CredibilityTier>;
