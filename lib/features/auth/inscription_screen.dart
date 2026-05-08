import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/config/supabase_config.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/theme/app_colors.dart';

class InscriptionScreen extends StatefulWidget {
  const InscriptionScreen({super.key});

  @override
  State<InscriptionScreen> createState() => _InscriptionScreenState();
}

class _InscriptionScreenState extends State<InscriptionScreen> {
  final _nom = TextEditingController();
  final _contact = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  static const _role = 'producteur';

  @override
  void dispose() {
    _nom.dispose();
    _contact.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _sInscrire() async {
    if (!SupabaseConfig.isConfigured) {
      Navigator.pushReplacementNamed(context, AppRoutes.accueil);
      return;
    }
    final nom = _nom.text.trim();
    final contact = _contact.text.trim();
    final pwd = _password.text;
    if (nom.isEmpty || contact.isEmpty || pwd.isEmpty) {
      _msg('Veuillez remplir tous les champs.');
      return;
    }
    if (pwd.length < 6) {
      _msg('Mot de passe trop court (min. 6 caractères).');
      return;
    }
    final isEmail = contact.contains('@');
    final phoneRegex = RegExp(r'^\+?[\d\s()-]{8,}$');
    final isPhone = !isEmail && phoneRegex.hasMatch(contact);
    if (!isEmail && !isPhone) {
      _msg('Saisissez un email valide ou un numéro de téléphone.');
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _loading = true);
    try {
      if (isEmail) {
        await AuthService.signUp(
          email: contact,
          password: pwd,
          nom: nom,
          telephone: '',
          role: _role,
        );
      } else {
        final phone = contact.startsWith('+')
            ? contact.replaceAll(RegExp(r'\s'), '')
            : '+225${contact.replaceAll(RegExp(r'[^\d]'), '')}';
        await AuthService.signUpWithPhone(
          phone: phone,
          password: pwd,
          nom: nom,
          role: _role,
        );
      }
      await SettingsService.setUserMode(UserMode.producteur);
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      Navigator.pushReplacementNamed(context, AppRoutes.accueil);
    } catch (e) {
      _msg('Inscription échouée : $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _msg(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAF7),
        title: const Text('Créer un compte'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                          Icons.eco_rounded,
                          color: AppColors.primaryContainer,
                          size: 48),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Bienvenue sur AgroLink',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.darkText)),
                  const SizedBox(height: 6),
                  const Text('Rejoignez la communauté AgroLink CI',
                      style: TextStyle(fontSize: 15, color: AppColors.onSurfaceVariant)),
                ],
              ),
              const SizedBox(height: 32),
              _FormCard(children: [
                _label('NOM COMPLET'),
                const SizedBox(height: 6),
                TextField(
                  controller: _nom,
                  decoration: const InputDecoration(hintText: 'Entrez votre nom'),
                ),
                const SizedBox(height: 20),
                _label('EMAIL OU TÉLÉPHONE'),
                const SizedBox(height: 6),
                TextField(
                  controller: _contact,
                  decoration: const InputDecoration(hintText: 'example@agro.ci ou 07...'),
                ),
              ]),
              const SizedBox(height: 16),
              _FormCard(children: [
                _label('MOT DE PASSE'),
                const SizedBox(height: 6),
                TextField(
                  controller: _password,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    hintText: 'Minimum 8 caractères',
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: AppColors.outline),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryFixed.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.agriculture_rounded, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Inscription en tant que Producteur',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loading ? null : _sInscrire,
                child: _loading
                    ? const SizedBox(
                        height: 22, width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                      )
                    : const Text("S'inscrire"),
              ),
              const SizedBox(height: 16),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Déjà un compte ?',
                        style: TextStyle(color: AppColors.onSurfaceVariant)),
                    TextButton(
                      onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.connexion),
                      child: const Text('Se connecter',
                          style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "En vous inscrivant, vous acceptez nos Conditions Générales d'Utilisation et notre Politique de Confidentialité.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.outline, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(left: 2),
        child: Text(t,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppColors.outline,
            )),
      );
}

class _FormCard extends StatelessWidget {
  final List<Widget> children;
  const _FormCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
        border: Border.all(color: const Color(0xFFE8EBE3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}
