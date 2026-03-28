import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme.dart';
import '../../../shared/widgets/cava_card.dart';
import '../providers/tracking_provider.dart';

class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({super.key});

  static const _trackers = [
    _TrackerMeta(type: 'period', emoji: '🌸', label: 'Cycle', value: 'Day 14', sub: 'Follicular phase', gradient: AppColors.periodGrad),
    _TrackerMeta(type: 'mood', emoji: '😊', label: 'Mood', value: 'Happy', sub: 'Tap to update', gradient: AppColors.moodGrad),
    _TrackerMeta(type: 'water', emoji: '💧', label: 'Water', value: '5.5L', sub: 'Goal: 8L', gradient: AppColors.waterGrad),
    _TrackerMeta(type: 'sleep', emoji: '😴', label: 'Sleep', value: '7h', sub: 'Recommended: 8h', gradient: AppColors.sleepGrad),
    _TrackerMeta(type: 'skin', emoji: '✨', label: 'Skin', value: 'Glowing', sub: '3-step done ✓', gradient: AppColors.skinGrad),
    _TrackerMeta(type: 'calories', emoji: '🥗', label: 'Calories', value: '1,400', sub: 'Goal: 1,800 kcal', gradient: AppColors.caloriesGrad),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  const Text('Wellness Tracker', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('Log your health journey 📊', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14)),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms),
          ),

          // Section label
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Text("TODAY'S LOG", style: TextStyle(color: AppColors.gray, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
            ),
          ),

          // Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.25,
              children: _trackers.asMap().entries.map((e) => _TrackerCard(
                meta: e.value,
                onTap: () => _showLogSheet(context, ref, e.value),
              ).animate(delay: (50 * e.key).ms).fadeIn().scale(begin: const Offset(0.95, 0.95))).toList(),
            ),
          ),

          // AI Insight Banner
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            sliver: SliverToBoxAdapter(
              child: CavaCard(
                child: Row(
                  children: [
                    const Text('🤖', style: TextStyle(fontSize: 32)),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("CAVA's Insight", style: TextStyle(color: AppColors.hotPink, fontSize: 13, fontWeight: FontWeight.w700)),
                          SizedBox(height: 4),
                          Text(
                            'Your hydration is at 69% — try keeping a water bottle visible at your desk! Sleep is great. You\'re doing amazing! 🌟',
                            style: TextStyle(color: AppColors.gray, fontSize: 13, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate(delay: 350.ms).fadeIn(),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  void _showLogSheet(BuildContext context, WidgetRef ref, _TrackerMeta meta) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _LogSheet(meta: meta),
    );
  }
}

class _TrackerCard extends StatelessWidget {
  final _TrackerMeta meta;
  final VoidCallback onTap;

  const _TrackerCard({required this.meta, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.black2,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.hotPink.withOpacity(0.2)),
        ),
        child: Stack(
          children: [
            // Top accent line
            Positioned(
              top: 0, left: 0, right: 0,
              child: Container(
                height: 3,
                decoration: BoxDecoration(
                  gradient: meta.gradient,
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 4),
                Text(meta.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(height: 6),
                Text(meta.label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                Text(meta.value, style: const TextStyle(color: AppColors.lightPink, fontSize: 20, fontWeight: FontWeight.w700)),
                Text(meta.sub, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LogSheet extends StatefulWidget {
  final _TrackerMeta meta;
  const _LogSheet({required this.meta});

  @override
  State<_LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends State<_LogSheet> {
  int _selectedMood = 2;
  final _notesCtrl = TextEditingController();
  double _waterValue = 5.5;
  double _sleepValue = 7;

  static const _moods = ['😢', '😐', '😊', '😄', '🤩'];
  static const _moodLabels = ['Sad', 'Meh', 'Good', 'Great', 'Amazing'];

  @override
  void dispose() { _notesCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.black2,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.black3, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),

          Row(
            children: [
              Text(widget.meta.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Text(
                'Log ${widget.meta.label}',
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (widget.meta.type == 'mood') _moodSelector(),
          if (widget.meta.type == 'water') _sliderField('Water (L)', _waterValue, 0, 10, (v) => setState(() => _waterValue = v)),
          if (widget.meta.type == 'sleep') _sliderField('Hours slept', _sleepValue, 0, 12, (v) => setState(() => _sleepValue = v)),

          const Text('NOTES', style: TextStyle(color: AppColors.lightPink, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
          const SizedBox(height: 8),
          TextField(
            controller: _notesCtrl,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'How are you feeling? (optional)'),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Save Entry ✓'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moodSelector() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('HOW ARE YOU FEELING?', style: TextStyle(color: AppColors.lightPink, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
      const SizedBox(height: 12),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(5, (i) => GestureDetector(
          onTap: () => setState(() => _selectedMood = i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _selectedMood == i ? AppColors.hotPink.withOpacity(0.15) : AppColors.black,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _selectedMood == i ? AppColors.hotPink : AppColors.black3),
            ),
            child: Column(
              children: [
                Text(_moods[i], style: const TextStyle(fontSize: 24)),
                const SizedBox(height: 4),
                Text(_moodLabels[i], style: TextStyle(color: _selectedMood == i ? AppColors.hotPink : AppColors.muted, fontSize: 9, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        )),
      ),
      const SizedBox(height: 20),
    ],
  );

  Widget _sliderField(String label, double value, double min, double max, ValueChanged<double> onChange) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(color: AppColors.lightPink, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
          Text(value.toStringAsFixed(1), style: const TextStyle(color: AppColors.hotPink, fontSize: 18, fontWeight: FontWeight.w700)),
        ],
      ),
      SliderTheme(
        data: SliderThemeData(
          activeTrackColor: AppColors.hotPink,
          inactiveTrackColor: AppColors.black3,
          thumbColor: AppColors.hotPink,
          overlayColor: AppColors.hotPink.withOpacity(0.2),
        ),
        child: Slider(value: value, min: min, max: max, divisions: (max - min).toInt() * 2, onChanged: onChange),
      ),
      const SizedBox(height: 16),
    ],
  );
}

class _TrackerMeta {
  final String type;
  final String emoji;
  final String label;
  final String value;
  final String sub;
  final LinearGradient gradient;

  const _TrackerMeta({
    required this.type,
    required this.emoji,
    required this.label,
    required this.value,
    required this.sub,
    required this.gradient,
  });
}
