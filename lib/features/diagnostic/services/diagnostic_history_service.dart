import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DiagnosticEntry {
  final String label;
  final double confidence;
  final String? imagePath;
  final DateTime date;

  DiagnosticEntry({
    required this.label,
    required this.confidence,
    required this.date,
    this.imagePath,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'confidence': confidence,
        'image_path': imagePath,
        'date': date.toIso8601String(),
      };

  factory DiagnosticEntry.fromJson(Map<String, dynamic> j) => DiagnosticEntry(
        label: j['label'] as String,
        confidence: (j['confidence'] as num).toDouble(),
        imagePath: j['image_path'] as String?,
        date: DateTime.parse(j['date'] as String),
      );
}

class DiagnosticHistoryService {
  static const _key = 'diagnostic_history';
  static const _maxEntries = 30;

  static Future<List<DiagnosticEntry>> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      return list.map(DiagnosticEntry.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<void> add(DiagnosticEntry entry) async {
    final current = await load();
    final updated = [entry, ...current].take(_maxEntries).toList();
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(updated.map((e) => e.toJson()).toList()));
  }

  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
  }

  /// Supprime une entrée précise — identifiée par (label + date au ms près).
  static Future<void> removeEntry(DiagnosticEntry entry) async {
    final current = await load();
    final updated = current.where((e) =>
        !(e.label == entry.label &&
          e.date.millisecondsSinceEpoch ==
              entry.date.millisecondsSinceEpoch)).toList();
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(updated.map((e) => e.toJson()).toList()));
  }
}
