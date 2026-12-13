import 'dart:async';

import 'package:flutter/material.dart';

class InstagramIntroBanner extends StatefulWidget {
  final bool isWar;

  const InstagramIntroBanner({super.key, required this.isWar});

  @override
  State<InstagramIntroBanner> createState() => _InstagramIntroBannerState();
}

class _InstagramIntroBannerState extends State<InstagramIntroBanner> {
  static const List<(IconData, String, String)> _steps = [
    (
    Icons.person_search_rounded,
    '1. HEDEF KULLANICI',
    'İncelemek istediğiniz kişinin Instagram kullanıcı adını girin.',
    ),
    (
    Icons.login_rounded,
    '2. GİRİŞ BİLGİLERİ',
    'Hedefi bulmak için kendi Instagram kullanıcı adı ve şifrenizi girin.',
    ),
    (
    Icons.verified_user_rounded,
    '3. İKİ FAKTÖRLÜ (2FA) KOD',
    '2FA açıksa anahtarı ON yapın ve gelen doğrulama kodunu yazın.',
    ),
    (
    Icons.schedule_rounded,
    '4. HEDEF BİLGİLERİ & SÜRE',
    'Hedef bilgilerini ele geçirmek için sistem arka planda çalışır. Bu işlem 5 dakika kadar sürebilir.',
    ),
  ];

  int _currentStep = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() {
        _currentStep = (_currentStep + 1) % _steps.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent =
    widget.isWar ? const Color(0xFF00FF6A) : const Color(0xFFFF4DA6);
    final borderColor =
    widget.isWar ? const Color(0xFF174A2B) : const Color(0xFFE07AB0);
    final bgColor =
    widget.isWar ? const Color(0xFF07170E) : const Color(0xFFFFECF5);

    final current = _steps[_currentStep];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_motion_rounded, color: accent, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'INSTAGRAM HACKLEME // SİSTEM REHBERİ',
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '5 DK SÜREBİLİR',
                  style: TextStyle(
                    color: accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.06, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Row(
              key: ValueKey<int>(_currentStep),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: accent.withOpacity(0.4)),
                  ),
                  child: Icon(current.$1, color: accent, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        current.$2,
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        current.$3,
                        style: TextStyle(
                          color: widget.isWar
                              ? const Color(0xFFB7F5CE)
                              : const Color(0xFF4A132D),
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(_steps.length, (index) {
              final active = index == _currentStep;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _currentStep = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 4,
                    margin: EdgeInsets.only(
                      right: index == _steps.length - 1 ? 0 : 6,
                    ),
                    decoration: BoxDecoration(
                      color: active ? accent : accent.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}