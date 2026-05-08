import 'package:shared_preferences/shared_preferences.dart';

/// Service local des cultures déclarées par le producteur.
/// Stocké en SharedPreferences (pas de backend) — fonctionne aussi hors ligne.
class MesCulturesService {
  static const _key = 'mes_cultures';

  /// Liste actuelle des cultures déclarées.
  static Future<List<String>> all() async {
    final p = await SharedPreferences.getInstance();
    return p.getStringList(_key) ?? const <String>[];
  }

  /// Set complet (pratique pour les comparaisons).
  static Future<Set<String>> asSet() async => (await all()).toSet();

  /// Remplace la liste complète.
  static Future<void> save(List<String> cultures) async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_key, cultures);
  }

  /// Vérifie si une culture est dans la liste de l'utilisateur.
  static Future<bool> contains(String culture) async {
    final s = await asSet();
    return s.contains(culture);
  }

  /// Bascule l'inclusion d'une culture. Retourne le nouvel état.
  static Future<bool> toggle(String culture) async {
    final list = (await all()).toList();
    final added = !list.contains(culture);
    if (added) {
      list.add(culture);
    } else {
      list.remove(culture);
    }
    list.sort();
    await save(list);
    return added;
  }

  /// Vide la sélection.
  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
  }
}
