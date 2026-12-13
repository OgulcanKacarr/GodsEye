import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:godseye/viewModel/home/HomePageViewModel.dart';

class GodsEyeGlobeWidget extends StatefulWidget {
  final bool isScanning;
  final List<TargetPin> pins;
  final TargetPin? selectedPin;
  final ValueChanged<TargetPin> onPinTap;

  const GodsEyeGlobeWidget({
    super.key,
    required this.isScanning,
    required this.pins,
    required this.selectedPin,
    required this.onPinTap,
  });

  @override
  State<GodsEyeGlobeWidget> createState() => _GodsEyeGlobeWidgetState();
}

class _GodsEyeGlobeWidgetState extends State<GodsEyeGlobeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;
  Offset _dragRotation = const Offset(0.35, -0.22);
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  (double, double) _pinNormalizedOffset(TargetPin pin) {
    final double nx = ((pin.lng + 180.0) / 360.0 * 1.6 - 0.8).clamp(-0.78, 0.78);
    final double ny = (-(pin.lat / 90.0) * 0.75).clamp(-0.75, 0.75);
    return (nx, ny);
  }

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFF00FF6A);
    const dimNeon = Color(0xFF008F3B);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double side = math.min(
          constraints.maxWidth * 0.88,
          math.max(260.0, constraints.maxHeight * 0.72),
        );
        final double radius = side * 0.36;

        return MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _dragRotation = Offset(
                  _dragRotation.dx + details.delta.dx * 0.008,
                  (_dragRotation.dy + details.delta.dy * 0.008)
                      .clamp(-1.1, 1.1),
                );
              });
            },
            child: AnimatedBuilder(
              animation: _rotationController,
              builder: (context, _) {
                final double yaw =
                    _rotationController.value * 2 * math.pi + _dragRotation.dx;
                final double pitch = _dragRotation.dy;

                return SizedBox(
                  width: side,
                  height: side,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: Size(side, side),
                        painter: _Globe3DPainter(
                          radius: radius,
                          yaw: yaw,
                          pitch: pitch,
                          spinPhase: _rotationController.value,
                          isScanning: widget.isScanning,
                          isHovered: _hovered,
                          neon: neon,
                          dimNeon: dimNeon,
                        ),
                      ),
                      ...widget.pins.map((pin) {
                        final bool isSelected = widget.selectedPin?.id == pin.id;
                        final (nx, ny) = _pinNormalizedOffset(pin);
                        final double px = (side / 2) + nx * radius * 0.92;
                        final double py = (side / 2) + ny * radius * 0.92;

                        return Positioned(
                          left: px - 14,
                          top: py - 14,
                          child: _TargetPinButton(
                            pin: pin,
                            selected: isSelected,
                            neon: neon,
                            onTap: () => widget.onPinTap(pin),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _TargetPinButton extends StatelessWidget {
  final TargetPin pin;
  final bool selected;
  final Color neon;
  final VoidCallback onTap;

  const _TargetPinButton({
    required this.pin,
    required this.selected,
    required this.neon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: '${pin.title} • ${pin.locationLabel}',
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected
                ? neon.withValues(alpha: 0.28)
                : const Color(0xFF05130B).withValues(alpha: 0.85),
            border: Border.all(
              color: neon,
              width: selected ? 2.2 : 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: neon.withValues(alpha: selected ? 0.65 : 0.35),
                blurRadius: selected ? 16 : 8,
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: neon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Globe3DPainter extends CustomPainter {
  final double radius;
  final double yaw;
  final double pitch;
  final double spinPhase;
  final bool isScanning;
  final bool isHovered;
  final Color neon;
  final Color dimNeon;

  _Globe3DPainter({
    required this.radius,
    required this.yaw,
    required this.pitch,
    required this.spinPhase,
    required this.isScanning,
    required this.isHovered,
    required this.neon,
    required this.dimNeon,
  });

  Offset _project(double lat, double lon) {
    final double cosLat = math.cos(lat);
    double x = cosLat * math.cos(lon);
    double y = math.sin(lat);
    double z = cosLat * math.sin(lon);

    final double x1 = x * math.cos(yaw) + z * math.sin(yaw);
    final double z1 = -x * math.sin(yaw) + z * math.cos(yaw);

    final double y2 = y * math.cos(pitch) - z1 * math.sin(pitch);

    return Offset(x1 * radius, y2 * radius);
  }

  double _depthZ(double lat, double lon) {
    final double cosLat = math.cos(lat);
    final double x = cosLat * math.cos(lon);
    final double z = cosLat * math.sin(lon);
    return -x * math.sin(yaw) + z * math.cos(yaw);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    canvas.save();
    canvas.translate(center.dx, center.dy);

    final outerRingRadius = radius * 1.16;
    canvas.drawCircle(
      Offset.zero,
      outerRingRadius,
      Paint()
        ..color = neon.withValues(alpha: isHovered ? 0.36 : 0.20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final sweepAngle = spinPhase * 2 * math.pi * (isScanning ? 2.5 : 1.0);
    final sweepRect = Rect.fromCircle(center: Offset.zero, radius: radius * 1.12);
    canvas.drawArc(
      sweepRect,
      sweepAngle,
      math.pi * (isScanning ? 0.65 : 0.35),
      false,
      Paint()
        ..color = neon.withValues(alpha: isScanning ? 0.75 : 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isScanning ? 2.6 : 1.6
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.3),
          radius: 1.05,
          colors: [
            neon.withValues(alpha: 0.10),
            const Color(0xFF05130B).withValues(alpha: 0.78),
            const Color(0xFF010502).withValues(alpha: 0.96),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius)),
    );

    const int latCount = 7;
    for (int i = 1; i < latCount; i++) {
      final double lat = -math.pi / 2 + (math.pi * i / latCount);
      final Path path = Path();
      bool started = false;

      for (int s = 0; s <= 48; s++) {
        final double lon = -math.pi + (2 * math.pi * s / 48);
        if (_depthZ(lat, lon) >= -0.05) {
          final pt = _project(lat, lon);
          if (!started) {
            path.moveTo(pt.dx, pt.dy);
            started = true;
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        } else {
          started = false;
        }
      }

      canvas.drawPath(
        path,
        Paint()
          ..color = dimNeon.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
    }

    const int lonCount = 10;
    for (int j = 0; j < lonCount; j++) {
      final double lon = -math.pi + (2 * math.pi * j / lonCount);
      final Path path = Path();
      bool started = false;

      for (int s = 0; s <= 40; s++) {
        final double lat = -math.pi / 2 + (math.pi * s / 40);
        if (_depthZ(lat, lon) >= -0.05) {
          final pt = _project(lat, lon);
          if (!started) {
            path.moveTo(pt.dx, pt.dy);
            started = true;
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        } else {
          started = false;
        }
      }

      canvas.drawPath(
        path,
        Paint()
          ..color = dimNeon.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
    }

    for (int i = -4; i <= 4; i++) {
      final double lat = i * 0.32;
      for (int j = 0; j < 14; j++) {
        final double lon = (j * 2 * math.pi / 14) + (i.abs() * 0.15);
        final double z = _depthZ(lat, lon);
        if (z > 0.08) {
          final pt = _project(lat, lon);
          canvas.drawCircle(
            pt,
            1.4 + z * 1.1,
            Paint()
              ..color = neon.withValues(
                alpha: (0.2 + z * 0.55).clamp(0.0, 0.85),
              ),
          );
        }
      }
    }

    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..color = neon.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _Globe3DPainter oldDelegate) {
    return oldDelegate.yaw != yaw ||
        oldDelegate.pitch != pitch ||
        oldDelegate.spinPhase != spinPhase ||
        oldDelegate.isScanning != isScanning ||
        oldDelegate.isHovered != isHovered;
  }
}