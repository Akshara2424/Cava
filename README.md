# CAVA – Your Bold AI Companion 🌸

> **Always There, Always Beautiful** — A production-ready AI wellness companion for Indian women.

<p align="center">
  <img src="docs/banner.png" alt="CAVA Banner" width="100%" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter" />
  <img src="https://img.shields.io/badge/Supabase-Backend-3ECF8E?logo=supabase" />
  <img src="https://img.shields.io/badge/Claude-AI-D97757?logo=anthropic" />
  <img src="https://img.shields.io/badge/Riverpod-State_Mgmt-0175C2" />
  <img src="https://img.shields.io/badge/License-MIT-pink" />
</p>

---

## What is CAVA?

CAVA is a full-stack Flutter + Supabase mobile app — an AI-powered "Sakhi" (best friend) for Indian women aged 18–45. Chat naturally about menstruation, skincare, mental health, nutrition, and life — and get personalized, evidence-based guidance powered by **Claude AI + RAG (Retrieval-Augmented Generation)**.

### ✨ Key Features

| Feature | Description |
|---|---|
| 💬 **AI Chat** | Real conversations with Claude AI, backed by a women's health knowledge base |
| 🌸 **Cycle Tracking** | Smart period tracking with phase predictions and insights |
| 📊 **Wellness Dashboard** | Live trackers for mood, water, sleep, calories, skin |
| 🔮 **Agentic AI** | AI can create trackers, log data, and take actions from chat |
| 🌺 **Explore** | Curated health articles and guides tailored for Indian women |
| 🔐 **Supabase Auth** | Email + Google sign-in with Row Level Security |
| 📡 **Real-time Sync** | Live dashboard updates via Supabase Realtime |
| 🌐 **Hindi/English** | Bilingual support |

### 🎨 Design

Bold black + pink gradient palette — luxurious, feminine, modern.

- Background: `#121212` deep black
- Accent: `#FF69B4` → `#FFB6C1` pink gradient
- Floating particles, breathing gradients, smooth animations

---

## 🏗️ Project Architecture

```
cava/
├── lib/
│   ├── main.dart                        # App entry point
│   ├── core/
│   │   ├── theme.dart                   # Colors, gradients, design system
│   │   ├── router.dart                  # GoRouter navigation
│   │   └── supabase_client.dart         # Supabase singleton
│   ├── features/
│   │   ├── auth/
│   │   │   ├── presentation/
│   │   │   │   ├── splash_screen.dart
│   │   │   │   └── onboarding_screen.dart
│   │   │   └── providers/
│   │   │       └── auth_provider.dart
│   │   ├── home/
│   │   │   ├── presentation/
│   │   │   │   └── home_screen.dart
│   │   │   └── providers/
│   │   │       └── home_provider.dart
│   │   ├── chat/
│   │   │   ├── presentation/
│   │   │   │   └── chat_screen.dart
│   │   │   └── providers/
│   │   │       └── chat_provider.dart
│   │   ├── tracking/
│   │   │   ├── presentation/
│   │   │   │   └── tracking_screen.dart
│   │   │   └── providers/
│   │   │       └── tracking_provider.dart
│   │   ├── explore/
│   │   │   └── presentation/
│   │   │       └── explore_screen.dart
│   │   ├── profile/
│   │   │   ├── presentation/
│   │   │   │   └── profile_screen.dart
│   │   │   └── providers/
│   │   │       └── profile_provider.dart
│   │   └── shell/
│   │       └── shell_screen.dart        # Bottom nav shell
│   └── shared/
│       ├── widgets/
│       │   ├── gradient_button.dart
│       │   ├── gradient_text.dart
│       │   ├── cava_card.dart
│       │   └── tracker_ring.dart
│       └── models/
│           ├── profile_model.dart
│           ├── chat_message_model.dart
│           └── tracker_model.dart
├── supabase/
│   ├── migrations/
│   │   └── 001_initial.sql              # Full DB schema + RLS + seed data
│   └── functions/
│       ├── retrieve-context/
│       │   └── index.ts                 # RAG retrieval Edge Function
│       └── chat-stream/
│           └── index.ts                 # Streaming chat Edge Function
├── assets/
│   ├── images/
│   ├── animations/
│   └── fonts/
├── docs/
│   └── architecture.md
├── .github/
│   └── workflows/
│       └── ci.yml
├── pubspec.yaml
├── .env.example
├── .gitignore
└── README.md
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`
- Supabase account → [supabase.com](https://supabase.com)
- Anthropic API key → [console.anthropic.com](https://console.anthropic.com)
- OpenAI API key (for embeddings) → [platform.openai.com](https://platform.openai.com)

---

### 1. Clone the repo

```bash
git clone https://github.com/YOUR_USERNAME/cava.git
cd cava
```

### 2. Set up Supabase

```bash
# Install Supabase CLI
npm install -g supabase

# Login
supabase login

# Link to your project
supabase link --project-ref YOUR_PROJECT_REF

# Run migrations (creates all tables, RLS, seed data)
supabase db push

# Deploy Edge Functions
supabase functions deploy retrieve-context
supabase functions deploy chat-stream

# Set secrets
supabase secrets set OPENAI_API_KEY=sk-...
supabase secrets set ANTHROPIC_API_KEY=sk-ant-...
```

### 3. Configure environment

```bash
cp .env.example .env
```

Edit `.env`:

```env
SUPABASE_URL=https://YOUR_PROJECT.supabase.co
SUPABASE_ANON_KEY=your_anon_key_here
ANTHROPIC_API_KEY=sk-ant-your_key_here
```

### 4. Install Flutter dependencies

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### 5. Run the app

```bash
# Android
flutter run -d android

# iOS
flutter run -d ios

# Web (limited features)
flutter run -d chrome
```

---

## 🗄️ Database Schema

```
profiles          → User identity & health info
chats             → Conversation threads
messages          → Individual chat messages (user + AI)
trackers          → User-created trackers (period, mood, etc.)
tracker_entries   → Daily log entries per tracker
knowledge_base    → RAG vector store (women's health docs)
```

All tables have **Row Level Security (RLS)** — users can only access their own data.

---

## 🤖 AI Architecture

```
User Message
     │
     ▼
[Embedding Generation]  ← OpenAI text-embedding-ada-002
     │
     ▼
[pgvector Search]       ← Cosine similarity on knowledge_base
     │
     ▼
[Context Assembly]      ← Top 3 relevant chunks
     │
     ▼
[Claude API Call]       ← claude-opus-4-20250514 with RAG context
     │
     ▼
[Agentic Tool Use]      ← Create tracker / log entry / fetch data
     │
     ▼
Streamed Response
```

---

## 🧰 Tech Stack

| Layer | Technology |
|---|---|
| **Frontend** | Flutter 3.x |
| **State Management** | Riverpod 2 + riverpod_generator |
| **Navigation** | GoRouter |
| **Backend** | Supabase (PostgreSQL + Auth + Realtime + Storage) |
| **AI / LLM** | Anthropic Claude (claude-opus-4-20250514) |
| **RAG Embeddings** | OpenAI text-embedding-ada-002 |
| **Vector Search** | pgvector (Supabase) |
| **Edge Functions** | Deno (TypeScript) |
| **Local Cache** | Hive |
| **Animations** | flutter_animate + lottie |
| **Charts** | fl_chart |
| **Fonts** | Poppins (Google Fonts) |

---

## 📱 Screenshots

| Splash | Home | Chat | Tracking | Explore |
|---|---|---|---|---|
| *(Add screenshots)* | *(Add screenshots)* | *(Add screenshots)* | *(Add screenshots)* | *(Add screenshots)* |

---

## 🔐 Privacy & Security

- All user data isolated by Row Level Security
- No data sharing with third parties
- AI responses include medical disclaimer
- Passwords hashed by Supabase Auth (bcrypt)
- API keys never stored client-side (use Edge Functions)

> **Medical Disclaimer:** CAVA provides wellness information for general guidance only. Always consult a qualified healthcare professional for medical advice, diagnosis, or treatment.

---

## 🤝 Contributing

1. Fork the repo
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Commit changes: `git commit -m 'feat: add your feature'`
4. Push: `git push origin feature/your-feature`
5. Open a Pull Request

---

## 📄 License

MIT License — see [LICENSE](LICENSE) for details.

---

<p align="center">Made with 💖 for Indian women everywhere</p>
