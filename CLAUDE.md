# Lullaby

## What this project is

Lullaby is a mobile app for parents of babies aged 0-18 months that
combines easy activity logging with cross-domain correlation insights
derived from each baby's own data. We are the first product to treat
the full range of baby activities — sleep, feeding, diapers, mood,
medicine, vaccines, developmental milestones, solids introduction,
illness, and more — as a single connected dataset worth analyzing
together, rather than treating sleep as the hero metric and everything
else as context.

Incumbents like Huckleberry log all of these activities but only run
intelligence on the sleep data in isolation. Nara logs everything
beautifully but runs no intelligence at all. We occupy the uncontested
space of "your baby's whole life as one dataset" and surface
correlations across domains — paired with transparent, cited guidance
from open, credible sources.

## The problem we're solving

New parents feel helpless and overwhelmed in their baby's first year.
They diligently log feeds, sleep, diapers, medicine, and moods into
apps that show them pretty graphs but never connect the dots. When
something changes — a rough night, a sudden fussy week, a feeding
strike — they are left to Google, ask Mumsnet, or pay a self-appointed
expert for generic advice that may or may not apply to their specific
baby.

We want to be the "reassurance engine" that connects the dots across
domains: "here's what your baby is telling you across all the things
you've logged, here's what the research says it might mean, here's
what we don't know yet." The tone is calm, the framing is
non-prescriptive, and the citations are always there.

## Core product principles (read these before every feature decision)

1. **Logging must be faster than Nara.** Every activity entry should
   take ≤3 taps from the home screen. If a feature slows logging down,
   it doesn't ship.

2. **Cross-domain correlation is the core differentiator.** The
   insight layer must routinely surface patterns that span multiple
   activity types — sleep and solids, feeding and mood, vaccines and
   naps, milestones and night waking. Single-domain insights are
   table stakes and should be a minority of surfaced insights, not
   the majority.

3. **Correlations, not prescriptions.** The insights layer surfaces
   patterns in the user's own data. We never say "do X." We say "on
   nights when Y happened, your baby slept longer — here's what the
   research says about why that might be, and here's what we don't
   know."

4. **Citations always.** Every piece of guidance links to an open,
   credible source (NHS, WHO, AAP, published peer-reviewed research,
   La Leche League, Cochrane reviews, etc.). No uncited claims. No
   proprietary "our experts say" content. When the research is
   contested, we say so explicitly.

5. **Reassurance over optimization.** The tone is calm, warm, and
   honest about uncertainty. We never use streak mechanics, scores,
   or performance framing. We are explicitly the anti-anxiety app.

6. **Transparent uncertainty.** When the data is thin, the correlation
   is weak, or the evidence base is contested, we say so. "We don't
   have enough data yet to be confident" and "the research is mixed
   on this" are valid outputs. Confidence levels are shown on every
   insight.

7. **Not medical advice.** Every insight carries a clear disclaimer.
   The app is framed as a pattern journal and educational tool. For
   anything concerning — persistent weight loss, fever patterns,
   developmental delays, feeding refusal — we recommend speaking to
   a GP or health visitor and never attempt to interpret medically.

8. **Multi-caretaker by default.** Both parents and other caregivers
   sync in real time. This is table stakes, not a premium feature.

9. **Free tier must be genuinely useful.** Logging, basic trends, and
   a handful of insights per week are free forever. Paid tier unlocks
   unlimited correlation insights, historical deep-dives, and the
   full guidance library.

## The activity domains we track

This list defines the scope of what we consider "baby life data."
The correlation engine must treat all of these as first-class inputs
that can correlate with any other domain.

- **Sleep** — naps, night sleep, wake events, time to settle, sleep
  location, sleep aids used
- **Feeding — breast** — duration, side, latch notes
- **Feeding — bottle** — volume, content (breast milk, formula type),
  finished or not
- **Feeding — solids** — foods introduced, quantity eaten, reaction,
  new food flag
- **Pumping** — duration, volume, side
- **Diapers** — wet, dirty, mixed, consistency, color notes
- **Mood and behavior** — fussy periods, contentment, crying episodes,
  notable happiness or distress
- **Health and illness** — temperature, symptoms, duration, diagnoses
- **Medication** — what, dose, time given, reason
- **Vaccinations** — schedule and administered dates with side effects
- **Developmental milestones** — rolling, sitting, babbling, crawling,
  first words, etc., with dates
- **Growth** — weight, height, head circumference at measured intervals
- **Environment** — optional context like room temperature, noise,
  caregiver present, travel or routine disruption
- **Teething** — suspected or confirmed teething episodes
- **Routine disruption** — daycare start, travel, visitors, house moves

The correlation engine should be able to ask questions like "did
activity type A in the past N days correlate with a change in activity
type B" for any A and B in this list, subject to statistical
meaningfulness.

## Tech stack

- **Mobile app:** React Native with Expo (managed workflow, iOS + Android)
- **Backend:** Node.js with TypeScript, Fastify
- **Database:** Supabase (Postgres + Auth + Realtime for multi-caretaker sync)
- **LLM:** Anthropic Claude API (claude-sonnet-4-20250514) for
  generating contextualized insights from detected correlations
- **Statistical layer:** simple statistics implemented in the API
  service — correlation coefficients, rolling averages, baseline
  deviation detection, time-lagged associations. No ML frameworks in
  v1. Postgres is powerful enough for the queries we need.
- **Knowledge base:** curated markdown corpus of cited, open-source
  parenting and pediatric content, indexed for semantic retrieval
- **Analytics:** PostHog for product analytics
- **Hosting:** Railway or Render for the API, Supabase for data

## Architecture decisions

- Monorepo with `apps/mobile` (Expo) and `apps/api` (Fastify)
- All baby activity data lives in Supabase with realtime subscriptions
  so both parents see updates instantly
- The correlation engine is a scheduled backend job that runs daily
  per baby. It:
  1. Pulls the last 30 days of activities across all domains
  2. Computes baseline statistics for each domain (means, variances,
     typical daily patterns)
  3. Detects meaningful deviations from baseline in any domain
  4. For each deviation, searches for correlating events in other
     domains within a lookback window (e.g. "night sleep dropped 30%
     yesterday — what happened in the 2 days prior across all other
     domains?")
  5. Passes the detected correlation plus retrieved knowledge base
     articles to Claude to generate a warm, cited, parent-friendly
     insight
  6. Caches insights in Supabase with confidence level, data window,
     and all source citations
- Insights refresh daily, not on every app open, to manage costs and
  preserve a sense of reflection rather than reactivity
- The knowledge base is a separate repo concern — a set of markdown
  files with YAML frontmatter containing source URLs, credibility
  tier, topic tags, applicable age ranges, and cross-domain tags
  so retrieval can match the specific correlation being explained

## Data model (initial)

- `families` — a family unit, contains multiple caregivers and babies
- `caregivers` — users linked to a family
- `babies` — belongs to a family, has DOB and optional health notes
- `activities` — the core log table. Every entry has:
  - baby_id, caregiver_id (who logged it)
  - domain: sleep | feed_breast | feed_bottle | feed_solid | pump |
    diaper | mood | health | medication | vaccine | milestone |
    growth | environment | teething | disruption | note
  - started_at, ended_at (for duration-based activities)
  - payload JSONB for domain-specific fields
  - notes (free text)
  - tags (array for flexible filtering)
- `baselines` — computed rolling statistics per baby per domain
  (mean, stddev, typical daily pattern, last computed at)
- `correlations` — detected cross-domain patterns: baby_id,
  primary_domain, secondary_domain, strength, lag_days, data_window,
  detected_at
- `insights` — generated human-readable insights: baby_id,
  correlation_id, generated_at, category, title, body, citations[],
  confidence_level, reviewed_by_user (boolean), reaction (helpful,
  not_helpful, hid)
- `knowledge_articles` — curated content library: slug, title, body,
  source_url, source_name, credibility_tier, age_range_months,
  domain_tags[] (so an article about the 4-month sleep regression
  would have domain_tags [sleep, mood, milestone])

## Code conventions

- TypeScript strict mode everywhere, no `any`
- Zod schemas for all API inputs, LLM outputs, and database payloads
- Dates in ISO 8601 internally, displayed in local user format
- All times stored in UTC with user timezone preference on the baby
- React Native: functional components with hooks, no class components
- Fastify: route handlers in separate files per resource
- Database migrations via Supabase CLI, committed to repo
- All insight generation must log inputs, prompt, and outputs to a
  debug table for at least the first 3 months so we can audit quality

## What NOT to build (MVP scope guardrails)

- No AI chat interface
- No sleep training programs or prescriptive schedules
- No streak counters, scores, or gamification
- No social feed or community features
- No pregnancy tracking
- No wearable integrations in v1
- No hardware
- No premium expert consultations (that's what we're disrupting)
- No single-domain-only views that dominate the experience — every
  view that shows data from one domain should have clear pathways to
  relevant cross-domain insights

## Commands

- `cd apps/mobile && npx expo start` — Start the mobile dev server
- `cd apps/api && npm run dev` — Start the API in dev mode
- `cd apps/api && npm run test` — Run API tests
- `cd apps/api && npm run db:migrate` — Apply database migrations
- `cd apps/api && npm run insights:generate` — Manually trigger
  insight generation for a specific baby (dev helper)
- `cd apps/api && npm run baselines:compute` — Manually compute
  baselines for a specific baby (dev helper)

## Key files when they exist

- `apps/api/src/services/correlationEngine.ts` — the cross-domain
  pattern detection logic (the highest-value code in the project)
- `apps/api/src/services/baselineComputer.ts` — rolling statistics per
  baby per domain
- `apps/api/src/services/insightGenerator.ts` — takes correlations +
  knowledge base context and calls Claude to generate insights
- `apps/api/src/prompts/insightPrompts.ts` — the prompt templates
- `apps/api/src/services/knowledgeBase.ts` — retrieval over the
  curated content library
- `apps/mobile/src/screens/LogScreen.tsx` — the core fast-logging
  screen
- `apps/mobile/src/screens/InsightsScreen.tsx` — the differentiator
  screen where cross-domain correlations are surfaced
- `content/knowledge-base/` — the markdown corpus of cited guidance
