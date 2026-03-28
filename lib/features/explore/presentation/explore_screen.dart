import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _activeTab = 0;

  static const _tabs = ['All', 'Period', 'Skincare', 'Mind', 'Nutrition'];

  static const _articles = [
    _Article(
      category: 'Period Health',
      title: 'Understanding Your Cycle Phases',
      description: 'Learn how each phase affects your energy, mood, and productivity — and how to optimize your life around your cycle.',
      emoji: '🌸',
      bgStart: Color(0xFF1a0011),
      bgEnd: Color(0xFF3d0028),
      readTime: '5 min',
      tag: 'Period',
    ),
    _Article(
      category: 'Mental Wellness',
      title: '5-Minute Stress Relief Techniques',
      description: 'Science-backed breathing and mindfulness exercises Indian women swear by for instant calm and clarity.',
      emoji: '🧠',
      bgStart: Color(0xFF001a1a),
      bgEnd: Color(0xFF003d3d),
      readTime: '3 min',
      tag: 'Mind',
    ),
    _Article(
      category: 'Skincare',
      title: 'Ayurvedic Skincare for Indian Skin',
      description: 'Ancient ingredients like turmeric, rose water, and neem — modernized into a daily skincare ritual that actually works.',
      emoji: '✨',
      bgStart: Color(0xFF1a1100),
      bgEnd: Color(0xFF3d2800),
      readTime: '4 min',
      tag: 'Skincare',
    ),
    _Article(
      category: 'Nutrition',
      title: 'Iron-Rich Indian Foods for Your Cycle',
      description: 'Combat period fatigue with these delicious desi foods. Rajma, palak, and jaggery — your cycle\'s best friends.',
      emoji: '🥗',
      bgStart: Color(0xFF001100),
      bgEnd: Color(0xFF003300),
      readTime: '4 min',
      tag: 'Nutrition',
    ),
    _Article(
      category: 'Period Health',
      title: 'PCOS: Signs, Causes & Management',
      description: 'PCOS affects 1 in 5 Indian women. Understand the symptoms, get diagnosed early, and manage it holistically.',
      emoji: '🌺',
      bgStart: Color(0xFF1a0011),
      bgEnd: Color(0xFF3d0028),
      readTime: '7 min',
      tag: 'Period',
    ),
    _Article(
      category: 'Skincare',
      title: 'The Right Sunscreen for Indian Skin',
      description: 'SPF is non-negotiable. We break down which formulas work best for oily, dry, and combination Indian skin types.',
      emoji: '☀️',
      bgStart: Color(0xFF1a1100),
      bgEnd: Color(0xFF3d2800),
      readTime: '3 min',
      tag: 'Skincare',
    ),
  ];

  List<_Article> get _filtered => _activeTab == 0
      ? _articles
      : _articles.where((a) => a.tag == _tabs[_activeTab]).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16, left: 20, right: 20, bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Explore ✨', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
                  Text('Curated just for you', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14)),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms),
          ),

          // Tabs
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _tabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => setState(() => _activeTab = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: i == _activeTab ? AppColors.gradient : null,
                      color: i == _activeTab ? null : AppColors.black2,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: i == _activeTab ? Colors.transparent : Colors.white.withOpacity(0.1),
                      ),
                    ),
                    child: Text(
                      _tabs[i],
                      style: TextStyle(
                        color: i == _activeTab ? Colors.white : AppColors.muted,
                        fontSize: 13, fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 100.ms),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // Articles
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.separated(
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: _filtered.length,
              itemBuilder: (_, i) => _ArticleCard(article: _filtered[i])
                  .animate(delay: (60 * i).ms)
                  .fadeIn()
                  .slideY(begin: 0.1),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  final _Article article;
  const _ArticleCard({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.black2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.hotPink.withOpacity(0.2)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero area
          Container(
            height: 130,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [article.bgStart, article.bgEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Text(article.emoji, style: const TextStyle(fontSize: 60)),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(gradient: AppColors.gradient, borderRadius: BorderRadius.circular(20)),
                  child: Text(article.category, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                ),
                const SizedBox(height: 10),
                Text(article.title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(article.description, style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, color: AppColors.lightPink, size: 14),
                    const SizedBox(width: 4),
                    Text('${article.readTime} read', style: const TextStyle(color: AppColors.lightPink, fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Article {
  final String category;
  final String title;
  final String description;
  final String emoji;
  final Color bgStart;
  final Color bgEnd;
  final String readTime;
  final String tag;

  const _Article({
    required this.category, required this.title, required this.description,
    required this.emoji, required this.bgStart, required this.bgEnd,
    required this.readTime, required this.tag,
  });
}
