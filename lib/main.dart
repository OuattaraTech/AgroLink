import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/supabase_config.dart';
import 'core/routes/app_routes.dart';
import 'core/services/notifications_service.dart';
import 'core/services/settings_service.dart';
import 'core/services/tts_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/offline_banner.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr', null);
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
  }
  // Notifications locales : init du plugin + (re)programmation selon prefs sauvegardées
  await NotificationsService.instance.init();
  final prefs = await NotificationsService.instance.loadPrefs();
  await NotificationsService.instance.applyPrefs(prefs);

  // Charger la préférence de thème (clair / sombre) depuis SharedPreferences
  final settings = await SettingsService.load();
  ThemeController.instance.setDark(settings.darkMode);

  // Init TTS (synthèse vocale française) — silencieux jusqu'à appel manuel
  unawaited(TtsService.instance.init());

  runApp(const AgroLinkApp());
}

class AgroLinkApp extends StatelessWidget {
  const AgroLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, _) => MaterialApp(
        title: 'AgroLink',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeController.instance.mode,
        initialRoute: AppRoutes.splash,
        routes: AppRoutes.routes,
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) =>
            OfflineBanner(child: child ?? const SizedBox()),
      ),
    );
  }
}
