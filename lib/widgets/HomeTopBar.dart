import 'package:flutter/material.dart';

class HomeTopBar extends StatelessWidget {
  final bool isWar;
  final bool drawerOpen;
  final String? statusText;
  final int resultCount;
  final bool isSigningOut;
  final VoidCallback onToggleDrawer;
  final VoidCallback onToggleWarMode;
  final VoidCallback onSignOut;

  const HomeTopBar({
    super.key,
    required this.isWar,
    required this.drawerOpen,
    required this.statusText,
    required this.resultCount,
    required this.isSigningOut,
    required this.onToggleDrawer,
    required this.onToggleWarMode,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFF00FF6A);
    const muted = Color(0xFF7BB891);
    const pinkAccent = Color(0xFFD81B60);
    const pinkCard = Color(0xFFFFEFF7);

    return Row(
      children: [
        if (isWar) ...[
          IconButton(
            onPressed: onToggleDrawer,
            tooltip: drawerOpen ? 'Paneli Gizle' : 'Paneli Aç',
            visualDensity: VisualDensity.compact,
            icon: Icon(
              drawerOpen ? Icons.menu_open_rounded : Icons.fact_check_outlined,
              color: neon,
              size: 20,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              statusText ?? 'SAVAŞ MODU HAZIR',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: muted,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (resultCount > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: neon.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: neon.withValues(alpha: 0.5)),
              ),
              child: Text(
                '$resultCount KAYIT',
                style: const TextStyle(
                  color: neon,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ] else ...[
          const Expanded(
            child: Text(
              'PEMBE BARIŞ MODU',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: pinkAccent,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
        TextButton.icon(
          onPressed: onToggleWarMode,
          style: TextButton.styleFrom(
            backgroundColor: isWar ? neon.withValues(alpha: 0.14) : pinkCard,
            foregroundColor: isWar ? neon : pinkAccent,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(
                color: isWar
                    ? neon.withValues(alpha: 0.5)
                    : pinkAccent.withValues(alpha: 0.4),
              ),
            ),
          ),
          icon: Icon(
            isWar ? Icons.shield_outlined : Icons.local_florist_outlined,
            size: 15,
          ),
          label: Text(
            isWar ? 'SAVAŞ MODU: AÇIK' : 'SAVAŞ MODU',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: isSigningOut ? null : onSignOut,
          style: TextButton.styleFrom(
            backgroundColor: isWar ? const Color(0xFF1F0A0A) : pinkCard,
            foregroundColor: isWar ? const Color(0xFFFF6B6B) : pinkAccent,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(
                color: isWar
                    ? const Color(0xFFFF6B6B).withValues(alpha: 0.45)
                    : pinkAccent.withValues(alpha: 0.4),
              ),
            ),
          ),
          icon: isSigningOut
              ? SizedBox(
            width: 13,
            height: 13,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: isWar ? const Color(0xFFFF6B6B) : pinkAccent,
            ),
          )
              : const Icon(Icons.logout_rounded, size: 15),
          label: const Text(
            'ÇIKIŞ',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}