import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme.dart';
import '../../../shared/widgets/gradient_text.dart';
import '../../home/providers/home_provider.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.black,
      body: CustomScrollView(
        slivers: [
          // Header with gradient
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(gradient: AppColors.gradient),
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 20,
                left: 20, right: 20, bottom: 28,
              ),
              child: profile.when(
                data: (p) => Row(
                  children: [
                    Container(
                      width: 72, height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.2),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Center(
                        child: Text(
                          p?.name.isNotEmpty == true ? p!.name[0].toUpperCase() : 'S',
                          style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p?.name ?? 'Sakhi', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                          Text(
                            '${p?.city ?? 'India'} · ${p?.age ?? '--'} years',
                            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.4)),
                      ),
                      child: const Text('Edit', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                loading: () => const SizedBox(height: 72),
                error: (_, __) => const SizedBox(height: 72),
              ),
            ).animate().fadeIn(duration: 400.ms),
          ),

          // Health Profile
          SliverToBoxAdapter(
            child: _Section(
              title: 'HEALTH PROFILE',
              children: [
                _ProfileRow(icon: '🌸', title: 'Period Health', sub: '28-day cycle · Regular'),
                _ProfileRow(icon: '🧠', title: 'Mental Health Focus', sub: 'Stress management, mindfulness'),
                _ProfileRow(icon: '🥗', title: 'Nutrition Goals', sub: 'Balanced diet · 1800 kcal'),
              ],
            ).animate(delay: 100.ms).fadeIn(),
          ),

          // Settings
          SliverToBoxAdapter(
            child: _Section(
              title: 'SETTINGS',
              children: [
                _ProfileRow(icon: '🔔', title: 'Notifications', sub: 'Daily reminders on'),
                _ProfileRow(icon: '🌐', title: 'Language', sub: 'English'),
                _ProfileRow(icon: '🔐', title: 'Privacy & Data', sub: 'Your data is secure'),
              ],
            ).animate(delay: 200.ms).fadeIn(),
          ),

          // Disclaimer
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1a0011),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.hotPink.withOpacity(0.3)),
                ),
                child: const Text(
                  '⚕️ Medical Disclaimer: CAVA provides wellness information for general guidance only. Always consult a qualified healthcare professional for medical advice, diagnosis, or treatment.',
                  style: TextStyle(color: AppColors.lightPink, fontSize: 11, height: 1.6),
                ),
              ).animate(delay: 300.ms).fadeIn(),
            ),
          ),

          // Sign out
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: GestureDetector(
                onTap: () => ref.read(authNotifierProvider.notifier).signOut(),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.black2,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: const Center(
                    child: Text('Sign Out', style: TextStyle(color: Colors.redAccent, fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
              ).animate(delay: 350.ms).fadeIn(),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: AppColors.lightPink, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
        const SizedBox(height: 12),
        ...children,
      ],
    ),
  );
}

class _ProfileRow extends StatelessWidget {
  final String icon;
  final String title;
  final String sub;

  const _ProfileRow({required this.icon, required this.title, required this.sub});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: AppColors.black2,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: AppColors.hotPink.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(child: Text(icon, style: const TextStyle(fontSize: 18))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
              Text(sub, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            ],
          ),
        ),
        const Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
      ],
    ),
  );
}
