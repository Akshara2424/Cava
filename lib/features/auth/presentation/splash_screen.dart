import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme.dart';
import '../../../shared/widgets/gradient_text.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _breathController;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;
    final session = Supabase.instance.client.auth.currentSession;
    context.go(session != null ? '/home' : '/onboarding');
  }

  @override
  void dispose() {
    _breathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse rings
          ...List.generate(3, (i) => _PulseRing(delay: i * 1000)),

          // Floating particles
          ...List.generate(14, (i) => _Particle(seed: i)),

          // Content
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _breathController,
                builder: (_, child) => Transform.scale(
                  scale: 1.0 + _breathController.value * 0.04,
                  child: child,
                ),
                child: GradientText(
                  'CAVA',
                  style: const TextStyle(fontSize: 80, fontWeight: FontWeight.w800, letterSpacing: -2),
                ),
              ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.85, 0.85)),

              const SizedBox(height: 10),

              const Text(
                'YOUR BOLD AI COMPANION',
                style: TextStyle(color: AppColors.lightPink, fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.w500),
              ).animate(delay: 300.ms).fadeIn(),

              const SizedBox(height: 60),

              const SizedBox(
                width: 24, height: 24,
                child: CircularProgressIndicator(
                  color: AppColors.hotPink,
                  strokeWidth: 2,
                ),
              ).animate(delay: 600.ms).fadeIn(),
            ],
          ),
        ],
      ),
    );
  }
}

class _PulseRing extends StatefulWidget {
  final int delay;
  const _PulseRing({required this.delay});

  @override
  State<_PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<_PulseRing> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward(from: 0);
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: 300 * (0.5 + _anim.value * 1.5),
        height: 300 * (0.5 + _anim.value * 1.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.hotPink.withOpacity((1 - _anim.value) * 0.15)),
        ),
      ),
    );
  }
}

class _Particle extends StatefulWidget {
  final int seed;
  const _Particle({required this.seed});

  @override
  State<_Particle> createState() => _ParticleState();
}

class _ParticleState extends State<_Particle> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late double _left, _size;

  @override
  void initState() {
    super.initState();
    final r = (widget.seed * 7919) % 100;
    _left = r / 100;
    _size = 4 + (widget.seed * 13) % 10;
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 3000 + (widget.seed * 500) % 2000),
    )..repeat(reverse: false);
    _ctrl.forward(from: (widget.seed * 0.1) % 1.0);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final h = MediaQuery.of(context).size.height;
        return Positioned(
          left: MediaQuery.of(context).size.width * _left,
          bottom: -_size + (h + _size) * _ctrl.value,
          child: Opacity(
            opacity: (0.5 - (_ctrl.value - 0.5).abs()) * 0.6,
            child: Container(
              width: _size, height: _size,
              decoration: const BoxDecoration(color: AppColors.hotPink, shape: BoxShape.circle),
            ),
          ),
        );
      },
    );
  }
}
