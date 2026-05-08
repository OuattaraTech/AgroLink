import 'package:shared_preferences/shared_preferences.dart';

/// Service de gestion des annonces favorites — stockage local pur
/// (pas de backend, fonctionne aussi pour les acheteurs sans compte).
///
/// Format : liste d'IDs d'annonces sauvegardés dans SharedPreferences.
class FavorisService {
  static const _key = 'favoris_annonces';

  static Future<Set<String>> _load() async {
    final p = await SharedPreferences.getInstance();
    return (p.getStringList(_key) ?? const <String>[]).toSet();
  }

  static Future<void> _save(Set<String> ids) async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_key, ids.toList());
  }

  /// Retourne la liste complète des IDs en favoris (lecture rapide).
  static Future<List<String>> all() async {
    final s = await _load();
    return s.toList();
  }

  /// Retourne `true` si l'annonce est en favoris.
  static Future<bool> contains(String annonceId) async {
    final s = await _load();
    return s.contains(annonceId);
  }

  /// Ajoute un favori. Idempotent.
  static Future<void> add(String annonceId) async {
    final s = await _load();
    if (s.add(annonceId)) await _save(s);
  }

  /// Retire un favori. Idempotent.
  static Future<void> remove(String annonceId) async {
    final s = await _load();
    if (s.remove(annonceId)) await _save(s);
  }

  /// Bascule l'état favori. Retourne le nouvel état.
  static Future<bool> toggle(String annonceId) async {
    final s = await _load();
    final added = s.add(annonceId);
    if (!added) s.remove(annonceId);
    await _save(s);
    return added;
  }

  /// Retourne le nombre de favoris.
  static Future<int> count() async => (await _load()).length;
}
