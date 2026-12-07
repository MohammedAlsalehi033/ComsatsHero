import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// A one-shot burst of brand-coloured confetti from the top centre.
/// Used for moments worth celebrating (an upload sent, a paper approved).
class ConfettiBurst extends StatefulWidget {
  final int pieces;
  const ConfettiBurst({super.key, this.pieces = 70});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _Piece {
  final double angle, speed, spin, size;
  final Color color;
  final bool circle;
  _Piece(Random r)
      : angle = -pi / 2 + (r.nextDouble() - 0.5) * pi * 0.9,
        speed = 420 + r.nextDouble() * 420,
        spin = (r.nextDouble() - 0.5) * 14,
        size = 6 + r.nextDouble() * 6,
        color = const [AppColors.blue, AppColors.purple, AppColors.yellowBright, Color(0xFF6AA8E8), Color(0xFF9B7BD1)][r.nextInt(5)],
        circle = r.nextBool();
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..forward();
  late final _pieces = List.generate(widget.pieces, (_) => _Piece(Random()));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(painter: _ConfettiPainter(_pieces, _c.value), size: Size.infinite),
        ),
      );
}

class _ConfettiPainter extends CustomPainter {
  final List<_Piece> pieces;
  final double t;
  _ConfettiPainter(this.pieces, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final secs = t * 2.2;
    final origin = Offset(size.width / 2, size.height * 0.28);
    final fade = t < 0.75 ? 1.0 : (1 - (t - 0.75) / 0.25);
    for (final p in pieces) {
      final pos = origin +
          Offset(cos(p.angle) * p.speed * secs * 0.55, sin(p.angle) * p.speed * secs * 0.55 + 520 * secs * secs * 0.5);
      final paint = Paint()..color = p.color.withValues(alpha: fade.clamp(0, 1));
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.spin * secs);
      if (p.circle) {
        canvas.drawCircle(Offset.zero, p.size / 2.4, paint);
      } else {
        canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.5),
                const Radius.circular(1.5)),
            paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
