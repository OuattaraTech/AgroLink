import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class Annonce {
  final String id;
  final String userId;
  final String nom;
  final String categorie;
  final double prix;
  final double stock;
  final String description;
  final String lieu;
  final String? region;
  final String telephone;
  final String? vendeurNom;
  final double? latitude;
  final double? longitude;
  final List<String> photos;
  final DateTime createdAt;

  Annonce({
    required this.id,
    required this.userId,
    required this.nom,
    required this.categorie,
    required this.prix,
    required this.stock,
    required this.description,
    required this.lieu,
    required this.telephone,
    required this.createdAt,
    required this.photos,
    this.region,
    this.vendeurNom,
    this.latitude,
    this.longitude,
  });

  String? get photoPrincipale => photos.isEmpty ? null : photos.first;

  factory Annonce.fromMap(Map<String, dynamic> m) {
    final profile = m['profiles'] as Map<String, dynamic>?;
    final rawPhotos = m['photos'];
    final photos = rawPhotos is List
        ? rawPhotos.map((e) => e.toString()).where((s) => s.isNotEmpty).toList()
        : <String>[];
    return Annonce(
      id: m['id'].toString(),
      userId: m['user_id'] as String,
      nom: (m['nom'] as String?) ?? '',
      categorie: (m['categorie'] as String?) ?? 'autre',
      prix: (m['prix'] as num?)?.toDouble() ?? 0,
      stock: (m['stock'] as num?)?.toDouble() ?? 0,
      description: (m['description'] as String?) ?? '',
      lieu: (m['lieu'] as String?) ?? '',
      region: m['region'] as String?,
      telephone: (m['telephone'] as String?) ?? '',
      vendeurNom: profile?['nom'] as String?,
      latitude: (m['latitude'] as num?)?.toDouble(),
      longitude: (m['longitude'] as num?)?.toDouble(),
      photos: photos,
      createdAt: DateTime.parse(m['created_at'] as String),
    );
  }
}

class AnnoncesService {
  static const String _bucket = 'annonces-photos';
  static SupabaseClient get _c => Supabase.instance.client;

  static Future<List<Annonce>> list({
    String? categorie,
    String? region,
    String? search,
  }) async {
    if (!SupabaseConfig.isConfigured) return [];
    var q = _c.from('annonces').select('*, profiles(nom)');
    if (categorie != null && categorie != 'tous') {
      q = q.eq('categorie', categorie);
    }
    if (region != null && region.isNotEmpty) {
      q = q.eq('region', region);
    }
    if (search != null && search.isNotEmpty) {
      q = q.ilike('nom', '%$search%');
    }
    final rows = await q.order('created_at', ascending: false).limit(50);
    return (rows as List).map((r) => Annonce.fromMap(r as Map<String, dynamic>)).toList();
  }

  static Future<Annonce> getById(String id) async {
    final row = await _c.from('annonces').select('*, profiles(nom)').eq('id', id).single();
    return Annonce.fromMap(row);
  }

  /// Annonces actives d'un producteur (vue publique).
  static Future<List<Annonce>> listByUser(String userId, {int limit = 20}) async {
    if (!SupabaseConfig.isConfigured) return [];
    final rows = await _c
        .from('annonces')
        .select('*, profiles(nom)')
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(limit);
    return (rows as List)
        .map((r) => Annonce.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  /// Upload une photo locale vers Supabase Storage et retourne l'URL publique.
  static Future<String> uploadPhoto(File file) async {
    final uid = _c.auth.currentUser?.id;
    if (uid == null) throw Exception('Connexion requise.');
    final ext = file.path.split('.').last.toLowerCase();
    final safeExt = ['jpg', 'jpeg', 'png', 'webp'].contains(ext) ? ext : 'jpg';
    final name = DateTime.now().microsecondsSinceEpoch.toString();
    final path = '$uid/$name.$safeExt';
    await _c.storage.from(_bucket).upload(
          path,
          file,
          fileOptions: FileOptions(
            contentType: 'image/$safeExt',
            upsert: false,
          ),
        );
    return _c.storage.from(_bucket).getPublicUrl(path);
  }

  static Future<List<String>> uploadPhotos(List<File> files) async {
    final urls = <String>[];
    for (final f in files) {
      urls.add(await uploadPhoto(f));
    }
    return urls;
  }

  static Future<Annonce> create({
    required String nom,
    required String categorie,
    required double prix,
    required double stock,
    required String description,
    required String lieu,
    required String telephone,
    String? region,
    double? latitude,
    double? longitude,
    List<String> photos = const [],
  }) async {
    final uid = _c.auth.currentUser?.id;
    if (uid == null) throw Exception('Vous devez être connecté.');
    final row = await _c.from('annonces').insert({
      'user_id': uid,
      'nom': nom,
      'categorie': categorie,
      'prix': prix,
      'stock': stock,
      'description': description,
      'lieu': lieu,
      'region': region,
      'telephone': telephone,
      'latitude': latitude,
      'longitude': longitude,
      'photos': photos,
    }).select('*, profiles(nom)').single();
    return Annonce.fromMap(row);
  }

  static Future<void> delete(String id) async {
    await _c.from('annonces').delete().eq('id', id);
  }
}
