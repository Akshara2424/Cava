# CAVA – Technical Architecture

## System Overview

```
┌─────────────────────────────────────────────────────────┐
│                     Flutter App                          │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌────────┐  │
│  │  Splash  │  │  Home    │  │  Chat    │  │ Track  │  │
│  │ Onboard  │  │Dashboard │  │  Screen  │  │ Screen │  │
│  └──────────┘  └──────────┘  └──────────┘  └────────┘  │
│                                                          │
│  ┌──────────────────────────────────────────────────┐    │
│  │            Riverpod State Layer                  │    │
│  │  authProvider · chatProvider · trackingProvider  │    │
│  └──────────────────────────────────────────────────┘    │
│                                                          │
│  ┌──────────────────────────────────────────────────┐    │
│  │         Supabase Flutter SDK                     │    │
│  │  Auth · Realtime · Database · Edge Functions     │    │
│  └──────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────┘
                          │  HTTPS
                          ▼
┌─────────────────────────────────────────────────────────┐
│                  Supabase (Backend)                      │
│                                                          │
│  ┌────────────┐  ┌─────────────┐  ┌─────────────────┐  │
│  │ PostgreSQL │  │    Auth     │  │    Realtime     │  │
│  │  + RLS     │  │  (email /   │  │  (subscriptions)│  │
│  │  Tables:   │  │   Google)   │  │                 │  │
│  │  profiles  │  └─────────────┘  └─────────────────┘  │
│  │  chats     │                                          │
│  │  messages  │  ┌─────────────────────────────────┐    │
│  │  trackers  │  │       Edge Functions (Deno)     │    │
│  │  entries   │  │  ┌──────────────────────────┐   │    │
│  │  knowledge │  │  │   retrieve-context       │   │    │
│  │    _base   │  │  │  (query → embedding →    │   │    │
│  │  (vector)  │  │  │   pgvector search)       │   │    │
│  └────────────┘  │  └──────────────────────────┘   │    │
│                  │  ┌──────────────────────────┐   │    │
│                  │  │   chat-stream            │   │    │
│                  │  │  (RAG + Claude + stream) │   │    │
│                  │  └──────────────────────────┘   │    │
│                  └─────────────────────────────────┘    │
└─────────────────────────────────────────────────────────┘
                          │
             ┌────────────┼──────────────┐
             ▼            ▼              ▼
     ┌──────────────┐  ┌──────────┐  ┌──────────────┐
     │  Anthropic   │  │ OpenAI   │  │  Google Auth │
     │  Claude API  │  │  Embeddings│  │   OAuth 2.0 │
     │ (LLM chat)   │  │  (ada-002) │  │             │
     └──────────────┘  └──────────┘  └──────────────┘
```

## AI / RAG Pipeline

```
User Message
     │
     ▼
[1. Embed Query]
OpenAI text-embedding-ada-002
     │
     ▼
[2. Vector Search]
pgvector cosine similarity on knowledge_base
threshold: 0.72 · top-k: 3
     │
     ▼
[3. Assemble Context]
Concatenate matched document chunks
     │
     ▼
[4. Claude API Call]
claude-opus-4-20250514
system: CAVA persona prompt
user: [RAG context] + [user message]
history: last N turns
     │
     ▼
[5. Stream Response]
Server-sent events → Flutter UI
     │
     ▼
[6. Persist]
Insert message row in Supabase
```

## Database Schema (ER)

```
auth.users (Supabase built-in)
     │ 1:1
     ▼
profiles
  user_id PK
  name, age, city
  health_conditions (jsonb)
  goals (jsonb)
  language

     │ 1:N
     ▼
chats
  id PK
  user_id FK
  title, category

     │ 1:N
     ▼
messages
  id PK
  chat_id FK
  user_id FK
  role (user|ai)
  content

auth.users
     │ 1:N
     ▼
trackers
  id PK
  user_id FK
  name, type, config

     │ 1:N
     ▼
tracker_entries
  id PK
  tracker_id FK
  user_id FK
  value (jsonb)
  date, notes

knowledge_base (no FK – admin managed)
  id PK
  category, title, content
  embedding (vector 1536)
```

## State Management (Riverpod)

| Provider | Type | Purpose |
|---|---|---|
| `routerProvider` | `@riverpod GoRouter` | Navigation + auth redirect |
| `authStateProvider` | `StreamProvider` | Supabase auth stream |
| `currentUserProvider` | `Provider` | Current auth user |
| `authNotifierProvider` | `@riverpod Notifier` | sign up / in / out |
| `profileProvider` | `@riverpod FutureProvider` | Fetch user profile |
| `dailyInsightProvider` | `@riverpod FutureProvider` | AI daily insight |
| `messagesProvider` | `StateProvider` | In-memory chat messages |
| `isTypingProvider` | `StateProvider` | Typing indicator |
| `currentChatIdProvider` | `StateProvider` | Active chat thread |
| `chatNotifierProvider` | `@riverpod Notifier` | Send message, RAG, Claude |
| `userTrackersProvider` | `@riverpod FutureProvider` | Fetch user trackers |
| `todayEntriesProvider` | `@riverpod FutureProvider` | Today's log entries |
| `trackingNotifierProvider` | `@riverpod Notifier` | Log entry, create tracker |

## Folder Structure Rationale

The project follows **feature-first** architecture:

- `lib/core/` — shared infrastructure (theme, router, Supabase client)
- `lib/features/<name>/` — each feature owns its presentation + providers
- `lib/shared/` — reusable widgets and data models used across features
- `supabase/` — SQL migrations and Edge Functions co-located with the app
- `docs/` — technical documentation
- `.github/workflows/` — CI/CD pipelines

This structure scales well: adding a new feature means adding a new folder under `features/` without touching existing code.
