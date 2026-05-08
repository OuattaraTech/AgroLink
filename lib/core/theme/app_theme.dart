import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        secondary: AppColors.secondary,
        onSecondary: Colors.white,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        error: AppColors.error,
        onError: Colors.white,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).copyWith(
        displayLarge: GoogleFonts.plusJakartaSans(
            fontSize: 28, fontWeight: FontWeight.w700, height: 1.3, color: AppColors.darkText),
        headlineMedium: GoogleFonts.plusJakartaSans(
            fontSize: 22, fontWeight: FontWeight.w600, height: 1.4, color: AppColors.darkText),
        bodyLarge: GoogleFonts.plusJakartaSans(
            fontSize: 16, fontWeight: FontWeight.w500, height: 1.6, color: AppColors.onSurface),
        bodyMedium: GoogleFonts.plusJakartaSans(
            fontSize: 14, fontWeight: FontWeight.w400, height: 1.5, color: AppColors.onSurface),
        labelSmall: GoogleFonts.plusJakartaSans(
            fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: AppColors.outline),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        foregroundColor: AppColors.primary,
        titleTextStyle: GoogleFonts.plusJakartaSans(
            fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primary),
        iconTheme: const IconThemeData(color: AppColors.primary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryContainer,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.outlineVariant),
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFF5F5F4)),
        ),
        shadowColor: Colors.black12,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.outline,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  /// Thème sombre — fond `#0F1A12` (vert très sombre cohérent avec la marque),
  /// surfaces gris-vert profond, accents vert clair `#95D695` et orange `#FD6C1A`.
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    const bg = Color(0xFF0F1A12);
    const surface = Color(0xFF18221C);
    const surfaceElev = Color(0xFF1F2B23);
    const onSurface = Color(0xFFE8EAE5);
    const onSurfaceVariant = Color(0xFFB8BFB6);
    const outline = Color(0xFF4A5550);
    const primaryDim = Color(0xFF95D695);
    const primaryDimDarker = Color(0xFF67B670);

    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        primary: primaryDim,
        onPrimary: Color(0xFF002106),
        primaryContainer: Color(0xFF125220),
        onPrimaryContainer: Color(0xFFB0F3AF),
        secondary: Color(0xFFFD6C1A),
        onSecondary: Colors.white,
        surface: surface,
        onSurface: onSurface,
        surfaceContainerHighest: surfaceElev,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: Color(0xFF323D36),
        error: Color(0xFFFFB4AB),
        onError: Color(0xFF690005),
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).copyWith(
        displayLarge: GoogleFonts.plusJakartaSans(
            fontSize: 28, fontWeight: FontWeight.w700, height: 1.3, color: onSurface),
        headlineMedium: GoogleFonts.plusJakartaSans(
            fontSize: 22, fontWeight: FontWeight.w600, height: 1.4, color: onSurface),
        bodyLarge: GoogleFonts.plusJakartaSans(
            fontSize: 16, fontWeight: FontWeight.w500, height: 1.6, color: onSurface),
        bodyMedium: GoogleFonts.plusJakartaSans(
            fontSize: 14, fontWeight: FontWeight.w400, height: 1.5, color: onSurface),
        labelSmall: GoogleFonts.plusJakartaSans(
            fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: onSurfaceVariant),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        foregroundColor: primaryDim,
        titleTextStyle: GoogleFonts.plusJakartaSans(
            fontSize: 20, fontWeight: FontWeight.w700, color: primaryDim),
        iconTheme: const IconThemeData(color: primaryDim),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryDimDarker,
          foregroundColor: const Color(0xFF002106),
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryDim,
          side: const BorderSide(color: outline),
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElev,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryDim, width: 1.5),
        ),
        hintStyle: const TextStyle(color: onSurfaceVariant),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF2A332C)),
        ),
        shadowColor: Colors.black54,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primaryDim,
        unselectedItemColor: onSurfaceVariant,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
      dialogTheme: const DialogThemeData(backgroundColor: surfaceElev),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: surfaceElev),
      dividerColor: const Color(0xFF2A332C),
    );
  }
}

/// Notifie l'app du `ThemeMode` actuel ; persistance via SharedPreferences (clé `dark_mode`).
class ThemeController extends ChangeNotifier {
  ThemeController._();
  static final ThemeController instance = ThemeController._();

  ThemeMode _mode = ThemeMode.light;
  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  void setDark(bool dark) {
    _mode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}
