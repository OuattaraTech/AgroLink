import 'package:shared_preferences/shared_preferences.dart';

enum UserMode { none, producteur, acheteur }

class SettingsService {
  static const _kClim = 'alertes_climat';
  static const _kPrix = 'alertes_prix';
  static const _kIA = 'alertes_ia';
  static const _kSecu = 'alertes_securite';
  static const _kDark = 'dark_mode';
  static const _kOffline = 'offline_only';
  static const _kLangue = 'langue';
  static const _kUserMode = 'user_mode';
  static const _kOnboardingDone = 'onboarding_done';

  static Future<AppSettings> load() async {
    final p = await SharedPreferences.getInstance();
    return AppSettings(
      alertesPrix: p.getBool(_kPrix) ?? true,
      alertesClimat: p.getBool(_kClim) ?? true,
      alertesIA: p.getBool(_kIA) ?? true,
      alertesSecurite: p.getBool(_kSecu) ?? true,
      darkMode: p.getBool(_kDark) ?? false,
      offlineOnly: p.getBool(_kOffline) ?? false,
      langue: p.getString(_kLangue) ?? 'Français',
    );
  }

  static Future<void> save(AppSettings s) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kPrix, s.alertesPrix);
    await p.setBool(_kClim, s.alertesClimat);
    await p.setBool(_kIA, s.alertesIA);
    await p.setBool(_kSecu, s.alertesSecurite);
    await p.setBool(_kDark, s.darkMode);
    await p.setBool(_kOffline, s.offlineOnly);
    await p.setString(_kLangue, s.langue);
  }

  static Future<UserMode> getUserMode() async {
    final p = await SharedPreferences.getInstance();
    final v = p.getString(_kUserMode);
    switch (v) {
      case 'producteur':
        return UserMode.producteur;
      case 'acheteur':
        return UserMode.acheteur;
      default:
        return UserMode.none;
    }
  }

  static Future<void> setUserMode(UserMode mode) async {
    final p = await SharedPreferences.getInstance();
    if (mode == UserMode.none) {
      await p.remove(_kUserMode);
    } else {
      await p.setString(_kUserMode, mode.name);
    }
  }

  static Future<bool> isOnboardingDone() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_kOnboardingDone) ?? false;
  }

  static Future<void> setOnboardingDone() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kOnboardingDone, true);
  }
}

class AppSettings {
  bool alertesPrix;
  bool alertesClimat;
  bool alertesIA;
  bool alertesSecurite;
  bool darkMode;
  bool offlineOnly;
  String langue;

  AppSettings({
    required this.alertesPrix,
    required this.alertesClimat,
    required this.alertesIA,
    required this.alertesSecurite,
    required this.darkMode,
    required this.offlineOnly,
    required this.langue,
  });

  bool get allNotificationsOn =>
      alertesPrix && alertesClimat && alertesIA && alertesSecurite;

  void setAllNotifications(bool v) {
    alertesPrix = v;
    alertesClimat = v;
    alertesIA = v;
    alertesSecurite = v;
  }
}
