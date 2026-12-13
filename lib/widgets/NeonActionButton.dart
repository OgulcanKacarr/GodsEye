import 'package:flutter/material.dart';

class NeonActionButton extends StatefulWidget {
  final Color accentColor;
  final bool disabled;
  final VoidCallback onPressed;
  final Widget child;

  const NeonActionButton({
    super.key,
    required this.accentColor,
    required this.disabled,
    required this.onPressed,
    required this.child,
  });

  @override
  State<NeonActionButton> createState() => _NeonActionButtonState();
}

class _NeonActionButtonState extends State<NeonActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final activeGlow = !widget.disabled && _hovered;
    return MouseRegion(
      cursor: widget.disabled
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: widget.accentColor.withValues(
                alpha: widget.disabled ? 0.0 : (activeGlow ? 0.48 : 0.24),
              ),
              blurRadius: activeGlow ? 24 : 14,
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: widget.disabled ? null : widget.onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.accentColor,
            foregroundColor: const Color(0xFF031108),
            disabledBackgroundColor: widget.accentColor.withValues(alpha: 0.22),
            disabledForegroundColor: widget.accentColor.withValues(alpha: 0.55),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}