import 'package:flutter/material.dart';

class NeonCyberField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Color accentColor;

  const NeonCyberField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    required this.accentColor,
    this.suffixIcon,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
  });

  @override
  State<NeonCyberField> createState() => _NeonCyberFieldState();
}

class _NeonCyberFieldState extends State<NeonCyberField> {
  late final FocusNode _focusNode;
  bool _hovered = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()
      ..addListener(() {
        if (_focused != _focusNode.hasFocus) {
          setState(() => _focused = _focusNode.hasFocus);
        }
      });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const fieldDark = Color(0xFF06110B);
    const mutedGreen = Color(0xFF6BA882);
    const borderGreen = Color(0xFF163B26);
    final lit = widget.enabled && (_focused || _hovered);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            color: lit ? widget.accentColor : mutedGreen,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              boxShadow: [
                BoxShadow(
                  color: widget.accentColor.withValues(
                    alpha: _focused ? 0.32 : (_hovered ? 0.16 : 0.0),
                  ),
                  blurRadius: _focused ? 16 : (_hovered ? 12 : 0),
                ),
              ],
            ),
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              enabled: widget.enabled,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              onSubmitted: widget.onSubmitted,
              style: const TextStyle(color: Color(0xFFE6FFF0), fontSize: 14.5),
              cursorColor: widget.accentColor,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: TextStyle(
                  color: mutedGreen.withValues(alpha: 0.45),
                  fontSize: 13.5,
                ),
                filled: true,
                fillColor: fieldDark,
                prefixIcon: Icon(
                  widget.prefixIcon,
                  color: lit
                      ? widget.accentColor
                      : widget.accentColor.withValues(alpha: 0.75),
                  size: 20,
                ),
                suffixIcon: widget.suffixIcon,
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                  borderSide: BorderSide(
                    color: lit
                        ? widget.accentColor.withValues(alpha: 0.8)
                        : borderGreen,
                    width: lit ? 1.4 : 1.0,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                  borderSide: BorderSide(color: widget.accentColor, width: 1.8),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}