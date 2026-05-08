import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class UserProfile {
  final String id;
  final String nom;
  final String email;
  final String telephone;
  final String role;
  final String? adresse;
  final String? avatarUrl;

  UserProfile({
    required this.id,
    required this.nom,
    required this.email,
    required this.telephone,
    required this.role,
    this.adresse,
    this.avatarUrl,
  });

  String get initiales {
    final parts = nom.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  factory UserProfile.fromMap(Map<String, dynamic> m) => UserProfile(
        id: m['id'] as String,
        nom: (m['nom'] as String?) ?? 'Sans nom',
        email: (m['email'] as String?) ?? '',
        telephone: (m['telephone'] as String?) ?? '',
        role: (m['role'] as String?) ?? 'producteur',
        adresse: m['adresse'] as String?,
        avatarUrl: m['avatar_url'] as String?,
      );
}

class ProfileStats {
  final int annonces;
  final int avis;
  final double note;
  const ProfileStats({required this.annonces, required this.avis, required this.note});
  static const empty = ProfileStats(annonces: 0, avis: 0, note: 0);
}

class ProfileService {
  static SupabaseClient get _c => Supabase.instance.client;

  static Future<UserProfile?> currentProfile() async {
    if (!SupabaseConfig.isConfigured) return null;
    final user = _c.auth.currentUser;
    if (user == null) return null;
    try {
      final row = await _c.from('profiles').select().eq('id', user.id).maybeSingle();
      if (row == null) {
        return UserProfile(
          id: user.id,
          nom: (user.userMetadata?['nom'] as String?) ?? 'Utilisateur',
          email: user.email ?? '',
          telephone: (user.userMetadata?['telephone'] as String?) ?? '',
          role: (user.userMetadata?['role'] as String?) ?? 'producteur',
        );
      }
      return UserProfile.fromMap(row);
    } catch (_) {
      return null;
    }
  }

  /// Récupère le profil public d'un autre utilisateur (vue acheteur sur producteur).
  /// Suppose que la table `profiles` autorise la lecture publique des champs nom/role/adresse/avatar.
  static Future<UserProfile?> publicProfile(String userId) async {
    if (!SupabaseConfig.isConfigured) return null;
    try {
      final row = await _c
          .from('profiles')
          .select('id, nom, role, adresse, avatar_url, telephone')
          .eq('id', userId)
          .maybeSingle();
      if (row == null) return null;
      // email n'est pas exposé publiquement
      return UserProfile.fromMap({...row, 'email': ''});
    } catch (_) {
      return null;
    }
  }

  static Future<ProfileStats> publicStats(String userId) async {
    if (!SupabaseConfig.isConfigured) return ProfileStats.empty;
    try {
      final count = await _c
          .from('annonces')
          .count(CountOption.exact)
          .eq('user_id', userId);
      return ProfileStats(annonces: count, avis: 0, note: 0);
    } catch (_) {
      return ProfileStats.empty;
    }
  }

  static Future<ProfileStats> currentStats() async {
    if (!SupabaseConfig.isConfigured) return ProfileStats.empty;
    final user = _c.auth.currentUser;
    if (user == null) return ProfileStats.empty;
    try {
      final count = await _c
          .from('annonces')
          .count(CountOption.exact)
          .eq('user_id', user.id);
      return ProfileStats(annonces: count, avis: 0, note: 0);
    } catch (_) {
      return ProfileStats.empty;
    }
  }

  static String roleLabel(String role) {
    switch (role) {
      case 'producteur':
      case 'producer':
        return 'PRODUCTEUR';
      case 'acheteur':
        return 'ACHETEUR';
      default:
        return role.toUpperCase();
    }
  }
}
