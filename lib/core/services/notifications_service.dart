import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Service de notifications locales (programmées sur l'appareil — sans backend).
///
/// 3 canaux :
/// - `calendrier` : rappel mensuel des actions à effectuer sur les cultures
/// - `meteo`      : alertes pluie / UV / vent
/// - `diagnostic` : rappel d'inspection régulière des parcelles
class NotificationsService {
  NotificationsService._();
  static final NotificationsService instance = NotificationsService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  // ── Identifiants notifications (stables pour annulation/replacement)
  static const int _idCalendrier = 1001;
  static const int _idMeteo = 1002;
  static const int _idDiagnostic = 1003;

  // ── Clés SharedPreferences
  static const _kEnabled = 'notif_enabled';
  static const _kCalendrier = 'notif_calendrier';
  static const _kMeteo = 'notif_meteo';
  static const _kDiagnostic = 'notif_diagnostic';
  static const _kHour = 'notif_hour';
  static const _kAsked = 'notif_permission_asked';

  /// Init à appeler 1 fois au démarrage de l'app.
  Future<void> init() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    // Côte d'Ivoire (GMT) — par défaut. Idéalement on lit le fuseau de l'appareil.
    try {
      tz.setLocalLocation(tz.getLocation('Africa/Abidjan'));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );
    _initialized = true;
  }

  /// Demande explicitement la permission (Android 13+ et iOS).
  /// À appeler après un consentement utilisateur (ex. switch ON).
  Future<bool> requestPermission() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kAsked, true);

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    var ok = true;
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      ok = granted ?? true;
    }
    if (ios != null) {
      final granted = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      ok = ok && (granted ?? true);
    }
    return ok;
  }

  Future<bool> hasAskedPermission() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_kAsked) ?? false;
  }

  // ============== PRÉFÉRENCES ==============
  Future<NotifPrefs> loadPrefs() async {
    final p = await SharedPreferences.getInstance();
    return NotifPrefs(
      enabled: p.getBool(_kEnabled) ?? false,
      calendrier: p.getBool(_kCalendrier) ?? true,
      meteo: p.getBool(_kMeteo) ?? true,
      diagnostic: p.getBool(_kDiagnostic) ?? true,
      hour: p.getInt(_kHour) ?? 7,
    );
  }

  Future<void> savePrefs(NotifPrefs prefs) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kEnabled, prefs.enabled);
    await p.setBool(_kCalendrier, prefs.calendrier);
    await p.setBool(_kMeteo, prefs.meteo);
    await p.setBool(_kDiagnostic, prefs.diagnostic);
    await p.setInt(_kHour, prefs.hour);
    await applyPrefs(prefs);
  }

  /// Ré-applique les préférences (programme/annule les notifs).
  Future<void> applyPrefs(NotifPrefs prefs) async {
    if (!_initialized) await init();
    if (!prefs.enabled) {
      await cancelAll();
      return;
    }
    await _scheduleDaily(_idCalendrier, prefs.calendrier, prefs.hour,
        title: '🌾 Calendrier cultural',
        body: 'Consultez les actions recommandées ce mois-ci pour vos cultures.',
        channelId: 'calendrier',
        channelName: 'Calendrier cultural');
    await _scheduleDaily(_idMeteo, prefs.meteo, 6,
        title: '☁️ Bulletin météo agricole',
        body: 'Vérifiez les conseils du jour pour vos parcelles.',
        channelId: 'meteo',
        channelName: 'Météo agricole');
    await _scheduleDaily(_idDiagnostic, prefs.diagnostic, 8,
        title: '🔍 Inspection de vos cultures',
        body: 'Pensez à scanner les feuilles suspectes pour un diagnostic rapide.',
        channelId: 'diagnostic',
        channelName: 'Rappels diagnostic',
        weekly: true);
  }

  Future<void> _scheduleDaily(
    int id,
    bool enabled,
    int hour, {
    required String title,
    required String body,
    required String channelId,
    required String channelName,
    bool weekly = false,
  }) async {
    await _plugin.cancel(id);
    if (!enabled) return;

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, hour, 0);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    if (weekly) {
      // Lundi prochain à l'heure indiquée
      while (scheduled.weekday != DateTime.monday) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
    }

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'Notifications AgroLink — $channelName',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: const DarwinNotificationDetails(),
    );

    try {
      await _plugin.zonedSchedule(
        id, title, body, scheduled, details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: weekly
            ? DateTimeComponents.dayOfWeekAndTime
            : DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('Notif schedule échoue ($id) : $e');
    }
  }

  /// Notification immédiate ad-hoc (utilisable par d'autres modules plus tard).
  Future<void> showInstant({
    required String title,
    required String body,
    String channelId = 'general',
    String channelName = 'Général',
  }) async {
    if (!_initialized) await init();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId, channelName,
        importance: Importance.high, priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: const DarwinNotificationDetails(),
    );
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title, body, details);
  }

  Future<void> cancelAll() async {
    if (!_initialized) await init();
    await _plugin.cancelAll();
  }
}

class NotifPrefs {
  final bool enabled;
  final bool calendrier;
  final bool meteo;
  final bool diagnostic;
  final int hour; // 0..23

  const NotifPrefs({
    required this.enabled,
    required this.calendrier,
    required this.meteo,
    required this.diagnostic,
    required this.hour,
  });

  NotifPrefs copyWith({
    bool? enabled,
    bool? calendrier,
    bool? meteo,
    bool? diagnostic,
    int? hour,
  }) =>
      NotifPrefs(
        enabled: enabled ?? this.enabled,
        calendrier: calendrier ?? this.calendrier,
        meteo: meteo ?? this.meteo,
        diagnostic: diagnostic ?? this.diagnostic,
        hour: hour ?? this.hour,
      );
}
