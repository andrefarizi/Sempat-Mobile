import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';

/// Cincin loading 109x109: lingkaran 30% + busur 90 derajat yang berputar.
class LoadingRing extends StatefulWidget {
  const LoadingRing({super.key, this.size = 109});

  final double size;

  @override
  State<LoadingRing> createState() => _LoadingRingState();
}

class _LoadingRingState extends State<LoadingRing> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
        turns: _controller,
        child: CustomPaint(size: Size.square(widget.size), painter: _RingPainter()),
      );
}

class _RingPainter extends CustomPainter {
  static const _innerRatio = .688;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final stroke = radius * (1 - _innerRatio);
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: radius - stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.loading.withValues(alpha: .3);
    canvas.drawOval(rect, paint);
    final cap = stroke / 2 / (rect.width / 2);
    canvas.drawArc(
      rect,
      -math.pi / 2 + cap,
      math.pi / 2 - 2 * cap,
      false,
      paint
        ..color = AppColors.loading
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => false;
}
