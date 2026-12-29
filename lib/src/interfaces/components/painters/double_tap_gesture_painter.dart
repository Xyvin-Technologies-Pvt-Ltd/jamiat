import 'package:flutter/material.dart';

class DoubleTapGesturePainter extends CustomPainter {
  final double progress;

  DoubleTapGesturePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;

    if (progress < 0.5) {
      final tap1Progress = (progress * 2).clamp(0.0, 1.0);
      final radius1 = 20.0 * (1 - tap1Progress);
      final opacity1 = (1 - tap1Progress).clamp(0.0, 1.0);

      paint.color = Colors.white.withValues(alpha: 0.8 * opacity1);
      canvas.drawCircle(center, radius1, paint);

      paint.color = Colors.white.withValues(alpha: 0.9);
      canvas.drawCircle(center, 15, paint);
    } else {
      final tap2Progress = ((progress - 0.5) * 2).clamp(0.0, 1.0);
      final radius2 = 20.0 * (1 - tap2Progress);
      final opacity2 = (1 - tap2Progress).clamp(0.0, 1.0);

      paint.color = Colors.white.withValues(alpha: 0.8 * opacity2);
      canvas.drawCircle(center, radius2, paint);

      paint.color = Colors.white.withValues(alpha: 0.9);
      canvas.drawCircle(center, 15, paint);
    }
  }

  @override
  bool shouldRepaint(covariant DoubleTapGesturePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
