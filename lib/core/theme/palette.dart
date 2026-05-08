import 'package:flutter/material.dart';

/// Palette adaptative qui retourne les bonnes couleurs selon le thème actif.
///
/// Usage :
/// ```dart
/// final p = AppPalette.of(context);
/// Container(color: p.bg, child: Text(..., style: TextStyle(color: p.text)));
/// ```
class AppPalette {
  final Color bg;
  final Color surface;          // cards, app bar, panneaux
  final Color surfaceElev;      // surface + 1 élévation (modal, dropdowns)
  final Color surfaceContainer; // léger contraste sur le bg
  final Color text;             // texte principal
  final Color textVariant;      // texte secondaire / labels
  final Color outline;          // séparateurs forts
  final Color outlineVariant;   // séparateurs subtils
  final Color primary;          // accent vert AgroLink
  final Color onPrimary;        // texte sur primary
  final Color secondary;        // accent orange
  final Color error;
  final Color cardShadow;       // ombre des cartes (noire douce / transparente)
  final bool isDark;

  const AppPalette({
    required this.bg,
    required this.surface,
    required this.surfaceElev,
    required this.surfaceContainer,
    required this.text,
    required this.textVariant,
    required this.outline,
    required this.outlineVariant,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.error,
    required this.cardShadow,
    required this.isDark,
  });

  static const AppPalette light = AppPalette(
    bg: Color(0xFFF8FAF2),
    surface: Colors.white,
    surfaceElev: Colors.white,
    surfaceContainer: Color(0xFFECEFE7),
    text: Color(0xFF191D18),
    textVariant: Color(0xFF41493F),
    outline: Color(0xFF71796E),
    outlineVariant: Color(0xFFC0C9BC),
    primary: Color(0xFF11511F),
    onPrimary: Colors.white,
    secondary: Color(0xFFFD6C1A),
    error: Color(0xFFBA1A1A),
    cardShadow: Color(0x1F000000), // black 12 %
    isDark: false,
  );

  static const AppPalette dark = AppPalette(
    bg: Color(0xFF0F1A12),
    surface: Color(0xFF18221C),
    surfaceElev: Color(0xFF1F2B23),
    surfaceContainer: Color(0xFF222D26),
    text: Color(0xFFE8EAE5),
    textVariant: Color(0xFFB8BFB6),
    outline: Color(0xFF4A5550),
    outlineVariant: Color(0xFF323D36),
    primary: Color(0xFF95D695),
    onPrimary: Color(0xFF002106),
    secondary: Color(0xFFFD6C1A),
    error: Color(0xFFFFB4AB),
    cardShadow: Color(0x66000000), // black 40 %
    isDark: true,
  );

  static AppPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

/// Raccourci `context.p` → palette adaptative
extension PaletteX on BuildContext {
  AppPalette get p => AppPalette.of(this);
}
