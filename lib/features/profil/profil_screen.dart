import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/mes_cultures_service.dart';
import '../../core/services/profile_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/bottom_nav.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  UserProfile? _profile;
  ProfileStats _stats = ProfileStats.empty;
  int _nbCultures = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await ProfileService.currentProfile();
    final s = await ProfileService.currentStats();
    final cultures = await MesCulturesService.all();
    _nbCultures = cultures.length;
    if (!mounted) return;
    setState(() {
      _profile = p;
      _stats = s;
      _loading = false;
    });
  }

  Future<void> _logout() async {
    await AuthService.signOut();
    await SettingsService.setUserMode(UserMode.none);
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.welcome, (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.p;
    final p = _profile;
    return Scaffold(
      backgroundColor: pal.bg,
      appBar: AppBar(
        backgroundColor: pal.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Mon profil',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded, color: AppColors.primary),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.parametres),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                children: [
                  _profileHeader(p),
                  const SizedBox(height: 20),
                  _statsRow(),
                  const SizedBox(height: 20),
                  _sectionTitle('INFORMATIONS'),
                  const SizedBox(height: 10),
                  _infoCard(p),
                  const SizedBox(height: 20),
                  _sectionTitle('MON ACTIVITÉ'),
                  const SizedBox(height: 10),
                  _menuCard(),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Déconnexion'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.errorContainer,
                      foregroundColor: AppColors.error,
                      elevation: 0,
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: const AgroBottomNav(currentIndex: 4),
    );
  }

  Widget _profileHeader(UserProfile? p) {
    final initiales = p?.initiales ?? '?';
    final nom = p?.nom ?? 'Invité';
    final role = p != null ? ProfileService.roleLabel(p.role) : 'NON CONNECTÉ';
    final ville = p?.adresse ?? '';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(initiales,
                  style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 12),
          Text(nom,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.darkText)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(ville.isEmpty ? role : '$role · ${ville.toUpperCase()}',
                style: const TextStyle(
                    fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w800, letterSpacing: 0.6)),
          ),
        ],
      ),
    );
  }

  Widget _statsRow() => Row(
        children: [
          _statTile('${_stats.annonces}', 'ANNONCES'),
          const SizedBox(width: 12),
          _statTile('${_stats.avis}', 'AVIS'),
          const SizedBox(width: 12),
          _statTile(_stats.note > 0 ? '${_stats.note.toStringAsFixed(1)}★' : '—', 'NOTE'),
        ],
      );

  Widget _statTile(String value, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Text(value,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary)),
              const SizedBox(height: 2),
              Text(label,
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.outline, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
            ],
          ),
        ),
      );

  Widget _sectionTitle(String t) => Text(t,
      style: const TextStyle(
          fontSize: 11, letterSpacing: 1.2, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w800));

  Widget _infoCard(UserProfile? p) {
    final rows = [
      (Icons.phone_rounded, 'Téléphone', p?.telephone.isNotEmpty == true ? p!.telephone : 'Non renseigné'),
      (Icons.mail_rounded, 'Email', p?.email.isNotEmpty == true ? p!.email : 'Non renseigné'),
      (Icons.location_on_rounded, 'Adresse', p?.adresse ?? 'Non renseignée'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: Icon(rows[i].$1, color: AppColors.primary),
              title: Text(rows[i].$2,
                  style: const TextStyle(fontSize: 12, color: AppColors.outline, fontWeight: FontWeight.w600)),
              subtitle: Text(rows[i].$3,
                  style: const TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w600)),
            ),
            if (i < rows.length - 1) const Divider(height: 1, color: AppColors.surfaceContainer),
          ],
        ],
      ),
    );
  }

  Widget _menuCard() {
    final items = [
      (Icons.inventory_2_rounded, 'Mes annonces',
          '${_stats.annonces} produit${_stats.annonces > 1 ? 's' : ''}'),
      (
        Icons.eco_rounded,
        'Mes cultures',
        _nbCultures == 0
            ? 'Personnalisez vos conseils'
            : '$_nbCultures culture${_nbCultures > 1 ? 's' : ''} déclarée${_nbCultures > 1 ? 's' : ''}',
      ),
      (Icons.history_rounded, 'Historique diagnostics', 'Voir'),
      (Icons.privacy_tip_outlined, 'Politique de confidentialité', 'Lire'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(items[i].$1, color: AppColors.primary),
              ),
              title: Text(items[i].$2,
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.darkText)),
              subtitle: Text(items[i].$3,
                  style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.outline),
              onTap: () async {
                if (i == 0) {
                  Navigator.pushNamed(context, AppRoutes.marche);
                } else if (i == 1) {
                  await Navigator.pushNamed(context, AppRoutes.mesCultures);
                  _load(); // recharge le compteur au retour
                } else if (i == 2) {
                  Navigator.pushNamed(context, AppRoutes.diagnosticHistorique);
                } else if (i == 3) {
                  Navigator.pushNamed(context, AppRoutes.confidentialite);
                }
              },
            ),
            if (i < items.length - 1) const Divider(height: 1, color: AppColors.surfaceContainer),
          ],
        ],
      ),
    );
  }
}
