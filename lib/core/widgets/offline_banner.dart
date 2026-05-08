import 'package:flutter/material.dart';
import '../services/connectivity_service.dart';

/// Bandeau global qui s'affiche en haut quand l'appareil est hors ligne.
///
/// À utiliser dans `MaterialApp.builder` pour qu'il apparaisse sur tous les écrans :
/// ```
/// MaterialApp(
///   builder: (context, child) => OfflineBanner(child: child!),
/// )
/// ```
class OfflineBanner extends StatelessWidget {
  final Widget child;
  const OfflineBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: ConnectivityService.instance.onChange,
      builder: (context, snap) {
        // En attendant la première valeur on suppose en ligne
        final online = snap.data ?? true;
        return Stack(
          children: [
            child,
            if (!online)
              const Positioned(
                top: 0, left: 0, right: 0,
                child: SafeArea(
                  bottom: false,
                  child: _OfflineBar(),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OfflineBar extends StatelessWidget {
  const _OfflineBar();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7), // jaune doux
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFCD34D)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_rounded,
                size: 20, color: Color(0xFFB45309)),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Mode hors ligne — Diagnostic IA disponible, météo et marché en cache.',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF78350F),
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
