import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class WeatherData {
  final String city;
  final double tempC;
  final double feelsLikeC;
  final int humidity;
  final double windKmh;
  final double precipitationMm;
  final double uvIndex;
  final int weatherCode;
  final List<DailyForecast> daily;
  final List<HourlyPoint> hourly;

  /// Date/heure de la dernière mise à jour (utile pour afficher "données du …" en mode hors ligne).
  final DateTime fetchedAt;
  /// Indique si les données viennent du cache local (mode hors ligne).
  final bool isCached;

  WeatherData({
    required this.city,
    required this.tempC,
    required this.feelsLikeC,
    required this.humidity,
    required this.windKmh,
    required this.precipitationMm,
    required this.uvIndex,
    required this.weatherCode,
    required this.daily,
    this.hourly = const [],
    DateTime? fetchedAt,
    this.isCached = false,
  }) : fetchedAt = fetchedAt ?? DateTime.now();

  String get condition => WeatherService.codeToLabel(weatherCode);
  IconData get icon => WeatherService.codeToIcon(weatherCode);
}

class HourlyPoint {
  final DateTime time;
  final int precipProb; // 0..100
  final int humidity;   // 0..100
  HourlyPoint({required this.time, required this.precipProb, required this.humidity});
}

class DailyForecast {
  final DateTime date;
  final double tempMaxC;
  final double tempMinC;
  final int weatherCode;
  DailyForecast({required this.date, required this.tempMaxC, required this.tempMinC, required this.weatherCode});

  IconData get icon => WeatherService.codeToIcon(weatherCode);
}

class WeatherService {
  /// Clé WeatherAPI.com — passée à la compilation via :
  /// `flutter run --dart-define=WEATHER_API_KEY=ta_cle`
  /// `flutter build apk --dart-define=WEATHER_API_KEY=ta_cle`
  static const String _weatherApiKey =
      String.fromEnvironment('WEATHER_API_KEY', defaultValue: '');

  static const _cacheKey = 'weather_cache_v1';

  // ============== CACHE LOCAL ==============
  static Future<void> _saveCache(WeatherData w) async {
    final p = await SharedPreferences.getInstance();
    final j = {
      'city': w.city,
      'tempC': w.tempC,
      'feelsLikeC': w.feelsLikeC,
      'humidity': w.humidity,
      'windKmh': w.windKmh,
      'precipitationMm': w.precipitationMm,
      'uvIndex': w.uvIndex,
      'weatherCode': w.weatherCode,
      'fetchedAt': w.fetchedAt.toIso8601String(),
      'daily': [
        for (final d in w.daily)
          {
            'date': d.date.toIso8601String(),
            'tempMaxC': d.tempMaxC,
            'tempMinC': d.tempMinC,
            'weatherCode': d.weatherCode,
          }
      ],
      'hourly': [
        for (final h in w.hourly)
          {
            'time': h.time.toIso8601String(),
            'precipProb': h.precipProb,
            'humidity': h.humidity,
          }
      ],
    };
    await p.setString(_cacheKey, jsonEncode(j));
  }

  static Future<WeatherData?> readCache() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_cacheKey);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return WeatherData(
        city: j['city'] as String,
        tempC: (j['tempC'] as num).toDouble(),
        feelsLikeC: (j['feelsLikeC'] as num).toDouble(),
        humidity: (j['humidity'] as num).toInt(),
        windKmh: (j['windKmh'] as num).toDouble(),
        precipitationMm: (j['precipitationMm'] as num).toDouble(),
        uvIndex: (j['uvIndex'] as num).toDouble(),
        weatherCode: (j['weatherCode'] as num).toInt(),
        fetchedAt: DateTime.parse(j['fetchedAt'] as String),
        isCached: true,
        daily: [
          for (final d in (j['daily'] as List? ?? const []))
            DailyForecast(
              date: DateTime.parse(d['date'] as String),
              tempMaxC: (d['tempMaxC'] as num).toDouble(),
              tempMinC: (d['tempMinC'] as num).toDouble(),
              weatherCode: (d['weatherCode'] as num).toInt(),
            ),
        ],
        hourly: [
          for (final h in (j['hourly'] as List? ?? const []))
            HourlyPoint(
              time: DateTime.parse(h['time'] as String),
              precipProb: (h['precipProb'] as num).toInt(),
              humidity: (h['humidity'] as num).toInt(),
            ),
        ],
      );
    } catch (_) {
      return null;
    }
  }

  static Future<Position?> getPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return null;
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  static Future<String> reverseCity(double lat, double lon) async {
    try {
      final r = await http.get(
        Uri.parse('https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lon&zoom=14'),
        headers: {'User-Agent': 'AgroLink/1.0 (contact: yayaouattara7875@gmail.com)'},
      ).timeout(const Duration(seconds: 6));
      if (r.statusCode == 200) {
        final j = jsonDecode(r.body) as Map<String, dynamic>;
        final a = j['address'] as Map<String, dynamic>?;
        if (a != null) {
          final city = a['village'] ?? a['hamlet'] ?? a['town'] ?? a['city'] ??
              a['suburb'] ?? a['municipality'] ?? a['county'] ?? a['state'];
          if (city is String && city.isNotEmpty) return city.toUpperCase();
        }
      }
    } catch (_) {}
    return '${lat.toStringAsFixed(2)}, ${lon.toStringAsFixed(2)}';
  }

  /// Source primaire (WeatherAPI ~1 km) avec fallback automatique sur Open-Meteo (~13 km),
  /// puis sur le cache local en cas d'échec total (mode hors ligne).
  static Future<WeatherData> fetch({double? lat, double? lon, String? fallbackCity}) async {
    double la = lat ?? 6.8276;
    double lo = lon ?? -5.2893;
    String? cityOverride = fallbackCity;

    if (lat == null || lon == null) {
      final pos = await getPosition();
      if (pos != null) {
        la = pos.latitude;
        lo = pos.longitude;
      }
    }

    // 1) WeatherAPI.com en source primaire (si la clé est configurée)
    if (_weatherApiKey.isNotEmpty) {
      try {
        final w = await _fetchWeatherApi(la, lo, cityOverride);
        await _saveCache(w);
        return w;
      } catch (e) {
        debugPrint('WeatherAPI échec, fallback Open-Meteo : $e');
      }
    }

    // 2) Fallback Open-Meteo
    try {
      final city = cityOverride ?? await reverseCity(la, lo);
      final w = await _fetchOpenMeteo(la, lo, city);
      await _saveCache(w);
      return w;
    } catch (e) {
      debugPrint('Open-Meteo échec, tentative cache : $e');
    }

    // 3) Aucun réseau → on tente le cache local
    final cached = await readCache();
    if (cached != null) return cached;
    throw Exception('Météo indisponible et aucun cache local trouvé.');
  }

  // ============== WEATHERAPI.COM (~1 km) ==============
  static Future<WeatherData> _fetchWeatherApi(
      double la, double lo, String? cityOverride) async {
    // L'endpoint forecast.json renvoie current + forecast (jours + heures)
    final url = Uri.parse(
      'https://api.weatherapi.com/v1/forecast.json'
      '?key=$_weatherApiKey&q=$la,$lo&days=6&aqi=no&alerts=no&lang=fr',
    );
    final r = await http.get(url).timeout(const Duration(seconds: 10));
    if (r.statusCode != 200) {
      throw Exception('WeatherAPI HTTP ${r.statusCode}');
    }
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    final loc = j['location'] as Map<String, dynamic>;
    final cur = j['current'] as Map<String, dynamic>;
    final fc = (j['forecast']['forecastday'] as List).cast<Map<String, dynamic>>();

    // Nom du lieu — WeatherAPI fournit déjà la commune la plus proche
    String city = cityOverride ??
        (loc['name'] as String?)?.toUpperCase() ??
        '${la.toStringAsFixed(2)}, ${lo.toStringAsFixed(2)}';

    // Daily : 6 jours
    final daily = <DailyForecast>[
      for (final day in fc)
        DailyForecast(
          date: DateTime.parse(day['date'] as String),
          tempMaxC: (day['day']['maxtemp_c'] as num).toDouble(),
          tempMinC: (day['day']['mintemp_c'] as num).toDouble(),
          weatherCode: _mapWeatherApiCode(
              (day['day']['condition']['code'] as num).toInt()),
        ),
    ];

    // Hourly : on aplatit toutes les heures de tous les jours du forecast
    final hourly = <HourlyPoint>[];
    for (final day in fc) {
      final hours = (day['hour'] as List).cast<Map<String, dynamic>>();
      for (final h in hours) {
        hourly.add(HourlyPoint(
          time: DateTime.parse((h['time'] as String).replaceAll(' ', 'T')),
          precipProb: (h['chance_of_rain'] as num?)?.toInt() ?? 0,
          humidity: (h['humidity'] as num?)?.toInt() ?? 0,
        ));
      }
    }

    return WeatherData(
      city: city,
      tempC: (cur['temp_c'] as num).toDouble(),
      feelsLikeC: (cur['feelslike_c'] as num).toDouble(),
      humidity: (cur['humidity'] as num).toInt(),
      windKmh: (cur['wind_kph'] as num).toDouble(),
      precipitationMm: (cur['precip_mm'] as num?)?.toDouble() ?? 0,
      uvIndex: (cur['uv'] as num?)?.toDouble() ?? 0,
      weatherCode: _mapWeatherApiCode((cur['condition']['code'] as num).toInt()),
      daily: daily,
      hourly: hourly,
    );
  }

  /// Traduit les codes WeatherAPI.com (1000-1282) vers nos codes WMO
  /// (utilisés par codeToLabel / codeToIcon).
  static int _mapWeatherApiCode(int t) {
    if (t == 1000) return 0;                    // Sunny / Clear → Ensoleillé
    if (t == 1003) return 1;                    // Partly cloudy
    if (t == 1006 || t == 1009) return 2;       // Cloudy / Overcast → Nuageux
    if (t == 1030 || t == 1135 || t == 1147) return 45; // Mist / Fog → Brouillard
    if (t == 1063 || t == 1150 || t == 1153 ||
        t == 1168 || t == 1171 || t == 1180 ||
        t == 1183) {
      return 51; // Drizzle / light rain → Bruine
    }
    if (t == 1186 || t == 1189 || t == 1192 ||
        t == 1195 || t == 1198 || t == 1201) {
      return 61; // Rain → Pluie
    }
    if (t == 1240 || t == 1243 || t == 1246) return 80; // Showers → Averses
    if (t == 1066 || t == 1069 || t == 1072 ||
        t == 1114 || t == 1117 ||
        (t >= 1204 && t <= 1237) ||
        (t >= 1249 && t <= 1264)) {
      return 71; // Snow / sleet
    }
    if (t == 1087 || t == 1273 || t == 1276 ||
        t == 1279 || t == 1282) {
      return 95; // Thunder
    }
    return 1; // défaut neutre
  }

  // ============== OPEN-METEO (~13 km) — FALLBACK ==============
  static Future<WeatherData> _fetchOpenMeteo(
      double la, double lo, String city) async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$la&longitude=$lo'
      '&current=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m,uv_index'
      '&hourly=precipitation_probability,relative_humidity_2m'
      '&daily=temperature_2m_max,temperature_2m_min,weather_code'
      '&timezone=auto&forecast_days=6',
    );
    final r = await http.get(url).timeout(const Duration(seconds: 10));
    if (r.statusCode != 200) {
      throw Exception('Météo indisponible (${r.statusCode})');
    }
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    final cur = j['current'] as Map<String, dynamic>;
    final d = j['daily'] as Map<String, dynamic>;
    final times = (d['time'] as List).cast<String>();
    final tMax = (d['temperature_2m_max'] as List).cast<num>();
    final tMin = (d['temperature_2m_min'] as List).cast<num>();
    final codes = (d['weather_code'] as List).cast<num>();

    final daily = <DailyForecast>[
      for (int i = 0; i < times.length; i++)
        DailyForecast(
          date: DateTime.parse(times[i]),
          tempMaxC: tMax[i].toDouble(),
          tempMinC: tMin[i].toDouble(),
          weatherCode: codes[i].toInt(),
        ),
    ];

    final hourly = <HourlyPoint>[];
    final h = j['hourly'] as Map<String, dynamic>?;
    if (h != null) {
      final ht = (h['time'] as List?)?.cast<String>() ?? const [];
      final hp = (h['precipitation_probability'] as List?)?.cast<num?>() ?? const [];
      final hh = (h['relative_humidity_2m'] as List?)?.cast<num?>() ?? const [];
      for (int i = 0; i < ht.length; i++) {
        hourly.add(HourlyPoint(
          time: DateTime.parse(ht[i]),
          precipProb: i < hp.length ? (hp[i]?.toInt() ?? 0) : 0,
          humidity: i < hh.length ? (hh[i]?.toInt() ?? 0) : 0,
        ));
      }
    }

    return WeatherData(
      city: city,
      tempC: (cur['temperature_2m'] as num).toDouble(),
      feelsLikeC: (cur['apparent_temperature'] as num).toDouble(),
      humidity: (cur['relative_humidity_2m'] as num).toInt(),
      windKmh: (cur['wind_speed_10m'] as num).toDouble(),
      precipitationMm: (cur['precipitation'] as num).toDouble(),
      uvIndex: (cur['uv_index'] as num?)?.toDouble() ?? 0,
      weatherCode: (cur['weather_code'] as num).toInt(),
      daily: daily,
      hourly: hourly,
    );
  }

  static String codeToLabel(int c) {
    if (c == 0) return 'Ensoleillé';
    if (c <= 3) return 'Nuageux';
    if (c <= 48) return 'Brouillard';
    if (c <= 57) return 'Bruine';
    if (c <= 67) return 'Pluie';
    if (c <= 77) return 'Neige';
    if (c <= 82) return 'Averses';
    if (c <= 86) return 'Neige';
    return 'Orage';
  }

  static IconData codeToIcon(int c) {
    if (c == 0) return Icons.wb_sunny_rounded;
    if (c <= 3) return Icons.wb_cloudy_rounded;
    if (c <= 48) return Icons.cloud_rounded;
    if (c <= 57) return Icons.grain_rounded;
    if (c <= 67) return Icons.umbrella_rounded;
    if (c <= 77) return Icons.ac_unit_rounded;
    if (c <= 82) return Icons.grain_rounded;
    return Icons.thunderstorm_rounded;
  }

  static String uvLabel(double uv) {
    if (uv < 3) return 'Faible';
    if (uv < 6) return 'Modéré';
    if (uv < 8) return 'Élevé';
    if (uv < 11) return 'Fort';
    return 'Extrême';
  }
}
