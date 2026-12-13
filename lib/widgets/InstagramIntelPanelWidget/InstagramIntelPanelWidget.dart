import 'package:flutter/material.dart';

import '../../model/InstagramTestModel/InstagramTestModel.dart';
import '../../view/home/homePage.dart';
import '../../viewModel/InstagramTabController/InstagramTabController.dart';
import '../InstagramIntroBanner/InstagramIntroBanner.dart';


class InstagramIntelPanelWidget extends StatefulWidget {
  final InstagramTabController controller;
  final bool isWar;
  final VoidCallback onClose;
  final void Function(String message) onNotify;

  const InstagramIntelPanelWidget({
    super.key,
    required this.controller,
    required this.isWar,
    required this.onClose,
    required this.onNotify,
  });

  @override
  State<InstagramIntelPanelWidget> createState() =>
      _InstagramIntelPanelWidgetState();
}

class _InstagramIntelPanelWidgetState extends State<InstagramIntelPanelWidget> {
  late final TextEditingController _targetCtrl;
  late final TextEditingController _operatorCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _twoFactorCtrl;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _targetCtrl = TextEditingController(text: widget.controller.targetUsername);
    _operatorCtrl =
        TextEditingController(text: widget.controller.operatorUsername);
    _passwordCtrl = TextEditingController(text: widget.controller.password);
    _twoFactorCtrl =
        TextEditingController(text: widget.controller.twoFactorCode);
  }

  @override
  void dispose() {
    _targetCtrl.dispose();
    _operatorCtrl.dispose();
    _passwordCtrl.dispose();
    _twoFactorCtrl.dispose();
    super.dispose();
  }

  Future<void> _onActionPressed(InstagramFlowStage stage) async {
    if (stage == InstagramFlowStage.twoFactorCodeStep) {
      final ok = await widget.controller.submitTwoFactorCode();
      if (!mounted) return;
      if (ok) {
        _twoFactorCtrl.clear();
        widget.onNotify(
          'Doğrulama kodu şifreli olarak kaydedildi. Bu işlem 5 dakika kadar sürebilir.',
        );
      } else if (widget.controller.errorMessage != null) {
        widget.onNotify(widget.controller.errorMessage!);
      }
      return;
    }

    final ok = await widget.controller.submitCredentials();
    if (!mounted) return;
    if (ok) {
      _passwordCtrl.clear();
      if (widget.controller.stage == InstagramFlowStage.twoFactorCodeStep) {
        widget.onNotify(
          'Giriş kaydedildi. Gelen doğrulama kodunu girin.',
        );
      } else {
        widget.onNotify(
          'Hedef sızma işlemi başlatıldı.',
        );
      }
    } else if (widget.controller.errorMessage != null) {
      widget.onNotify(widget.controller.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final isSubmitting = c.status == InstagramSubmissionStatus.submitting;
        final isWaitingCode = c.stage == InstagramFlowStage.twoFactorCodeStep;
        final isCompleted = c.stage == InstagramFlowStage.completed;

        final bg =
        widget.isWar ? const Color(0xFF06130B) : const Color(0xFFFFF5FA);
        final cardBg =
        widget.isWar ? const Color(0xFF0A1F13) : Colors.white;
        final border =
        widget.isWar ? const Color(0xFF1A5230) : const Color(0xFFE68EC0);
        final accent =
        widget.isWar ? const Color(0xFF00FF6A) : const Color(0xFFD81B60);
        final textColor =
        widget.isWar ? const Color(0xFFE2FBE9) : const Color(0xFF2B0A1B);

        return Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border, width: 1.2),
          ),
          child: Column(
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(13)),
                  border: Border(bottom: BorderSide(color: border)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.camera_alt_rounded, color: accent, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'INSTAGRAM GİRİŞ PANELİ',
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    if (isWaitingCode || isCompleted)
                      TextButton(
                        onPressed: isSubmitting
                            ? null
                            : () {
                          _targetCtrl.clear();
                          _operatorCtrl.clear();
                          _passwordCtrl.clear();
                          _twoFactorCtrl.clear();
                          c.startNewFlow();
                        },
                        child: Text(
                          'YENİ İŞLEM',
                          style: TextStyle(
                            color: accent,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: accent),
                      onPressed: widget.onClose,
                      tooltip: 'Kapat',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      InstagramIntroBanner(isWar: widget.isWar),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              '1. Bulmak İstediğiniz Kişi',
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _targetCtrl,
                              enabled: !isSubmitting && !isWaitingCode,
                              onChanged: c.updateTargetUsername,
                              style: TextStyle(color: textColor, fontSize: 13),
                              decoration: _inputDecoration(
                                label: 'Hedef Instagram Kullanıcı Adı',
                                hint: 'ornek_kisi',
                                prefixIcon: Icons.alternate_email_rounded,
                                accent: accent,
                                border: border,
                                textColor: textColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '2. Kendi Instagram Giriş Bilgileriniz',
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _operatorCtrl,
                              enabled: !isSubmitting && !isWaitingCode,
                              onChanged: c.updateOperatorUsername,
                              style: TextStyle(color: textColor, fontSize: 13),
                              decoration: _inputDecoration(
                                label: 'Kendi Instagram Kullanıcı Adınız',
                                hint: 'kendi_hesabiniz',
                                prefixIcon: Icons.person_outline_rounded,
                                accent: accent,
                                border: border,
                                textColor: textColor,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _passwordCtrl,
                              enabled: !isSubmitting && !isWaitingCode,
                              obscureText: _obscurePassword,
                              onChanged: c.updatePassword,
                              style: TextStyle(color: textColor, fontSize: 13),
                              decoration: _inputDecoration(
                                label: 'Instagram Şifreniz',
                                hint: isWaitingCode ? 'Kaydedildi' : '••••••••',
                                prefixIcon: Icons.lock_outline_rounded,
                                accent: accent,
                                border: border,
                                textColor: textColor,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_rounded
                                        : Icons.visibility_off_rounded,
                                    color: accent,
                                    size: 18,
                                  ),
                                  onPressed: () => setState(
                                        () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: border.withOpacity(0.8),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.security_rounded,
                                    color: accent,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'İki Faktörlü Kimlik Doğrulama (2FA) Açık',
                                      style: TextStyle(
                                        color: textColor,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                  Switch(
                                    value: c.twoFactorEnabled,
                                    activeColor: accent,
                                    onChanged: (isSubmitting || isCompleted)
                                        ? null
                                        : c.setTwoFactorEnabled,
                                  ),
                                ],
                              ),
                            ),
                            // Kod alanı yalnızca kullanıcı giriş yapıp "İŞLEM YAP"a bastıktan sonra (2FA açıkken) açılır
                            if (isWaitingCode) ...[
                              const SizedBox(height: 12),
                              TextField(
                                controller: _twoFactorCtrl,
                                enabled: !isSubmitting,
                                keyboardType: TextInputType.number,
                                onChanged: c.updateTwoFactorCode,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 14,
                                  letterSpacing: 2,
                                ),
                                decoration: _inputDecoration(
                                  label: 'Gelen İki Faktörlü Doğrulama Kodu',
                                  hint: 'Gelen kodu girin',
                                  prefixIcon: Icons.phonelink_lock_rounded,
                                  accent: accent,
                                  border: border,
                                  textColor: textColor,
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.amber.withOpacity(0.55),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    color: Colors.amber,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Bu işlem 5 dakika kadar sürebilir. Bu işlem uzarsa size Dm yoluyla bildirim gönderilecektir.',
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (c.errorMessage != null) ...[
                              const SizedBox(height: 10),
                              Text(
                                c.errorMessage!,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            if (c.feedbackMessage != null &&
                                c.errorMessage == null) ...[
                              const SizedBox(height: 10),
                              Text(
                                c.feedbackMessage!,
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 46,
                              child: ElevatedButton.icon(
                                onPressed: (isSubmitting || isCompleted)
                                    ? null
                                    : () => _onActionPressed(c.stage),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: accent,
                                  foregroundColor: widget.isWar
                                      ? Colors.black
                                      : Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: isSubmitting
                                    ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                    : Icon(
                                  isWaitingCode
                                      ? Icons.verified_rounded
                                      : Icons.play_arrow_rounded,
                                ),
                                label: Text(
                                  isSubmitting
                                      ? 'BAŞLATILIYOR...'
                                      : (isWaitingCode
                                      ? 'KODU KAYDET'
                                      : (isCompleted
                                      ? 'İŞLEM BAŞLADI'
                                      : 'İŞLEM YAP')),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData prefixIcon,
    required Color accent,
    required Color border,
    required Color textColor,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: textColor.withOpacity(0.75), fontSize: 12),
      hintStyle: TextStyle(color: textColor.withOpacity(0.45), fontSize: 12),
      prefixIcon: Icon(prefixIcon, color: accent, size: 19),
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: accent, width: 1.6),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: border.withOpacity(0.4)),
      ),
    );
  }
}