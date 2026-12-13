import 'package:flutter/material.dart';

class GodsEyeSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final bool isScanning;
  final ValueChanged<String> onChanged;
  final VoidCallback onSearch;

  const GodsEyeSearchBar({
    super.key,
    required this.controller,
    required this.isScanning,
    required this.onChanged,
    required this.onSearch,
  });

  @override
  State<GodsEyeSearchBar> createState() => _GodsEyeSearchBarState();
}

class _GodsEyeSearchBarState extends State<GodsEyeSearchBar> {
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
    const neon = Color(0xFF00FF6A);
    const panelBg = Color(0xFF07140D);
    const muted = Color(0xFF6BA882);
    const border = Color(0xFF163B26);
    final bool lit = _focused || _hovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: panelBg.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: lit ? neon : border,
            width: _focused ? 1.8 : (_hovered ? 1.4 : 1.1),
          ),
          boxShadow: [
            BoxShadow(
              color: neon.withValues(alpha: _focused ? 0.34 : (_hovered ? 0.18 : 0.08)),
              blurRadius: _focused ? 20 : 12,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              Icons.radar,
              color: neon,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                onChanged: widget.onChanged,
                onSubmitted: (_) => widget.onSearch(),
                style: const TextStyle(
                  color: Color(0xFFE8FFF1),
                  fontSize: 14.5,
                ),
                cursorColor: neon,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  hintText:
                  'İsim, soyisim, TC veya diğer bilgi girin...',
                  hintStyle: TextStyle(
                    color: muted.withValues(alpha: 0.55),
                    fontSize: 13.5,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 38,
              child: ElevatedButton.icon(
                onPressed: widget.isScanning ? null : widget.onSearch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: neon,
                  foregroundColor: const Color(0xFF031108),
                  disabledBackgroundColor: neon.withValues(alpha: 0.25),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                icon: widget.isScanning
                    ? const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF031108),
                  ),
                )
                    : const Icon(Icons.search, size: 18),
                label: Text(
                  widget.isScanning ? 'TARANIYOR' : 'SORGULA',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}