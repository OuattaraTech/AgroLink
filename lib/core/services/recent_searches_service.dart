import 'package:shared_preferences/shared_preferences.dart';

/// Historique local des recherches dans le marché (max 8 entrées).
class RecentSearchesService {
  static const _key = 'recent_searches_marche';
  static const _max = 8;

  static Future<List<String>> all() async {
    final p = await SharedPreferences.getInstance();
    return p.getStringList(_key) ?? const <String>[];
  }

  static Future<void> add(String term) async {
    final t = term.trim();
    if (t.isEmpty) return;
    final p = await SharedPreferences.getInstance();
    final list = (p.getStringList(_key) ?? <String>[])
      ..removeWhere((e) => e.toLowerCase() == t.toLowerCase())
      ..insert(0, t);
    if (list.length > _max) list.removeRange(_max, list.length);
    await p.setStringList(_key, list);
  }

  static Future<void> remove(String term) async {
    final p = await SharedPreferences.getInstance();
    final list = (p.getStringList(_key) ?? <String>[])
      ..removeWhere((e) => e.toLowerCase() == term.toLowerCase());
    await p.setStringList(_key, list);
  }

  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
  }
}
