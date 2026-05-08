import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/theme/app_colors.dart';

class ConnexionScreen extends StatefulWidget {
  const ConnexionScreen({super.key});

  @override
  State<ConnexionScreen> createState() => _ConnexionScreenState();
}

class _ConnexionScreenState extends State<ConnexionScreen> {
  final _identifiant = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    if (SupabaseConfig.isConfigured) {
      _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
        if (data.event == AuthChangeEvent.signedIn && mounted) {
          await SettingsService.setUserMode(UserMode.producteur);
          if (!mounted) return;
          Navigator.pushReplacementNamed(context, AppRoutes.accueil);
        }
      });
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _identifiant.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _seConnecter() async {
    if (!SupabaseConfig.isConfigured) {
      Navigator.pushReplacementNamed(context, AppRoutes.accueil);
      return;
    }
    final email = _identifiant.text.trim();
    final pwd = _password.text;
    if (email.isEmpty || pwd.isEmpty) {
      _msg('Veuillez remplir tous les champs.');
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _loading = true);
    try {
      await AuthService.signIn(email: email, password: pwd);
      await SettingsService.setUserMode(UserMode.producteur);
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      Navigator.pushReplacementNamed(context, AppRoutes.accueil);
    } catch (e) {
      _msg('Connexion échouée : ${_clean(e)}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _clean(Object e) => e.toString().replaceFirst('AuthException(', '').replaceAll(')', '');
  void _msg(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _motDePasseOublie() async {
    if (!SupabaseConfig.isConfigured) {
      _msg('Supabase non configuré');
      return;
    }
    final email = _identifiant.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _msg('Saisissez votre email puis appuyez à nouveau.');
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthService.resetPassword(email);
      _msg('Email de réinitialisation envoyé à $email');
    } catch (e) {
      _msg('Erreur : ${_clean(e)}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _googleSignIn() async {
    if (!SupabaseConfig.isConfigured) {
      _msg('Supabase non configuré');
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthService.signInWithGoogle();
    } catch (e) {
      _msg('Connexion Google échouée : ${_clean(e)}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -80,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -60,
              left: -60,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24).copyWith(top: 56),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 48),
                    Column(
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2)),
                            ],
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Image.asset(
                            'assets/images/logo.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                                Icons.agriculture_rounded,
                                color: AppColors.primaryContainer,
                                size: 48),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'AGROLINK CI',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryContainer,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    const Text(
                      'Bienvenue',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.darkText),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Connectez-vous pour accéder à vos services',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 32),
                    _buildLabel('EMAIL OU TÉLÉPHONE'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _identifiant,
                      decoration: const InputDecoration(
                        hintText: 'Entrez vos identifiants',
                        prefixIcon: Icon(Icons.mail_outline_rounded, color: AppColors.outline),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildLabel('MOT DE PASSE'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _password,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        hintText: '••••••••',
                        prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.outline),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              color: AppColors.outline),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _loading ? null : _motDePasseOublie,
                        child: const Text('Mot de passe oublié ?',
                            style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _loading ? null : _seConnecter,
                      child: _loading
                          ? const SizedBox(
                              height: 22, width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                            )
                          : const Text('Se connecter'),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _loading ? null : _googleSignIn,
                      icon: const Icon(Icons.g_mobiledata, size: 28),
                      label: const Text('Continuer avec Google'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.darkText,
                        backgroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(children: const [
                      Expanded(child: Divider(color: AppColors.outlineVariant)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('OU',
                            style: TextStyle(fontSize: 12, color: AppColors.outline, fontWeight: FontWeight.w700)),
                      ),
                      Expanded(child: Divider(color: AppColors.outlineVariant)),
                    ]),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.inscription),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryContainer,
                        side: const BorderSide(color: AppColors.primaryContainer, width: 2),
                      ),
                      child: const Text('Créer un compte'),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      "En vous connectant, vous acceptez les Conditions Générales d'Utilisation et la Politique de Confidentialité.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 4,
              left: 4,
              child: Material(
                color: Colors.transparent,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: AppColors.primary),
                  tooltip: 'Retour',
                  onPressed: () async {
                    await SettingsService.setUserMode(UserMode.none);
                    if (!context.mounted) return;
                    Navigator.pushReplacementNamed(context, AppRoutes.welcome);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text(text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: AppColors.onSurfaceVariant,
            )),
      );
}
