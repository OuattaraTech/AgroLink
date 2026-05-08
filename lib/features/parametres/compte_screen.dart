import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/profile_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/theme/app_colors.dart';

class CompteScreen extends StatefulWidget {
  const CompteScreen({super.key});

  @override
  State<CompteScreen> createState() => _CompteScreenState();
}

class _CompteScreenState extends State<CompteScreen> {
  final _nomCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _adresseCtrl = TextEditingController();

  static const _kShowNumber = 'privacy_show_number';
  static const _kShareGps = 'privacy_share_gps';

  UserProfile? _me;
  bool _loading = true;
  bool _saving = false;
  bool _showNumber = true;
  bool _shareGps = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _saveFlag(String key, bool v) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(key, v);
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _telCtrl.dispose();
    _emailCtrl.dispose();
    _adresseCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final p = await ProfileService.currentProfile();
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _me = p;
      _nomCtrl.text = p?.nom ?? '';
      _telCtrl.text = p?.telephone ?? '';
      _emailCtrl.text = p?.email ?? '';
      _adresseCtrl.text = p?.adresse ?? '';
      _showNumber = prefs.getBool(_kShowNumber) ?? true;
      _shareGps = prefs.getBool(_kShareGps) ?? false;
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!SupabaseConfig.isConfigured) {
      _msg('Supabase non configuré.');
      return;
    }
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      _msg('Non connecté.');
      return;
    }
    setState(() => _saving = true);
    try {
      await Supabase.instance.client.from('profiles').upsert({
        'id': user.id,
        'nom': _nomCtrl.text.trim(),
        'telephone': _telCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'adresse': _adresseCtrl.text.trim(),
      });
      if (_emailCtrl.text.trim() != (_me?.email ?? '') && _emailCtrl.text.trim().isNotEmpty) {
        await Supabase.instance.client.auth.updateUser(
          UserAttributes(email: _emailCtrl.text.trim()),
        );
      }
      if (!mounted) return;
      _msg('Modifications enregistrées ✓');
      await _load();
    } catch (e) {
      _msg('Erreur : $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changePassword() async {
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Nouveau mot de passe'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: newCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Nouveau mot de passe'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirmer'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Valider')),
        ],
      ),
    );
    if (ok != true) return;
    final np = newCtrl.text;
    if (np.length < 8) {
      _msg('Minimum 8 caractères.');
      return;
    }
    if (np != confirmCtrl.text) {
      _msg('Les mots de passe ne correspondent pas.');
      return;
    }
    try {
      await Supabase.instance.client.auth.updateUser(UserAttributes(password: np));
      _msg('Mot de passe mis à jour ✓');
    } catch (e) {
      _msg('Erreur : $e');
    }
  }

  Future<void> _logout() async {
    final ok = await _confirm('Se déconnecter ?', 'Vous devrez entrer vos identifiants pour vous reconnecter.');
    if (ok != true) return;
    await AuthService.signOut();
    await SettingsService.setUserMode(UserMode.none);
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.welcome, (r) => false);
  }

  Future<void> _deleteAccount() async {
    final ok = await _confirm(
      'Supprimer mon compte ?',
      'Cette action est définitive. Vos annonces, photos et historique seront effacés sous 30 jours.',
      danger: true,
    );
    if (ok != true) return;
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid != null) {
        await Supabase.instance.client.from('profiles').delete().eq('id', uid);
      }
      await AuthService.signOut();
      await SettingsService.setUserMode(UserMode.none);
      if (!mounted) return;
      _msg('Compte supprimé.');
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.welcome, (r) => false);
    } catch (e) {
      _msg('Erreur : $e');
    }
  }

  Future<bool?> _confirm(String title, String body, {bool danger = false}) => showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: Colors.white,
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(
                foregroundColor: danger ? AppColors.error : AppColors.primary,
              ),
              child: Text(danger ? 'Supprimer' : 'Confirmer'),
            ),
          ],
        ),
      );

  void _msg(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Paramètres du compte',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              children: [
                _headerCard(),
                const SizedBox(height: 20),
                _sectionTitle('INFORMATIONS PERSONNELLES'),
                const SizedBox(height: 10),
                _card(
                  child: Column(
                    children: [
                      _field(_nomCtrl, 'Nom complet', Icons.person_rounded),
                      const SizedBox(height: 14),
                      _field(_telCtrl, 'Numéro de téléphone', Icons.call_rounded,
                          type: TextInputType.phone,
                          hint: 'Ce numéro est affiché sur vos annonces.'),
                      const SizedBox(height: 14),
                      _field(_emailCtrl, 'Adresse email', Icons.mail_rounded,
                          type: TextInputType.emailAddress),
                      const SizedBox(height: 14),
                      _field(_adresseCtrl, 'Adresse', Icons.place_rounded),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: _saving
                            ? const SizedBox(
                                width: 20, height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                              )
                            : const Text('Enregistrer les modifications',
                                style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.6)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _sectionTitle('SÉCURITÉ'),
                const SizedBox(height: 10),
                _card(
                  padded: false,
                  child: Column(
                    children: [
                      _navTile(Icons.lock_reset_rounded, 'Changer le mot de passe', '', _changePassword),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _sectionTitle('CONFIDENTIALITÉ'),
                const SizedBox(height: 10),
                _card(
                  padded: false,
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: _showNumber,
                        onChanged: (v) {
                          setState(() => _showNumber = v);
                          _saveFlag(_kShowNumber, v);
                          _msg(v
                              ? 'Numéro visible sur vos annonces'
                              : 'Numéro masqué sur vos annonces');
                        },
                        activeThumbColor: AppColors.primary,
                        title: const Text('Afficher mon numéro sur les annonces',
                            style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.darkText)),
                        secondary: const Icon(Icons.visibility_rounded, color: AppColors.primary),
                      ),
                      _divider(),
                      SwitchListTile(
                        value: _shareGps,
                        onChanged: (v) {
                          setState(() => _shareGps = v);
                          _saveFlag(_kShareGps, v);
                          _msg(v ? 'Position GPS partagée' : 'Position GPS privée');
                        },
                        activeThumbColor: AppColors.primary,
                        title: const Text('Partager ma position GPS',
                            style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.darkText)),
                        secondary: const Icon(Icons.my_location_rounded, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _sectionTitle('ZONE SENSIBLE', color: AppColors.error),
                const SizedBox(height: 10),
                _card(
                  padded: false,
                  child: Column(
                    children: [
                      _navTile(Icons.logout_rounded, 'Se déconnecter', '', _logout,
                          iconColor: AppColors.secondary),
                      _divider(),
                      _navTile(Icons.delete_forever_rounded, 'Supprimer mon compte', '', _deleteAccount,
                          iconColor: AppColors.error, textColor: AppColors.error),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    "La suppression de votre compte est définitive : vos annonces, photos et historique de diagnostic seront effacés dans les 30 jours.",
                    style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant, height: 1.5),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _headerCard() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              width: 56, height: 56,
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(_me?.initiales ?? '?',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_me?.nom ?? '—',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkText, fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(
                    _me == null ? 'Non connecté' : '${ProfileService.roleLabel(_me!.role)} · Compte vérifié',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w700, letterSpacing: 0.6),
                  ),
                ],
              ),
            ),
            const Icon(Icons.verified_rounded, color: AppColors.primary),
          ],
        ),
      );

  Widget _sectionTitle(String t, {Color color = AppColors.onSurfaceVariant}) => Text(t,
      style: TextStyle(
          fontSize: 11, letterSpacing: 1.2, color: color, fontWeight: FontWeight.w800));

  Widget _card({required Widget child, bool padded = true}) => Container(
        padding: padded ? const EdgeInsets.all(16) : EdgeInsets.zero,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
        ),
        child: child,
      );

  Widget _field(TextEditingController c, String label, IconData icon,
      {TextInputType type = TextInputType.text, String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: c,
          keyboardType: type,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
            filled: true,
            fillColor: AppColors.surfaceContainer,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.outlineVariant.withValues(alpha: 0.6)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.outlineVariant.withValues(alpha: 0.6)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
            ),
          ),
        ),
        if (hint != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(hint,
                style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant)),
          ),
        ],
      ],
    );
  }

  Widget _navTile(IconData icon, String title, String trailing, VoidCallback onTap,
          {Color iconColor = AppColors.primary, Color textColor = AppColors.darkText}) =>
      ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        leading: Icon(icon, color: iconColor),
        title: Text(title,
            style: TextStyle(fontWeight: FontWeight.w600, color: textColor)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing.isNotEmpty)
              Text(trailing,
                  style: const TextStyle(color: AppColors.outline, fontWeight: FontWeight.w700, fontSize: 12)),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: AppColors.outline),
          ],
        ),
      );

  Widget _divider() => const Divider(height: 1, color: AppColors.surfaceContainer, indent: 16, endIndent: 16);
}
