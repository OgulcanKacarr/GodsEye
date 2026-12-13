import 'dart:math' as math;

import 'package:flutter/material.dart';

class PeaceGlobeWidget extends StatelessWidget {
  final AnimationController controller;

  const PeaceGlobeWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final angle = controller.value * 2 * math.pi;
        return Container(
          width: 240,
          height: 240,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFEC407A).withValues(alpha: 0.28),
                blurRadius: 36,
                spreadRadius: 6,
              ),
            ],
          ),
          child: CustomPaint(
            painter: _PeaceGlobePainter(rotation: angle),
          ),
        );
      },
    );
  }
}

class _PeaceGlobePainter extends CustomPainter {
  final double rotation;

  const _PeaceGlobePainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final oceanPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.3, -0.35),
        colors: [
          Color(0xFFFFB3D9),
          Color(0xFFF48FB1),
          Color(0xFFEC407A),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, oceanPaint);

    canvas.drawCircle(
      center,
      radius - 1.5,
      Paint()
        ..color = const Color(0xFFC2185B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    );

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    for (final factor in [-0.55, -0.25, 0.25, 0.55]) {
      final y = center.dy + radius * factor;
      final halfW = math.sqrt(
        math.max(0, radius * radius - math.pow(radius * factor, 2)),
      );
      canvas.drawLine(
        Offset(center.dx - halfW, y),
        Offset(center.dx + halfW, y),
        gridPaint,
      );
    }

    for (int i = 0; i < 6; i++) {
      final lonOffset = math.cos(rotation + i * (math.pi / 3));
      final rx = (radius * lonOffset.abs()).clamp(4.0, radius);
      canvas.drawOval(
        Rect.fromCenter(center: center, width: rx * 2, height: radius * 2),
        gridPaint,
      );
    }

    final landPaint = Paint()
      ..color = const Color(0xFFFFF0F6).withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final dxShift = math.sin(rotation) * radius * 0.55;

    final cont1 = Path()
      ..moveTo(center.dx + dxShift - 45, center.dy - 35)
      ..quadraticBezierTo(
        center.dx + dxShift - 10,
        center.dy - 58,
        center.dx + dxShift + 22,
        center.dy - 32,
      )
      ..quadraticBezierTo(
        center.dx + dxShift + 35,
        center.dy - 5,
        center.dx + dxShift + 5,
        center.dy + 12,
      )
      ..quadraticBezierTo(
        center.dx + dxShift - 35,
        center.dy + 8,
        center.dx + dxShift - 45,
        center.dy - 35,
      )
      ..close();

    final cont2 = Path()
      ..moveTo(center.dx + dxShift + 10, center.dy + 18)
      ..quadraticBezierTo(
        center.dx + dxShift + 48,
        center.dy + 10,
        center.dx + dxShift + 55,
        center.dy + 42,
      )
      ..quadraticBezierTo(
        center.dx + dxShift + 25,
        center.dy + 64,
        center.dx + dxShift + 2,
        center.dy + 46,
      )
      ..close();

    canvas.drawPath(cont1, landPaint);
    canvas.drawPath(cont2, landPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PeaceGlobePainter oldDelegate) {
    return oldDelegate.rotation != rotation;
  }
}