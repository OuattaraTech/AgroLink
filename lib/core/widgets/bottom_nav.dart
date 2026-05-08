import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../routes/app_routes.dart';

class _NavTokens {
  static const primary = Color(0xFF11511F);
  static const onSurfaceVariant = Color(0xFF6B7280);
  static const bg = Color(0xFFF8FAF2);
}

/// Item de navigation : 4 items "normaux" + 1 item central rendu en FAB.
class _NavItem {
  final IconData icon;
  final String label;
  final String route;
  final bool center;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    this.center = false,
  });
}

class AgroBottomNav extends StatelessWidget {
  /// Index dans l'ordre suivant : Accueil(0) • Prix(1) • Diagnostic(2, FAB) • Marché(3) • Profil(4)
  final int currentIndex;
  const AgroBottomNav({super.key, required this.currentIndex});

  static const List<_NavItem> _items = [
    _NavItem(icon: Icons.home_rounded, label: 'Accueil', route: AppRoutes.accueil),
    _NavItem(icon: Icons.trending_up_rounded, label: 'Prix', route: AppRoutes.prix),
    _NavItem(
      icon: Icons.center_focus_strong_rounded,
      label: 'Diagnostic',
      route: AppRoutes.diagnostic,
      center: true,
    ),
    _NavItem(icon: Icons.shopping_basket_rounded, label: 'Marché', route: AppRoutes.marche),
    _NavItem(icon: Icons.person_outline_rounded, label: 'Profil', route: AppRoutes.profil),
  ];

  void _onTap(BuildContext context, int i) {
    if (i == currentIndex) return;
    HapticFeedback.selectionClick();
    Navigator.pushReplacementNamed(context, _items[i].route);
  }

  @override
  Widget build(BuildContext context) {
    // On laisse de l'espace en haut pour que le FAB central déborde
    return SizedBox(
      height: 100,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ── Navbar pilule
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(36),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(child: _navItem(context, 0)),
                  Expanded(child: _navItem(context, 1)),
                  // Espace réservé pour le FAB central
                  const SizedBox(width: 72),
                  Expanded(child: _navItem(context, 3)),
                  Expanded(child: _navItem(context, 4)),
                ],
              ),
            ),
          ),
          // ── FAB central (Diagnostic)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(child: _centerFab(context)),
          ),
        ],
      ),
    );
  }

  // ── Item normal (Accueil, Prix, Marché, Profil)
  Widget _navItem(BuildContext context, int i) {
    final item = _items[i];
    final active = i == currentIndex;
    final color = active ? _NavTokens.primary : _NavTokens.onSurfaceVariant;

    return InkWell(
      onTap: () => _onTap(context, i),
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, size: 26, color: color),
            const SizedBox(height: 2),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            // Indicateur actif (point vert)
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: active ? _NavTokens.primary : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── FAB central (Diagnostic) qui flotte au-dessus de la navbar
  Widget _centerFab(BuildContext context) {
    final active = currentIndex == 2;
    return GestureDetector(
      onTap: () => _onTap(context, 2),
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF22C55E), Color(0xFF15803D)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF22C55E).withValues(alpha: 0.45),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(color: _NavTokens.bg, width: 4),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Cadre de scan stylisé en SVG-like via Icon
            Icon(
              Icons.center_focus_weak_rounded,
              color: Colors.white.withValues(alpha: 0.95),
              size: 38,
            ),
            // Petite feuille au centre
            const Icon(
              Icons.eco_rounded,
              color: Colors.white,
              size: 20,
            ),
            // Ring d'accent quand actif
            if (active)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.6),
                      width: 2,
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
