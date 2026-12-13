import 'dart:math' as math;
import 'package:flutter/material.dart';

class AliveCyberBackground extends StatefulWidget {
  final Widget child;
  final bool hasError;
  final bool isBusy;

  const AliveCyberBackground({
    super.key,
    required this.child,
    this.hasError = false,
    this.isBusy = false,
  });

  @override
  State<AliveCyberBackground> createState() => _AliveCyberBackgroundState();
}

class _AliveCyberBackgroundState extends State<AliveCyberBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  Offset? _pointerPos;
  Offset _smoothPointer = Offset.zero;
  bool _hasPointer = false;

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _updatePointer(Offset localPos, Size size) {
    _pointerPos = localPos;
    if (!_hasPointer) {
      _smoothPointer = localPos;
      _hasPointer = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = widget.hasError
        ? const Color(0xFFFF3B30)
        : const Color(0xFF00FF6A);
    final Color deepAccent = widget.hasError
        ? const Color(0xFF5A110E)
        : const Color(0xFF007A33);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        if (!_hasPointer) {
          _smoothPointer = Offset(size.width * 0.5, size.height * 0.35);
        }

        return MouseRegion(
          onHover: (event) => _updatePointer(event.localPosition, size),
          onEnter: (event) => _updatePointer(event.localPosition, size),
          onExit: (_) => _hasPointer = false,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onPanDown: (details) => _updatePointer(details.localPosition, size),
            onPanUpdate: (details) => _updatePointer(details.localPosition, size),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedBuilder(
                  animation: _ticker,
                  builder: (context, _) {
                    if (_hasPointer && _pointerPos != null) {
                      _smoothPointer = Offset.lerp(
                        _smoothPointer,
                        _pointerPos!,
                        0.12,
                      )!;
                    } else {
                      final t = _ticker.value * 2 * math.pi;
                      final idleTarget = Offset(
                        size.width * (0.5 + math.cos(t) * 0.22),
                        size.height * (0.38 + math.sin(t * 2) * 0.14),
                      );
                      _smoothPointer = Offset.lerp(
                        _smoothPointer,
                        idleTarget,
                        0.03,
                      )!;
                    }

                    return CustomPaint(
                      painter: _CyberGridPainter(
                        time: _ticker.value,
                        pointer: _smoothPointer,
                        hasPointer: _hasPointer,
                        accent: accent,
                        deepAccent: deepAccent,
                        isBusy: widget.isBusy,
                      ),
                    );
                  },
                ),
                widget.child,
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CyberGridPainter extends CustomPainter {
  final double time;
  final Offset pointer;
  final bool hasPointer;
  final Color accent;
  final Color deepAccent;
  final bool isBusy;

  _CyberGridPainter({
    required this.time,
    required this.pointer,
    required this.hasPointer,
    required this.accent,
    required this.deepAccent,
    required this.isBusy,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0, -0.35),
        radius: 1.25,
        colors: [
          Color(0xFF0A2115),
          Color(0xFF040C07),
          Color(0xFF010402),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final glowRadius = hasPointer ? 240.0 : 190.0;
    final pointerGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          accent.withValues(alpha: hasPointer ? 0.16 : 0.08),
          deepAccent.withValues(alpha: hasPointer ? 0.06 : 0.03),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: pointer, radius: glowRadius));
    canvas.drawCircle(pointer, glowRadius, pointerGlow);

    const double cellSize = 44.0;
    final double scrollX = (time * cellSize * 2) % cellSize;
    final double scrollY = (time * cellSize * 3) % cellSize;

    final baseGridPaint = Paint()
      ..color = accent.withValues(alpha: 0.045)
      ..strokeWidth = 1.0;

    for (double x = -cellSize + scrollX; x < size.width + cellSize; x += cellSize) {
      final dist = (x - pointer.dx).abs();
      final factor = (1.0 - (dist / 220.0)).clamp(0.0, 1.0);
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        factor > 0.05
            ? (Paint()
          ..color = accent.withValues(alpha: 0.045 + factor * 0.18)
          ..strokeWidth = 1.0 + factor * 0.6)
            : baseGridPaint,
      );
    }

    for (double y = -cellSize + scrollY; y < size.height + cellSize; y += cellSize) {
      final dist = (y - pointer.dy).abs();
      final factor = (1.0 - (dist / 220.0)).clamp(0.0, 1.0);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        factor > 0.05
            ? (Paint()
          ..color = accent.withValues(alpha: 0.045 + factor * 0.18)
          ..strokeWidth = 1.0 + factor * 0.6)
            : baseGridPaint,
      );
    }

    final rng = math.Random(42);
    const int nodeCount = 28;
    for (int i = 0; i < nodeCount; i++) {
      final baseX = rng.nextDouble() * size.width;
      final baseY = rng.nextDouble() * size.height;
      final phase = time * 2 * math.pi * (isBusy ? 2.2 : 1.0) + i * 0.9;

      final nx = baseX + math.cos(phase + i) * 14;
      final ny = baseY + math.sin(phase * 0.8 + i) * 14;

      final dx = nx - pointer.dx;
      final dy = ny - pointer.dy;
      final dist = math.sqrt(dx * dx + dy * dy);
      final pull = dist < 170 ? (1.0 - dist / 170.0) : 0.0;

      final finalX = nx - (dx / (dist + 0.001)) * pull * 12;
      final finalY = ny - (dy / (dist + 0.001)) * pull * 12;

      final dotRadius = 1.6 + pull * 2.4 + math.sin(phase) * 0.4;
      final dotAlpha = (0.18 + pull * 0.62 + (math.sin(phase) + 1) * 0.08)
          .clamp(0.0, 0.95);

      canvas.drawCircle(
        Offset(finalX, finalY),
        dotRadius,
        Paint()..color = accent.withValues(alpha: dotAlpha),
      );

      if (hasPointer && dist < 135) {
        canvas.drawLine(
          Offset(finalX, finalY),
          pointer,
          Paint()
            ..color = accent.withValues(alpha: (1.0 - dist / 135.0) * 0.16)
            ..strokeWidth = 0.8,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CyberGridPainter oldDelegate) {
    return oldDelegate.time != time ||
        oldDelegate.pointer != pointer ||
        oldDelegate.hasPointer != hasPointer ||
        oldDelegate.accent != accent ||
        oldDelegate.isBusy != isBusy;
  }
}