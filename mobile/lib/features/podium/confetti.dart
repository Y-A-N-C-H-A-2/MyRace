import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Lightweight falling-confetti effect (no package): a repeating
/// [CustomPainter] animating small rotated rectangles down the screen,
/// mirroring the prototype's `mrFall` keyframes.
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key, this.particleCount = 42});

  final int particleCount;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..repeat();

  late final List<_Particle> _particles;

  static const _colors = [
    Color(0xFFFFB627),
    Color(0xFFFF6B35),
    Color(0xFF2FB78E),
    Color(0xFFF43F72),
    Color(0xFFFFFFFF),
    Color(0xFFC4A5FF),
  ];

  @override
  void initState() {
    super.initState();
    final random = math.Random(7);
    _particles = List.generate(widget.particleCount, (i) {
      return _Particle(
        x: random.nextDouble(),
        phase: random.nextDouble(),
        speed: 0.55 + random.nextDouble() * 0.75,
        size: 5 + random.nextDouble() * 5,
        aspect: 0.55 + random.nextDouble() * 0.6,
        spin: (random.nextBool() ? 1 : -1) * (2 + random.nextDouble() * 4),
        sway: 8 + random.nextDouble() * 22,
        color: _colors[i % _colors.length],
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(particles: _particles, t: _controller.value),
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.x,
    required this.phase,
    required this.speed,
    required this.size,
    required this.aspect,
    required this.spin,
    required this.sway,
    required this.color,
  });

  final double x; // horizontal position, 0..1
  final double phase; // vertical start offset, 0..1
  final double speed; // fall speed multiplier
  final double size;
  final double aspect;
  final double spin; // rotations per cycle
  final double sway; // horizontal wobble in px
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.particles, required this.t});

  final List<_Particle> particles;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final progress = (t * p.speed + p.phase) % 1.0;
      final y = progress * (size.height + 80) - 40;
      final x = p.x * size.width +
          math.sin(progress * 4 * math.pi + p.phase * 6) * p.sway;
      final angle = (t * p.spin + p.phase) * 2 * math.pi;
      // Fade in at the very top, fade out near the bottom.
      final opacity = progress < 0.05
          ? progress / 0.05
          : progress > 0.85
              ? (1 - progress) / 0.15
              : 1.0;
      paint.color = p.color.withValues(alpha: 0.9 * opacity.clamp(0, 1));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * p.aspect,
          ),
          const Radius.circular(1.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}
