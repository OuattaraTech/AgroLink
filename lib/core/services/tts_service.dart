import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service de synthèse vocale (Text-to-Speech) en français.
/// Utilise le moteur TTS natif Android / iOS — 100 % hors ligne.
///
/// Ne pas oublier d'appeler `init()` au démarrage de l'app.
class TtsService extends ChangeNotifier {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  /// Texte en cours de lecture (null si pas en lecture).
  String? _speakingText;
  String? get speakingText => _speakingText;
  bool get isSpeaking => _speakingText != null;

  /// Vitesse de lecture (0.4 = lent, 1.0 = normal, 1.5 = rapide).
  double _speed = 0.55; // Volontairement un peu lent pour la compréhension
  double get speed => _speed;

  static const _kSpeed = 'tts_speed';

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    final prefs = await SharedPreferences.getInstance();
    _speed = prefs.getDouble(_kSpeed) ?? 0.55;

    await _tts.setLanguage('fr-FR');
    await _tts.setSpeechRate(_speed);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);

    _tts.setCompletionHandler(() {
      _speakingText = null;
      notifyListeners();
    });
    _tts.setCancelHandler(() {
      _speakingText = null;
      notifyListeners();
    });
    _tts.setErrorHandler((_) {
      _speakingText = null;
      notifyListeners();
    });
  }

  Future<void> speak(String text) async {
    if (!_initialized) await init();
    final clean = _clean(text);
    if (clean.isEmpty) return;

    if (_speakingText != null) {
      await stop();
    }
    _speakingText = clean;
    notifyListeners();
    try {
      await _tts.speak(clean);
    } catch (_) {
      _speakingText = null;
      notifyListeners();
    }
  }

  Future<void> stop() async {
    if (!_initialized) await init();
    try {
      await _tts.stop();
    } catch (_) {/* ignore */}
    _speakingText = null;
    notifyListeners();
  }

  /// Bascule lecture/arrêt pour un texte donné.
  /// Si ce même texte est déjà en lecture → arrête. Sinon → lance.
  Future<void> toggle(String text) async {
    final clean = _clean(text);
    if (_speakingText == clean) {
      await stop();
    } else {
      await speak(clean);
    }
  }

  Future<void> setSpeed(double s) async {
    if (!_initialized) await init();
    _speed = s.clamp(0.3, 1.5);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kSpeed, _speed);
    await _tts.setSpeechRate(_speed);
    notifyListeners();
  }

  /// Nettoyage : enlève emojis et caractères qui se prononcent mal.
  String _clean(String s) => s
      .replaceAll(RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]', unicode: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
