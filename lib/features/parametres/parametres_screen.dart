import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/settings_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class ParametresScreen extends StatefulWidget {
  const ParametresScreen({super.key});

  @override
  State<ParametresScreen> createState() => _ParametresScreenState();
}

class _ParametresScreenState extends State<ParametresScreen> {
  AppSettings? _s;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await SettingsService.load();
    if (!mounted) return;
    setState(() => _s = s);
  }

  Future<void> _persist() async {
    if (_s != null) await SettingsService.save(_s!);
  }

  Future<void> _persistAndToast(bool v) async {
    await _persist();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(v ? 'Activé' : 'Désactivé'),
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ));
  }

  Future<void> _toggleAll(AppSettings s) async {
    final turnOn = !s.allNotificationsOn;
    setState(() => s.setAllNotifications(turnOn));
    await _persist();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(turnOn
            ? 'Toutes les notifications activées'
            : 'Toutes les notifications désactivées'),
        duration: const Duration(milliseconds: 1400),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Paramètres',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
      ),
      body: s == null
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              children: [
                _sectionTitle('ALERTES ET PRIX'),
                const SizedBox(height: 10),
                _card(children: [
                  _switchTile('Prix du marché', Icons.trending_up_rounded,
                      'Notifications lors de changements de prix importants.',
                      s.alertesPrix, (v) { setState(() => s.alertesPrix = v); _persistAndToast(v); }),
                  _divider(),
                  _switchTile('Alertes climat', Icons.cloud_rounded,
                      'Avis météo sévères pour votre région.',
                      s.alertesClimat, (v) { setState(() => s.alertesClimat = v); _persistAndToast(v); }),
                ]),
                const SizedBox(height: 20),
                _sectionTitle('SYSTÈME'),
                const SizedBox(height: 10),
                _card(children: [
                  _switchTile('Mises à jour IA', Icons.psychology_rounded,
                      'État de vos analyses de diagnostic.',
                      s.alertesIA, (v) { setState(() => s.alertesIA = v); _persistAndToast(v); }),
                  _divider(),
                  _switchTile('Sécurité du compte', Icons.security_rounded,
                      'Alertes sur la connexion et les modifications du compte.',
                      s.alertesSecurite, (v) { setState(() => s.alertesSecurite = v); _persistAndToast(v); }),
                ]),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => _toggleAll(s),
                  icon: Icon(s.allNotificationsOn
                      ? Icons.notifications_off_rounded
                      : Icons.notifications_active_rounded),
                  label: Text(s.allNotificationsOn ? 'TOUT DÉSACTIVER' : 'TOUT ACTIVER',
                      style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.1)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary, width: 1.6),
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),
                _sectionTitle('APPLICATION'),
                const SizedBox(height: 10),
                _card(children: [
                  _navTile(Icons.language_rounded, 'Langue', s.langue, _showLanguagePicker),
                  _divider(),
                  _switchTile('Mode sombre', Icons.dark_mode_rounded, null,
                      s.darkMode, (v) {
                    HapticFeedback.lightImpact();
                    setState(() => s.darkMode = v);
                    ThemeController.instance.setDark(v);
                    _persist();
                  }),
                  _divider(),
                  _switchTile('Mode hors-ligne uniquement', Icons.wifi_off_rounded, null,
                      s.offlineOnly, (v) { setState(() => s.offlineOnly = v); _persist(); }),
                  _divider(),
                  _ttsSpeedTile(),
                ]),
                const SizedBox(height: 20),
                _sectionTitle('COMPTE'),
                const SizedBox(height: 10),
                _card(children: [
                  _navTile(Icons.manage_accounts_rounded, 'Paramètres du compte', '',
                      () => Navigator.pushNamed(context, AppRoutes.compte)),
                  _divider(),
                  _navTile(Icons.notifications_active_rounded, 'Notifications', '',
                      () => Navigator.pushNamed(context, AppRoutes.notifications)),
                ]),
                const SizedBox(height: 20),
                _sectionTitle('SUPPORT'),
                const SizedBox(height: 10),
                _card(children: [
                  _navTile(Icons.help_outline_rounded, "Aide & support", '',
                      () => Navigator.pushNamed(context, AppRoutes.aideSupport)),
                  _divider(),
                  _navTile(Icons.description_rounded, "Conditions d'utilisation", '',
                      () => Navigator.pushNamed(context, AppRoutes.cgu)),
                  _divider(),
                  _navTile(Icons.privacy_tip_outlined, "Politique de confidentialité", '',
                      () => Navigator.pushNamed(context, AppRoutes.confidentialite)),
                  _divider(),
                  _navTile(Icons.info_outline_rounded, "À propos d'AgroLink", 'v1.0.0', () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'AgroLink CI',
                      applicationVersion: '1.0.0',
                      applicationLegalese: '© 2026 AgroLink CI\nAbidjan, Côte d\'Ivoire',
                    );
                  }),
                ]),
                const SizedBox(height: 24),
                const Center(
                  child: Text('AgroLink CI · v1.0.0',
                      style: TextStyle(color: AppColors.outline, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
    );
  }

  void _showLanguagePicker() {
    final s = _s;
    if (s == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Choisir la langue',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            for (final l in const ['Français', 'English', 'Dioula'])
              ListTile(
                onTap: () {
                  setState(() => s.langue = l);
                  _persist();
                  Navigator.pop(context);
                },
                leading: Icon(
                  s.langue == l ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                  color: AppColors.primary,
                ),
                title: Text(l),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String t) => Text(t,
      style: const TextStyle(
          fontSize: 11, letterSpacing: 1.2, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w800));

  Widget _card({required List<Widget> children}) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
        ),
        child: Column(children: children),
      );

  Widget _ttsSpeedTile() {
    return AnimatedBuilder(
      animation: TtsService.instance,
      builder: (context, _) {
        final speed = TtsService.instance.speed;
        String label() {
          if (speed < 0.5) return 'Très lent';
          if (speed < 0.7) return 'Lent';
          if (speed < 0.9) return 'Normal';
          if (speed < 1.2) return 'Rapide';
          return 'Très rapide';
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.record_voice_over_rounded,
                      color: AppColors.primary, size: 22),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('Vitesse de lecture vocale',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkText)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(label(),
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary)),
                  ),
                ],
              ),
              Slider(
                value: speed,
                min: 0.3,
                max: 1.3,
                divisions: 10,
                onChanged: (v) => TtsService.instance.setSpeed(v),
                onChangeEnd: (v) {
                  TtsService.instance.speak(
                      'Bonjour. Voici un exemple de lecture à voix haute.');
                },
                activeColor: AppColors.primary,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _switchTile(String label, IconData icon, String? subtitle, bool value,
          ValueChanged<bool> onChanged) =>
      SwitchListTile(
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppColors.primary,
        isThreeLine: subtitle != null,
        title: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(width: 12),
            Expanded(
                child: Text(label,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.darkText))),
          ],
        ),
        subtitle: subtitle == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 34, top: 2),
                child: Text(subtitle,
                    style: const TextStyle(fontSize: 12, color: AppColors.outline, height: 1.4)),
              ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      );

  Widget _navTile(IconData icon, String title, String trailing, VoidCallback onTap) => ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.darkText)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing.isNotEmpty)
              Text(trailing,
                  style: const TextStyle(color: AppColors.outline, fontWeight: FontWeight.w600)),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: AppColors.outline),
          ],
        ),
      );

  Widget _divider() => const Divider(height: 1, color: AppColors.surfaceContainer, indent: 16, endIndent: 16);
}
