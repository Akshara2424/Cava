-- ═══════════════════════════════════════════════════════════
--  CAVA – Supabase Initial Migration
--  Run with: supabase db push
-- ═══════════════════════════════════════════════════════════

-- Enable pgvector for RAG embeddings
CREATE EXTENSION IF NOT EXISTS vector;

-- ─── Tables ────────────────────────────────────────────────

-- User profiles (extends auth.users)
CREATE TABLE IF NOT EXISTS profiles (
  user_id          UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name             TEXT NOT NULL DEFAULT 'Sakhi',
  age              INTEGER CHECK (age BETWEEN 13 AND 120),
  city             TEXT,
  health_conditions JSONB NOT NULL DEFAULT '[]',
  goals            JSONB NOT NULL DEFAULT '[]',
  language         TEXT NOT NULL DEFAULT 'en' CHECK (language IN ('en', 'hi')),
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Chat threads
CREATE TABLE IF NOT EXISTS chats (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  title        TEXT NOT NULL,
  category     TEXT NOT NULL DEFAULT 'general'
               CHECK (category IN ('period','skincare','mental_health','nutrition','fitness','general')),
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Individual messages within a chat
CREATE TABLE IF NOT EXISTS messages (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  chat_id      UUID NOT NULL REFERENCES chats(id) ON DELETE CASCADE,
  user_id      UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role         TEXT NOT NULL CHECK (role IN ('user', 'ai')),
  content      TEXT NOT NULL,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Tracker definitions (period, mood, water, etc.)
CREATE TABLE IF NOT EXISTS trackers (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name         TEXT NOT NULL,
  type         TEXT NOT NULL
               CHECK (type IN ('period','mood','skincare','calories','water','sleep','digestion','custom')),
  config       JSONB NOT NULL DEFAULT '{}',
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Daily log entries per tracker
CREATE TABLE IF NOT EXISTS tracker_entries (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tracker_id   UUID NOT NULL REFERENCES trackers(id) ON DELETE CASCADE,
  user_id      UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  value        JSONB NOT NULL,
  date         DATE NOT NULL DEFAULT CURRENT_DATE,
  notes        TEXT,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (tracker_id, date)   -- one entry per tracker per day
);

-- RAG knowledge base (women's health documents)
CREATE TABLE IF NOT EXISTS knowledge_base (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  category     TEXT NOT NULL,
  title        TEXT NOT NULL,
  content      TEXT NOT NULL,
  embedding    vector(1536),   -- OpenAI ada-002 dimensions
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ─── Indexes ───────────────────────────────────────────────

CREATE INDEX IF NOT EXISTS idx_chats_user_id       ON chats(user_id);
CREATE INDEX IF NOT EXISTS idx_messages_chat_id    ON messages(chat_id);
CREATE INDEX IF NOT EXISTS idx_messages_user_id    ON messages(user_id);
CREATE INDEX IF NOT EXISTS idx_trackers_user_id    ON trackers(user_id);
CREATE INDEX IF NOT EXISTS idx_entries_tracker_id  ON tracker_entries(tracker_id);
CREATE INDEX IF NOT EXISTS idx_entries_user_date   ON tracker_entries(user_id, date);

-- IVFFlat index for fast vector similarity search
CREATE INDEX IF NOT EXISTS idx_knowledge_embedding
  ON knowledge_base USING ivfflat (embedding vector_cosine_ops)
  WITH (lists = 100);

-- ─── Row Level Security ────────────────────────────────────

ALTER TABLE profiles          ENABLE ROW LEVEL SECURITY;
ALTER TABLE chats             ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages          ENABLE ROW LEVEL SECURITY;
ALTER TABLE trackers          ENABLE ROW LEVEL SECURITY;
ALTER TABLE tracker_entries   ENABLE ROW LEVEL SECURITY;
ALTER TABLE knowledge_base    ENABLE ROW LEVEL SECURITY;

-- profiles: full access to own row
CREATE POLICY "profiles: own row" ON profiles
  FOR ALL USING (auth.uid() = user_id);

-- chats: own rows only
CREATE POLICY "chats: own rows" ON chats
  FOR ALL USING (auth.uid() = user_id);

-- messages: own rows only
CREATE POLICY "messages: own rows" ON messages
  FOR ALL USING (auth.uid() = user_id);

-- trackers: own rows only
CREATE POLICY "trackers: own rows" ON trackers
  FOR ALL USING (auth.uid() = user_id);

-- tracker_entries: own rows only
CREATE POLICY "entries: own rows" ON tracker_entries
  FOR ALL USING (auth.uid() = user_id);

-- knowledge_base: public read, admin-only write
CREATE POLICY "knowledge_base: public read" ON knowledge_base
  FOR SELECT USING (true);

-- ─── Triggers ──────────────────────────────────────────────

-- Auto-create profile when a new user signs up
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public AS $$
BEGIN
  INSERT INTO public.profiles (user_id, name)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data ->> 'name', 'Sakhi')
  )
  ON CONFLICT (user_id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- Auto-update updated_at on profiles
CREATE OR REPLACE FUNCTION touch_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

CREATE TRIGGER profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

-- ─── RAG Helper Function ───────────────────────────────────

-- Cosine similarity search over knowledge_base
CREATE OR REPLACE FUNCTION match_knowledge(
  query_embedding  vector(1536),
  match_threshold  FLOAT   DEFAULT 0.70,
  match_count      INT     DEFAULT 5
)
RETURNS TABLE (
  id          UUID,
  category    TEXT,
  title       TEXT,
  content     TEXT,
  similarity  FLOAT
)
LANGUAGE plpgsql AS $$
BEGIN
  RETURN QUERY
  SELECT
    kb.id,
    kb.category,
    kb.title,
    kb.content,
    1 - (kb.embedding <=> query_embedding) AS similarity
  FROM knowledge_base kb
  WHERE 1 - (kb.embedding <=> query_embedding) > match_threshold
  ORDER BY kb.embedding <=> query_embedding
  LIMIT match_count;
END;
$$;

-- ─── Seed: Knowledge Base ──────────────────────────────────
-- Embeddings will be generated separately via a seed script.
-- The content here is inserted first; embeddings are backfilled
-- by running: supabase functions invoke seed-embeddings

INSERT INTO knowledge_base (category, title, content) VALUES

('period', 'Menstrual Cycle Phases Overview',
'The menstrual cycle is divided into four phases. The menstrual phase (days 1–5) involves shedding of the uterine lining. The follicular phase (days 6–13) sees estrogen rise, energy increase, and mood improvement. Ovulation occurs around day 14 when a mature egg is released. The luteal phase (days 15–28) involves progesterone rise and potential PMS symptoms including bloating, mood swings, breast tenderness, and food cravings. Tracking these phases helps women predict symptoms and sync their lifestyle accordingly.'),

('period', 'Period Pain: Evidence-Based Management',
'Dysmenorrhea (period pain) affects 50–90% of menstruating women. Primary dysmenorrhea has no underlying cause; secondary is linked to conditions like endometriosis. Evidence-based treatments: NSAIDs (ibuprofen, naproxen) taken before pain onset are highly effective. Heat therapy provides comparable relief. Omega-3 fatty acids reduce prostaglandins causing cramps. Low-impact exercise like yoga, walking, and swimming helps via endorphin release. Red flags requiring medical evaluation: soaking one pad per hour for more than two hours, pain preventing daily activities, worsening pain over time.'),

('period', 'PCOS: Polycystic Ovary Syndrome in Indian Women',
'PCOS affects approximately 1 in 5 Indian women and is a leading cause of infertility. Key symptoms: irregular periods, excess androgen (acne, facial hair), polycystic ovaries on ultrasound. Diagnosis requires 2 of 3 Rotterdam criteria. Management includes: low glycemic index diet (reduces insulin resistance), regular exercise (150 min/week), weight management (even 5–10% weight loss restores ovulation). Metformin and hormonal contraceptives are medical options. Stress management is critical as cortisol worsens insulin resistance.'),

('skincare', 'Indian Skin: Types, Concerns & Routine',
'Indian skin spans Fitzpatrick types III–VI with unique needs. Common concerns: hyperpigmentation (melasma, post-inflammatory), oiliness in T-zone, sun damage. Evidence-based ingredients: Niacinamide (4–10%) reduces pores, regulates oil, and fades pigmentation. Vitamin C (10–15%) brightens and protects. SPF 30+ daily is essential — UV rays worsen pigmentation regardless of skin tone. Retinol improves texture and pigmentation but must be introduced slowly. Ayurvedic ingredients with evidence: Turmeric (anti-inflammatory), Rose water (soothing, anti-inflammatory), Neem (antimicrobial for acne).'),

('skincare', 'Hormonal Acne and Skincare',
'Hormonal acne in women typically appears along the jawline, chin, and cheeks. It correlates with the luteal phase of the menstrual cycle when progesterone spikes. Management: Salicylic acid (BHA) unclogs pores. Niacinamide reduces inflammation and sebum. Adapalene (topical retinoid) improves acne long-term. Avoid heavy, pore-clogging moisturizers. Dietary factors: high glycemic foods and dairy may worsen acne in some women. Stress management reduces cortisol-driven breakouts. If severe, consult a dermatologist for spironolactone or hormonal therapy.'),

('mental_health', 'Stress, Cortisol, and Women''s Health',
'Chronic stress elevates cortisol which disrupts the hypothalamic-pituitary-adrenal (HPA) axis. Effects on women: irregular menstrual cycles, worsened PMS, reduced fertility, hair loss, skin problems, weight gain around the abdomen. Evidence-based stress management techniques: Box breathing (4-4-4-4 count) activates the parasympathetic system within minutes. Progressive muscle relaxation reduces physical tension. Mindfulness-based stress reduction (MBSR) reduces cortisol by 20–30% over 8 weeks. Regular aerobic exercise is as effective as medication for mild anxiety. Sleep hygiene: 7–9 hours reduces cortisol and regulates appetite hormones.'),

('mental_health', 'Premenstrual Dysphoric Disorder (PMDD)',
'PMDD is a severe form of PMS affecting 3–8% of women. Symptoms appear 1–2 weeks before menstruation: severe depression, irritability, anxiety, mood swings that significantly impair daily functioning. Diagnosis requires symptoms to remit after menstruation begins. Evidence-based treatments: SSRIs (sertraline, fluoxetine) taken continuously or only during the luteal phase have strong evidence. Combined oral contraceptives (especially drospirenone-containing) are effective. Cognitive behavioural therapy (CBT) helps with symptom management. Track symptoms for 2–3 cycles before diagnosis.'),

('nutrition', 'Nutrition for Indian Women: Key Deficiencies',
'Indian women commonly have deficiencies in: Iron (41% anaemia prevalence — higher in menstruating and pregnant women), Vitamin D (80–90% deficiency in urban populations), Vitamin B12 (critical in vegetarians — only found in animal products), Calcium (especially post-35), Folate. Iron-rich Indian foods: palak (spinach) with lemon for absorption, rajma, chana, soybean, jaggery, ragi. Eat vitamin C alongside non-haeme iron. Vitamin D: 15–20 minutes sun exposure on arms and legs daily + fortified milk. B12 supplement essential for vegetarians. Ragi (finger millet) is exceptional for calcium.'),

('nutrition', 'Anti-Inflammatory Eating for PCOS and Hormonal Health',
'An anti-inflammatory diet helps manage PCOS, endometriosis, and PMS. Principles: choose low glycemic index carbohydrates (whole grains, dals, vegetables) over refined carbs. Omega-3 fatty acids (flaxseeds, walnuts, fatty fish) reduce inflammation. Avoid trans fats and excess refined sugar. Phytoestrogens in flaxseeds and soy support hormonal balance. Cruciferous vegetables (broccoli, cauliflower, cabbage) support oestrogen metabolism. Probiotics (curd, idli, dosa) support gut-hormone axis. Turmeric with black pepper is a powerful anti-inflammatory addition to meals.');

-- Note: Run the seed-embeddings Edge Function after this migration
-- to populate the embedding column for all knowledge_base rows.
