import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme.dart';
import '../../../shared/widgets/gradient_text.dart';
import '../../../shared/widgets/cava_card.dart';
import '../../../shared/widgets/tracker_ring.dart';
import '../providers/home_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final insights = ref.watch(dailyInsightProvider);

    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 16,
                    left: 20, right: 20, bottom: 20,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(),
                              style: const TextStyle(color: AppColors.lightPink, fontSize: 13, fontWeight: FontWeight.w500, letterSpacing: 0.5),
                            ),
                            const SizedBox(height: 4),
                            profile.when(
                              data: (p) => Row(
                                children: [
                                  const Text('Hey, ', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
                                  GradientText(p?.name ?? 'Sakhi', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                                  const Text(' 👋', style: TextStyle(fontSize: 24)),
                                ],
                              ),
                              loading: () => const SizedBox(height: 32),
                              error: (_, __) => const Text('Hey, Sakhi 👋', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.go('/profile'),
                        child: Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            gradient: AppColors.gradient,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: AppColors.hotPink.withOpacity(0.4), blurRadius: 12)],
                          ),
                          child: const Center(child: Text('P', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18))),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1),
              ),

              // Daily Insight Card
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverToBoxAdapter(
                  child: CavaCard(
                    showGlow: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(gradient: AppColors.gradient, borderRadius: BorderRadius.circular(20)),
                          child: const Text('✨ Today\'s Insight', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                        ),
                        const SizedBox(height: 10),
                        insights.when(
                          data: (text) => Text(text, style: const TextStyle(color: AppColors.gray, fontSize: 14, height: 1.6)),
                          loading: () => const Text('Loading your daily insight...', style: TextStyle(color: AppColors.muted, fontSize: 14)),
                          error: (_, __) => const Text(
                            'Your cycle is in the follicular phase — energy is rising! Great day to tackle new goals. 🌸',
                            style: TextStyle(color: AppColors.gray, fontSize: 14, height: 1.6),
                          ),
                        ),
                      ],
                    ),
                  ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.1),
                ),
              ),

              // Trackers Section
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
                      child: Text('YOUR TRACKERS', style: TextStyle(color: AppColors.gray, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
                    ),
                    SizedBox(
                      height: 130,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          _TrackerWidget(label: '🌸 Cycle', value: 'Day', unit: '14', progress: 0.5, gradient: AppColors.periodGrad),
                          _TrackerWidget(label: '💫 Mood', value: '😊', unit: 'Good', progress: 0.75, gradient: AppColors.moodGrad),
                          _TrackerWidget(label: '💧 Water', value: '5.5', unit: '/ 8L', progress: 0.69, gradient: AppColors.waterGrad),
                          _TrackerWidget(label: '😴 Sleep', value: '7h', unit: 'sleep', progress: 0.87, gradient: AppColors.sleepGrad),
                          _TrackerWidget(label: '🥗 Calories', value: '1.4k', unit: 'kcal', progress: 0.77, gradient: AppColors.caloriesGrad),
                        ],
                      ),
                    ),
                  ],
                ).animate(delay: 200.ms).fadeIn(),
              ),

              // Quick Actions
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('QUICK ACTIONS', style: TextStyle(color: AppColors.gray, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
                      const SizedBox(height: 12),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.5,
                        children: [
                          _ActionCard(icon: '💬', label: 'Chat with CAVA', sub: 'AI guidance', onTap: () => context.go('/chat')),
                          _ActionCard(icon: '📊', label: 'Log Today', sub: 'Track wellness', onTap: () => context.go('/track')),
                          _ActionCard(icon: '🌺', label: 'Explore', sub: 'Curated for you', onTap: () => context.go('/explore')),
                          _ActionCard(icon: '🔮', label: 'Cycle Prediction', sub: 'Next: ~16 days', onTap: () {}),
                        ],
                      ),
                    ],
                  ).animate(delay: 300.ms).fadeIn(),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 110)),
            ],
          ),

          // FAB
          Positioned(
            right: 20, bottom: 90,
            child: GestureDetector(
              onTap: () => context.go('/chat'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: [BoxShadow(color: AppColors.hotPink.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 6))],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text('Talk to CAVA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                  ],
                ),
              ),
            ).animate(delay: 500.ms).fadeIn().slideX(begin: 0.2),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning ☀️';
    if (hour < 17) return 'Good afternoon 🌤️';
    return 'Good evening 🌙';
  }
}

class _TrackerWidget extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final double progress;
  final LinearGradient gradient;

  const _TrackerWidget({
    required this.label,
    required this.value,
    required this.unit,
    required this.progress,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.black2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.hotPink.withOpacity(0.25)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TrackerRing(progress: progress, label: label, value: value, unit: unit, gradient: gradient, size: 64),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: AppColors.gray, fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String icon;
  final String label;
  final String sub;
  final VoidCallback onTap;

  const _ActionCard({required this.icon, required this.label, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.black2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.hotPink.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                Text(sub, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
