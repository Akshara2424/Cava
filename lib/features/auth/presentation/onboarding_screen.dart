import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../providers/auth_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  final _selectedConditions = <String>{};
  final _selectedGoals = <String>{};

  static const _conditions = ['🌸 Period Health', '✨ Skincare', '🧠 Mental Health', '🥗 Nutrition', '💪 Fitness', '😴 Sleep', '🌿 Digestion', '❤️ Heart Health'];
  static const _goals = ['Track my cycle', 'Improve my skin', 'Manage stress', 'Eat healthier', 'Sleep better', 'Stay fit', 'Build habits'];

  @override
  void dispose() {
    _pageController.dispose();
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _cityCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
      setState(() => _currentPage++);
    } else {
      _submitOnboarding();
    }
  }

  Future<void> _submitOnboarding() async {
    final notifier = ref.read(authNotifierProvider.notifier);
    await notifier.signUp(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      name: _nameCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text),
      city: _cityCtrl.text.trim(),
      healthConditions: _selectedConditions.toList(),
      goals: _selectedGoals.toList(),
    );
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Column(
        children: [
          // Header
          Container(
            decoration: const BoxDecoration(gradient: AppColors.gradient),
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16, left: 24, right: 24, bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Step ${_currentPage + 1} of 3',
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 1),
                ),
                const SizedBox(height: 6),
                Text(
                  ['Tell us about yourself ✨', 'Your health focus areas 🌸', 'Create your account 🔐'][_currentPage],
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Row(
                  children: List.generate(3, (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(right: 6),
                    height: 4,
                    width: i == _currentPage ? 32 : 24,
                    decoration: BoxDecoration(
                      color: i <= _currentPage ? Colors.white : Colors.white.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  )),
                ),
              ],
            ),
          ),

          // Pages
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [_page1(), _page2(), _page3()],
            ),
          ),

          // Footer
          Padding(
            padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.of(context).padding.bottom + 16),
            child: GradientButton(
              label: _currentPage == 2 ? 'Start your journey →' : 'Continue →',
              onTap: _nextPage,
            ),
          ),
        ],
      ),
    );
  }

  Widget _page1() => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field('Your Name', _nameCtrl, hint: 'What should CAVA call you?'),
        _field('Age', _ageCtrl, hint: 'Your age', type: TextInputType.number),
        _field('City', _cityCtrl, hint: 'Where are you based?'),
      ],
    ),
  );

  Widget _page2() => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Health Focus Areas'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: _conditions.map((c) => _Chip(
            label: c,
            selected: _selectedConditions.contains(c),
            onTap: () => setState(() => _selectedConditions.contains(c) ? _selectedConditions.remove(c) : _selectedConditions.add(c)),
          )).toList(),
        ),
        const SizedBox(height: 24),
        _label('Your Goals'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: _goals.map((g) => _Chip(
            label: g,
            selected: _selectedGoals.contains(g),
            onTap: () => setState(() => _selectedGoals.contains(g) ? _selectedGoals.remove(g) : _selectedGoals.add(g)),
          )).toList(),
        ),
      ],
    ),
  );

  Widget _page3() => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        _field('Email', _emailCtrl, hint: 'your@email.com', type: TextInputType.emailAddress),
        _field('Password', _passwordCtrl, hint: 'Min 8 characters', obscure: true),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.hotPink.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.hotPink.withOpacity(0.3)),
          ),
          child: const Text(
            '🔐 Your data is private and encrypted. CAVA never shares your health information with anyone.',
            style: TextStyle(color: AppColors.lightPink, fontSize: 12, height: 1.6),
          ),
        ),
      ],
    ),
  );

  Widget _field(String label, TextEditingController ctrl, {String? hint, TextInputType? type, bool obscure = false}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(label),
      const SizedBox(height: 8),
      TextField(
        controller: ctrl,
        keyboardType: type,
        obscureText: obscure,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(hintText: hint),
      ),
      const SizedBox(height: 20),
    ],
  );

  Widget _label(String text) => Text(
    text.toUpperCase(),
    style: const TextStyle(color: AppColors.lightPink, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8),
  );
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.gradient : null,
          color: selected ? null : AppColors.black2,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? Colors.transparent : AppColors.hotPink.withOpacity(0.4)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.gray,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
