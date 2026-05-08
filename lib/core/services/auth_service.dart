import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class AuthService {
  static SupabaseClient? get _client => SupabaseConfig.isConfigured ? Supabase.instance.client : null;

  static User? get currentUser => _client?.auth.currentUser;
  static bool get isLoggedIn => currentUser != null;

  static Future<AuthResponse> signIn({required String email, required String password}) async {
    final c = _client;
    if (c == null) throw Exception('Supabase non configuré');
    return c.auth.signInWithPassword(email: email, password: password);
  }

  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String nom,
    required String telephone,
    required String role,
  }) async {
    final c = _client;
    if (c == null) throw Exception('Supabase non configuré');
    final res = await c.auth.signUp(
      email: email,
      password: password,
      data: {'nom': nom, 'telephone': telephone, 'role': role},
    );
    final uid = res.user?.id;
    if (uid != null) {
      await c.from('profiles').upsert({
        'id': uid,
        'nom': nom,
        'telephone': telephone,
        'role': role,
        'email': email,
      });
    }
    return res;
  }

  static Future<void> signOut() async {
    await _client?.auth.signOut();
  }

  static Future<void> resetPassword(String email) async {
    final c = _client;
    if (c == null) throw Exception('Supabase non configuré');
    await c.auth.resetPasswordForEmail(email);
  }

  static Future<AuthResponse> signUpWithPhone({
    required String phone,
    required String password,
    required String nom,
    required String role,
  }) async {
    final c = _client;
    if (c == null) throw Exception('Supabase non configuré');
    final res = await c.auth.signUp(
      phone: phone,
      password: password,
      data: {'nom': nom, 'telephone': phone, 'role': role},
    );
    final uid = res.user?.id;
    if (uid != null) {
      await c.from('profiles').upsert({
        'id': uid,
        'nom': nom,
        'telephone': phone,
        'role': role,
      });
    }
    return res;
  }

  static Future<bool> signInWithGoogle() async {
    final c = _client;
    if (c == null) throw Exception('Supabase non configuré');
    return c.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.supabase.agrolink://login-callback/',
    );
  }
}
