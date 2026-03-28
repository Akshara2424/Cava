import 'package:flutter/material.dart';
import 'dart:math' as math;

class TrackerRing extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final String label;
  final String value;
  final String unit;
  final Gradient gradient;
  final double size;

  const TrackerRing({
    super.key,
    required this.progress,
    required this.label,
    required this.value,
    required this.unit,
    required this.gradient,
    this.size = 72,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _RingPainter(progress: progress, gradient: gradient),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700, height: 1)),
              Text(unit, style: const TextStyle(color: Color(0xFFFFB6C1), fontSize: 9, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Gradient gradient;

  _RingPainter({required this.progress, required this.gradient});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 8) / 2;
    const strokeWidth = 5.0;

    // Background track
    final bgPaint = Paint()
      ..color = const Color(0xFF2A2A2C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    if (progress > 0) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      final progressPaint = Paint()
        ..shader = shader
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
