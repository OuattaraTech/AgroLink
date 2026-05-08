import 'package:shared_preferences/shared_preferences.dart';

/// Suit les tutoriels d'aide déjà consultés par l'utilisateur (par clé d'écran).
/// Permet d'auto-afficher le tutoriel à la 1re visite, puis de le rendre disponible
/// à la demande via le bouton ❔ dans l'app bar.
class HelpService {
  static const _prefix = 'help_seen_';

  static Future<bool> isSeen(String key) async {
    final p = await SharedPreferences.getInstance();
    return p.getBool('$_prefix$key') ?? false;
  }

  static Future<void> markSeen(String key) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('$_prefix$key', true);
  }

  /// Réinitialise tous les tutoriels (utile pour debug ou option "Revoir les guides").
  static Future<void> resetAll() async {
    final p = await SharedPreferences.getInstance();
    final keys = p.getKeys().where((k) => k.startsWith(_prefix)).toList();
    for (final k in keys) {
      await p.remove(k);
    }
  }
}
