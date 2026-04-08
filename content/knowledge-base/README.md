# Lullaby Knowledge Base

This directory contains the curated content library that powers Lullaby's
insight generation. Each article is a markdown file with YAML frontmatter
that the correlation engine uses to match detected patterns with relevant,
cited guidance.

## Why this matters

The editorial quality of this knowledge base is the single most important
lever for product quality. Every article must be sourced from credible,
open publications and written in a warm, parent-friendly tone. AI-generated
filler will immediately feel generic and undermine user trust.

## File format

Each article is a `.md` file with YAML frontmatter:

```yaml
---
title: "Human-readable article title"
slug: "url-friendly-slug-matching-filename"
source_url: "https://..."
source_name: "NHS / WHO / AAP / journal name / org name"
credibility_tier: "tier_1"
age_range_months: [0, 6]
domain_tags: ["sleep", "mood", "milestone"]
last_verified: "2024-01-15"
---

Article body in markdown. Clear, warm, parent-friendly language.
Properly attributed to the source. No uncited claims.
```

## Credibility tiers

- **tier_1**: Peer-reviewed research, NHS, WHO, AAP, Cochrane reviews.
  The gold standard. Use these for any medical or developmental claims.
- **tier_2**: Established parenting organisations with clinical advisory
  boards — La Leche League, UNICEF Baby Friendly Initiative, Sleep
  Foundation, etc. Trusted but not peer-reviewed.
- **tier_3**: Widely-accepted parenting literature with clear sourcing —
  e.g., The Wonder Weeks (contested but widely referenced), Harvey Karp's
  work, etc. Always note when the evidence base is debated.

## Cross-domain tags — critical

Articles **must** be tagged with every domain they're relevant to, not
just the primary topic. This is what makes the correlation engine work.

Examples:
- An article about the 4-month sleep regression should have
  `domain_tags: ["sleep", "mood", "milestone"]` because the regression
  manifests across all three domains.
- An article about feeding and sleep in newborns should have
  `domain_tags: ["feed_breast", "feed_bottle", "sleep"]`.
- An article about post-vaccination behavior should have
  `domain_tags: ["vaccine", "mood", "sleep"]`.

If an article only has one domain tag, ask yourself whether it truly has
no relevance to other domains. Most infant health and development topics
cross boundaries.

## Valid domain tags

These match the activity domains in the data model:

`sleep`, `feed_breast`, `feed_bottle`, `feed_solid`, `pump`, `diaper`,
`mood`, `health`, `medication`, `vaccine`, `milestone`, `growth`,
`environment`, `teething`, `disruption`, `note`

## Adding new articles

1. Find a credible, open source (prefer tier_1 or tier_2).
2. Read the source carefully and distill the key points relevant to
   parents of 0-18 month olds.
3. Write the article in warm, non-prescriptive language. Always cite
   the source. When research is contested, say so.
4. Tag with the appropriate credibility tier and **all** relevant
   domain tags.
5. Set `last_verified` to today's date.
6. Name the file `slug.md` where slug matches the frontmatter slug.
