import 'package:flutter/material.dart';

import 'package:godseye/viewModel/auth/LoginPageViewModel.dart';

import 'NeonActionButton.dart';
import 'NeonCyberField.dart';

class NeonLoginCard extends StatefulWidget {
  final LoginPageViewModel vm;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final VoidCallback onSubmit;

  const NeonLoginCard({
    super.key,
    required this.vm,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.onSubmit,
  });

  @override
  State<NeonLoginCard> createState() => _NeonLoginCardState();
}

class _NeonLoginCardState extends State<NeonLoginCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    const panelDark = Color(0xFF091710);
    const fieldDark = Color(0xFF06110B);
    const mutedGreen = Color(0xFF6BA882);
    const borderGreen = Color(0xFF163B26);
    final Color neon = vm.errorMessage != null
        ? const Color(0xFFFF3B30)
        : const Color(0xFF00FF6A);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: panelDark.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _hovered ? neon.withValues(alpha: 0.78) : borderGreen,
            width: _hovered ? 1.5 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.7),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
            BoxShadow(
              color: neon.withValues(alpha: _hovered ? 0.24 : 0.08),
              blurRadius: _hovered ? 28 : 16,
              spreadRadius: _hovered ? 1 : 0,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AuthModeSwitch(
              isRegister: vm.isRegisterMode,
              disabled: vm.isLoading,
              neon: neon,
              mutedGreen: mutedGreen,
              fieldDark: fieldDark,
              onSelect: vm.setMode,
            ),
            const SizedBox(height: 20),
            if (vm.isRegisterMode) ...[
              NeonCyberField(
                controller: widget.nameController,
                label: 'OPERATÖR ADI SOYADI',
                hint: 'Ad Soyad',
                prefixIcon: Icons.badge_outlined,
                enabled: !vm.isLoading,
                textInputAction: TextInputAction.next,
                accentColor: neon,
              ),
              const SizedBox(height: 14),
            ],
            NeonCyberField(
              controller: widget.emailController,
              label: 'E-POSTA ADRESİ',
              hint: 'ornek@alanadi.com',
              prefixIcon: Icons.alternate_email,
              keyboardType: TextInputType.emailAddress,
              enabled: !vm.isLoading,
              textInputAction: TextInputAction.next,
              accentColor: neon,
            ),
            const SizedBox(height: 14),
            NeonCyberField(
              controller: widget.passwordController,
              label: 'ŞİFRE',
              hint: vm.isRegisterMode
                  ? 'En az 8 karakter, harf ve rakam'
                  : 'Şifrenizi girin',
              prefixIcon: Icons.lock_outline,
              obscureText: vm.obscurePassword,
              enabled: !vm.isLoading,
              textInputAction:
              vm.isRegisterMode ? TextInputAction.next : TextInputAction.done,
              onSubmitted: vm.isRegisterMode ? null : (_) => widget.onSubmit(),
              accentColor: neon,
              suffixIcon: IconButton(
                onPressed: vm.togglePasswordVisibility,
                icon: Icon(
                  vm.obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: mutedGreen,
                  size: 20,
                ),
              ),
            ),
            if (vm.isRegisterMode) ...[
              const SizedBox(height: 14),
              NeonCyberField(
                controller: widget.confirmPasswordController,
                label: 'ŞİFRE TEKRAR',
                hint: 'Şifreyi yeniden girin',
                prefixIcon: Icons.verified_user_outlined,
                obscureText: vm.obscureConfirmPassword,
                enabled: !vm.isLoading,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => widget.onSubmit(),
                accentColor: neon,
                suffixIcon: IconButton(
                  onPressed: vm.toggleConfirmPasswordVisibility,
                  icon: Icon(
                    vm.obscureConfirmPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: mutedGreen,
                    size: 20,
                  ),
                ),
              ),
            ],
            if (!vm.isRegisterMode)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: vm.isLoading
                      ? null
                      : () => vm.sendPasswordReset(widget.emailController.text),
                  child: const Text(
                    'Şifremi Unuttum',
                    style: TextStyle(color: mutedGreen, fontSize: 12.5),
                  ),
                ),
              )
            else
              const SizedBox(height: 16),
            if (vm.errorMessage != null) ...[
              _AuthBanner(message: vm.errorMessage!, isError: true),
              const SizedBox(height: 14),
            ],
            if (vm.infoMessage != null) ...[
              _AuthBanner(message: vm.infoMessage!, isError: false),
              const SizedBox(height: 14),
            ],
            NeonActionButton(
              accentColor: neon,
              disabled: vm.isLoading || vm.isLockedOut,
              onPressed: widget.onSubmit,
              child: vm.isLoading
                  ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Color(0xFF031108),
                ),
              )
                  : Text(
                vm.isLockedOut
                    ? 'KİLİTLİ (${vm.remainingLockoutSeconds}s)'
                    : vm.isRegisterMode
                    ? 'HESAP OLUŞTUR'
                    : 'SİSTEME GİRİŞ YAP',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: Color(0xFF031108),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthModeSwitch extends StatelessWidget {
  final bool isRegister;
  final bool disabled;
  final Color neon;
  final Color mutedGreen;
  final Color fieldDark;
  final ValueChanged<AuthMode> onSelect;

  const _AuthModeSwitch({
    required this.isRegister,
    required this.disabled,
    required this.neon,
    required this.mutedGreen,
    required this.fieldDark,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: fieldDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: neon.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeItem(
              title: 'GİRİŞ YAP',
              active: !isRegister,
              color: neon,
              mutedColor: mutedGreen,
              onTap: disabled ? null : () => onSelect(AuthMode.login),
            ),
          ),
          Expanded(
            child: _ModeItem(
              title: 'KAYIT OL',
              active: isRegister,
              color: neon,
              mutedColor: mutedGreen,
              onTap: disabled ? null : () => onSelect(AuthMode.register),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeItem extends StatefulWidget {
  final String title;
  final bool active;
  final Color color;
  final Color mutedColor;
  final VoidCallback? onTap;

  const _ModeItem({
    required this.title,
    required this.active,
    required this.color,
    required this.mutedColor,
    required this.onTap,
  });

  @override
  State<_ModeItem> createState() => _ModeItemState();
}

class _ModeItemState extends State<_ModeItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor:
      widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: widget.active
                ? widget.color.withValues(alpha: 0.18)
                : _hovered
                ? widget.color.withValues(alpha: 0.07)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            border: (widget.active || _hovered)
                ? Border.all(
              color: widget.color
                  .withValues(alpha: widget.active ? 0.8 : 0.35),
            )
                : null,
          ),
          child: Text(
            widget.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: widget.active ? widget.color : widget.mutedColor,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
              letterSpacing: 0.9,
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthBanner extends StatelessWidget {
  final String message;
  final bool isError;

  const _AuthBanner({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    final color = isError ? const Color(0xFFFF453A) : const Color(0xFF00FF6A);
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.65)),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: color,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}