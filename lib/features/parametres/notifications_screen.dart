import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/notifications_service.dart';
import '../../core/theme/app_colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotifPrefs _prefs = const NotifPrefs(
    enabled: false, calendrier: true, meteo: true, diagnostic: true, hour: 7);
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await NotificationsService.instance.loadPrefs();
    if (!mounted) return;
    setState(() {
      _prefs = p;
      _loading = false;
    });
  }

  Future<void> _save(NotifPrefs next) async {
    HapticFeedback.lightImpact();
    setState(() => _prefs = next);
    await NotificationsService.instance.savePrefs(next);
  }

  Future<void> _toggleMain(bool v) async {
    if (v) {
      // Demande de permission au moment du opt-in
      final granted =
          await NotificationsService.instance.requestPermission();
      if (!mounted) return;
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Activez les notifications dans les paramètres système pour recevoir les rappels.'),
          ),
        );
        return;
      }
    }
    await _save(_prefs.copyWith(enabled: v));
  }

  Future<void> _pickHour() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _prefs.hour, minute: 0),
      helpText: 'Heure des rappels',
    );
    if (picked != null) {
      await _save(_prefs.copyWith(hour: picked.hour));
    }
  }

  Future<void> _testNotif() async {
    HapticFeedback.lightImpact();
    await NotificationsService.instance.showInstant(
      title: '🌱 AgroLink — Test',
      body: 'Vos notifications fonctionnent correctement.',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notification de test envoyée.')),
    );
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
        title: const Text('Notifications',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                _mainToggle(),
                const SizedBox(height: 16),
                if (_prefs.enabled) ...[
                  _typesCard(),
                  const SizedBox(height: 16),
                  _hourCard(),
                  const SizedBox(height: 16),
                  _testButton(),
                ],
                const SizedBox(height: 16),
                _explainer(),
              ],
            ),
    );
  }

  // ============== UI ==============
  Widget _mainToggle() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.notifications_active_rounded,
                color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Notifications locales',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText)),
                SizedBox(height: 4),
                Text(
                  'Rappels et alertes envoyés par votre téléphone, même sans internet.',
                  style: TextStyle(
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                      height: 1.4),
                ),
              ],
            ),
          ),
          Switch(
            value: _prefs.enabled,
            onChanged: _toggleMain,
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _typesCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        children: [
          _typeRow(
            icon: Icons.agriculture_rounded,
            color: AppColors.primary,
            title: 'Calendrier cultural',
            subtitle: 'Rappel quotidien des actions à effectuer ce mois-ci.',
            value: _prefs.calendrier,
            onChanged: (v) => _save(_prefs.copyWith(calendrier: v)),
          ),
          const Divider(height: 1, color: AppColors.surfaceContainer),
          _typeRow(
            icon: Icons.cloud_rounded,
            color: const Color(0xFF0891B2),
            title: 'Bulletin météo',
            subtitle: 'Alerte du matin sur les conditions du jour (pluie, UV, vent).',
            value: _prefs.meteo,
            onChanged: (v) => _save(_prefs.copyWith(meteo: v)),
          ),
          const Divider(height: 1, color: AppColors.surfaceContainer),
          _typeRow(
            icon: Icons.psychology_rounded,
            color: AppColors.accentOrange,
            title: 'Inspection des cultures',
            subtitle: 'Rappel hebdomadaire pour vérifier vos parcelles.',
            value: _prefs.diagnostic,
            onChanged: (v) => _save(_prefs.copyWith(diagnostic: v)),
          ),
        ],
      ),
    );
  }

  Widget _typeRow({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.onSurfaceVariant,
                        height: 1.4)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _hourCard() {
    final h = _prefs.hour.toString().padLeft(2, '0');
    return InkWell(
      onTap: _pickHour,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.schedule_rounded,
                  color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Heure des rappels',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkText)),
                  SizedBox(height: 2),
                  Text('Pour le calendrier cultural',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.onSurfaceVariant)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text('${h}h00',
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _testButton() {
    return OutlinedButton.icon(
      onPressed: _testNotif,
      icon: const Icon(Icons.send_rounded, size: 18),
      label: const Text('Envoyer une notification de test'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary, width: 1.5),
        minimumSize: const Size.fromHeight(48),
      ),
    );
  }

  Widget _explainer() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.info_outline_rounded, color: Color(0xFFB45309), size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Les notifications sont 100 % locales — programmées sur votre téléphone, sans connexion internet ni serveur. Vos données ne quittent jamais l\'appareil.',
              style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF78350F),
                  height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
