import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

enum PrixStatus { enAttente, valide, ecart }

PrixStatus _parseStatus(String? s) {
  switch (s) {
    case 'valide':
      return PrixStatus.valide;
    case 'ecart':
      return PrixStatus.ecart;
    default:
      return PrixStatus.enAttente;
  }
}

class PrixSignale {
  final String id;
  final String userId;
  final String produit;
  final String marche;
  final String lieu;
  final double prix;
  final String unite;
  final String? observation;
  final DateTime semaine;
  final PrixStatus status;
  final double? ecartPct;
  final double? prixOfficiel;
  final DateTime createdAt;

  PrixSignale({
    required this.id,
    required this.userId,
    required this.produit,
    required this.marche,
    required this.lieu,
    required this.prix,
    required this.unite,
    required this.observation,
    required this.semaine,
    required this.status,
    required this.ecartPct,
    required this.prixOfficiel,
    required this.createdAt,
  });

  factory PrixSignale.fromMap(Map<String, dynamic> m) => PrixSignale(
        id: m['id'] as String,
        userId: m['user_id'] as String,
        produit: m['produit'] as String,
        marche: m['marche'] as String,
        lieu: m['lieu'] as String,
        prix: (m['prix'] as num).toDouble(),
        unite: (m['unite'] as String?) ?? 'FCFA/kg',
        observation: m['observation'] as String?,
        semaine: DateTime.parse(m['semaine'] as String),
        status: _parseStatus(m['status'] as String?),
        ecartPct: (m['ecart_pct'] as num?)?.toDouble(),
        prixOfficiel: (m['prix_officiel'] as num?)?.toDouble(),
        createdAt: DateTime.parse(m['created_at'] as String),
      );
}

class PrixOfficiel {
  final String produit;
  final String marche;
  final DateTime semaine;
  final double prixMoyen;
  final String unite;
  final String source;

  PrixOfficiel({
    required this.produit,
    required this.marche,
    required this.semaine,
    required this.prixMoyen,
    required this.unite,
    required this.source,
  });

  factory PrixOfficiel.fromMap(Map<String, dynamic> m) => PrixOfficiel(
        produit: m['produit'] as String,
        marche: m['marche'] as String,
        semaine: DateTime.parse(m['semaine'] as String),
        prixMoyen: (m['prix_moyen'] as num).toDouble(),
        unite: (m['unite'] as String?) ?? 'FCFA/kg',
        source: (m['source'] as String?) ?? 'OCPV-CI',
      );
}

class PrixService {
  static SupabaseClient get _c => Supabase.instance.client;

  static const vivriers = <String>[
    'Manioc',
    'Igname',
    'Banane plantain',
    'Riz local',
    'Maïs',
    'Taro',
    'Sorgho',
    'Mil',
    'Patate douce',
    'Niébé',
    'Arachide',
  ];

  static Future<List<PrixOfficiel>> latestOfficials() async {
    if (!SupabaseConfig.isConfigured) return const [];
    final rows = await _c
        .from('prix_officiels')
        .select()
        .order('semaine', ascending: false)
        .limit(50);
    return (rows as List).map((e) => PrixOfficiel.fromMap(e as Map<String, dynamic>)).toList();
  }

  static Future<List<PrixSignale>> mesSignalements({int limit = 30}) async {
    if (!SupabaseConfig.isConfigured) return const [];
    final user = _c.auth.currentUser;
    if (user == null) return const [];
    final rows = await _c
        .from('prix_signales')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .limit(limit);
    return (rows as List).map((e) => PrixSignale.fromMap(e as Map<String, dynamic>)).toList();
  }

  static Future<PrixSignale> signaler({
    required String produit,
    required String marche,
    required String lieu,
    required double prix,
    String unite = 'FCFA/kg',
    String? observation,
  }) async {
    if (!SupabaseConfig.isConfigured) {
      throw Exception('Supabase non configuré');
    }
    final user = _c.auth.currentUser;
    if (user == null) throw Exception('Connectez-vous pour signaler un prix');
    final row = await _c
        .from('prix_signales')
        .insert({
          'user_id': user.id,
          'produit': produit,
          'marche': marche,
          'lieu': lieu,
          'prix': prix,
          'unite': unite,
          if (observation != null && observation.isNotEmpty) 'observation': observation,
        })
        .select()
        .single();
    return PrixSignale.fromMap(row);
  }
}
