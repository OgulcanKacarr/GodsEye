import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

class GodsEyeWidget extends StatefulWidget {
  final bool isBusy;
  final bool hasError;

  const GodsEyeWidget({
    super.key,
    this.isBusy = false,
    this.hasError = false,
  });

  @override
  State<GodsEyeWidget> createState() => _GodsEyeWidgetState();
}

class _GodsEyeWidgetState extends State<GodsEyeWidget>
    with TickerProviderStateMixin {
  late final AnimationController _breathController;
  late final AnimationController _blinkController;
  late final AnimationController _scanController;
  Timer? _blinkTimer;

  @override
  void initState() {
    super.initState();

    // Nefes alma (parlaklık ve nabız) animasyonu
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    // Göz kapanıp açılma animasyonu
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );

    // İris tarama halkası animasyonu
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _scheduleNextBlink();
  }

  void _scheduleNextBlink() {
    _blinkTimer?.cancel();
    final delayMs = 2600 + math.Random().nextInt(2400);
    _blinkTimer = Timer(Duration(milliseconds: delayMs), () async {
      if (!mounted) return;
      try {
        await _blinkController.forward();
        await Future<void>.delayed(const Duration(milliseconds: 70));
        if (mounted) {
          await _blinkController.reverse();
        }
      } catch (_) {}
      if (mounted) {
        _scheduleNextBlink();
      }
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _breathController.dispose();
    _blinkController.dispose();
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = widget.hasError
        ? const Color(0xFFFF3B30)
        : const Color(0xFF00FF6A);
    final Color secondaryColor = widget.hasError
        ? const Color(0xFF8E1912)
        : const Color(0xFF00A844);

    return AnimatedBuilder(
      animation: Listenable.merge([
        _breathController,
        _blinkController,
        _scanController,
      ]),
      builder: (context, _) {
        final double breath = _breathController.value;
        final double blink = widget.isBusy ? 0.0 : _blinkController.value;
        final double openness = (1.0 - blink).clamp(0.03, 1.0);
        final double glowSpread = widget.isBusy ? (16 + breath * 14) : (10 + breath * 10);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 190,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(60),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.16 + breath * 0.14),
                    blurRadius: glowSpread * 1.8,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: CustomPaint(
                painter: _GodsEyePainter(
                  openness: openness,
                  breath: breath,
                  scanAngle: _scanController.value * 2 * math.pi,
                  primaryColor: primaryColor,
                  secondaryColor: secondaryColor,
                  isBusy: widget.isBusy,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              widget.hasError
                  ? 'UYARI // KİMLİK DOĞRULAMA HATASI'
                  : widget.isBusy
                  ? 'SİSTEM TARANIYOR // BAĞLANTI KURULUYOR'
                  : 'GOD\'S EYE // GÖZETİM AKTİF',
              style: TextStyle(
                color: primaryColor.withValues(alpha: 0.75 + breath * 0.25),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GodsEyePainter extends CustomPainter {
  final double openness;
  final double breath;
  final double scanAngle;
  final Color primaryColor;
  final Color secondaryColor;
  final bool isBusy;

  _GodsEyePainter({
    required this.openness,
    required this.breath,
    required this.scanAngle,
    required this.primaryColor,
    required this.secondaryColor,
    required this.isBusy,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final halfWidth = size.width * 0.44;
    final maxHalfHeight = size.height * 0.36;
    final currentHalfHeight = math.max(2.0, maxHalfHeight * openness);

    // Badem göz konturu (üst ve alt kapak)
    final eyePath = Path()
      ..moveTo(center.dx - halfWidth, center.dy)
      ..quadraticBezierTo(
        center.dx,
        center.dy - currentHalfHeight * 1.35,
        center.dx + halfWidth,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx,
        center.dy + currentHalfHeight * 1.35,
        center.dx - halfWidth,
        center.dy,
      )
      ..close();

    // Göz içi koyu zemin
    canvas.drawPath(
      eyePath,
      Paint()
        ..color = const Color(0xFF040E08)
        ..style = PaintingStyle.fill,
    );

    // Göz içine kırpma uygula
    canvas.save();
    canvas.clipPath(eyePath);

    final irisRadius = math.min(halfWidth * 0.44, maxHalfHeight * 0.92) *
        (0.94 + breath * 0.06);

    // İris gradyanı
    final irisPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          primaryColor.withValues(alpha: 0.28),
          secondaryColor.withValues(alpha: 0.65),
          const Color(0xFF04140B),
        ],
        stops: const [0.15, 0.7, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: irisRadius));

    canvas.drawCircle(center, irisRadius, irisPaint);

    // Dönen tarama çizgileri / segmentleri
    final ringPaint = Paint()
      ..color = primaryColor.withValues(alpha: isBusy ? 0.95 : 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 4; i++) {
      final start = scanAngle + (i * math.pi / 2);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: irisRadius * 0.82),
        start,
        math.pi * 0.28,
        false,
        ringPaint,
      );
    }

    // Dikey tarama lazer çizgisi (aktifken veya nefes alırken)
    final scanX = center.dx + math.sin(scanAngle * 2) * (halfWidth * 0.65);
    canvas.drawLine(
      Offset(scanX, center.dy - currentHalfHeight * 1.4),
      Offset(scanX, center.dy + currentHalfHeight * 1.4),
      Paint()
        ..color = primaryColor.withValues(alpha: 0.22 + breath * 0.18)
        ..strokeWidth = 1.2,
    );

    // Göz bebeği (pupil)
    final pupilRadius = irisRadius * (isBusy ? 0.36 : (0.42 - breath * 0.05));
    canvas.drawCircle(
      center,
      pupilRadius,
      Paint()..color = const Color(0xFF010402),
    );

    // Pupil kenar halkası
    canvas.drawCircle(
      center,
      pupilRadius,
      Paint()
        ..color = primaryColor.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Canlılık yansıması (catchlight)
    canvas.drawCircle(
      Offset(center.dx - pupilRadius * 0.45, center.dy - pupilRadius * 0.45),
      math.max(2.0, pupilRadius * 0.22),
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );

    canvas.restore();

    // Dış neon göz çerçevesi
    canvas.drawPath(
      eyePath,
      Paint()
        ..color = primaryColor.withValues(alpha: 0.85 + breath * 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant _GodsEyePainter oldDelegate) {
    return oldDelegate.openness != openness ||
        oldDelegate.breath != breath ||
        oldDelegate.scanAngle != scanAngle ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.isBusy != isBusy;
  }
}