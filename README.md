# Lullaby

Lullaby is a mobile app for parents of babies aged 0-18 months that combines fast activity logging with cross-domain correlation insights. Unlike existing baby trackers that log everything but only analyze sleep in isolation, Lullaby treats your baby's entire life — feeds, sleep, diapers, mood, vaccines, milestones, solids, illness, and more — as one connected dataset and surfaces the patterns that span across domains, paired with cited guidance from credible open sources.

## Getting started

### Prerequisites

- Node.js 20+
- npm 10+
- Expo CLI (`npx expo`)
- A Supabase project (for database and auth)
- An Anthropic API key (for insight generation)

### Setup

```bash
# Install all dependencies from the repo root
npm install

# Copy environment variables for the API
cp apps/api/.env.example apps/api/.env
# Then fill in your Supabase and Anthropic credentials
```

### Running the API

```bash
cd apps/api
npm run dev
# Server starts on http://localhost:3000
# Health check: GET http://localhost:3000/health
```

### Running the mobile app

```bash
cd apps/mobile
npx expo start
# Scan the QR code with Expo Go, or press 'i' for iOS / 'a' for Android simulator
```

### Running tests

```bash
cd apps/api
npm run test
```

## Monorepo structure

```
lullaby/
├── CLAUDE.md                          # Product context, principles, and architecture
├── README.md                          # This file
├── package.json                       # Workspace root
├── apps/
│   ├── api/                           # Fastify + TypeScript backend
│   │   ├── src/
│   │   │   ├── config/                # Environment config (Zod-validated)
│   │   │   ├── routes/                # Fastify route handlers
│   │   │   ├── services/              # Business logic (Supabase client, etc.)
│   │   │   ├── types/                 # TypeScript types and Zod schemas
│   │   │   └── prompts/               # LLM prompt templates
│   │   └── supabase/migrations/       # Database migrations
│   └── mobile/                        # Expo + React Native app
│       ├── app/                       # expo-router screens
│       └── src/theme/                 # Design tokens (colors, spacing, typography)
└── content/
    └── knowledge-base/                # Curated, cited guidance articles
```

## Product context

See [CLAUDE.md](./CLAUDE.md) for the full product definition, design principles, architecture decisions, data model, and scope guardrails.
