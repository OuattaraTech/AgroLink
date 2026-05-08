import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/config/supabase_config.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/annonces_service.dart';
import '../../core/services/profile_service.dart';
import '../../core/theme/app_colors.dart';

class ApercuAnnonceScreen extends StatefulWidget {
  const ApercuAnnonceScreen({super.key});

  @override
  State<ApercuAnnonceScreen> createState() => _ApercuAnnonceScreenState();
}

class _ApercuAnnonceScreenState extends State<ApercuAnnonceScreen> {
  bool _publishing = false;
  UserProfile? _me;
  int _photoIndex = 0;

  @override
  void initState() {
    super.initState();
    ProfileService.currentProfile().then((p) {
      if (mounted) setState(() => _me = p);
    });
  }

  Future<void> _confirmer(Map<String, dynamic> data) async {
    if (_publishing) return;
    if (!SupabaseConfig.isConfigured) {
      _msg('Supabase non configuré.');
      return;
    }
    setState(() => _publishing = true);
    try {
      final photoPaths = (data['photos'] as List?)?.cast<String>() ?? const [];
      final files = photoPaths.map((p) => File(p)).toList();
      final urls = await AnnoncesService.uploadPhotos(files);
      await AnnoncesService.create(
        nom: data['nom'] as String,
        categorie: data['categorie'] as String,
        prix: data['prix'] as double,
        stock: data['stock'] as double,
        description: (data['description'] as String?) ?? '',
        lieu: data['lieu'] as String,
        region: data['region'] as String?,
        telephone: data['telephone'] as String,
        latitude: data['latitude'] as double?,
        longitude: data['longitude'] as double?,
        photos: urls,
      );
      if (!mounted) return;
      _msg('Annonce publiée ✓');
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.marche, (r) => r.isFirst);
    } catch (e) {
      _msg('Erreur : $e');
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  void _msg(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    final data = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (data == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Aperçu indisponible')),
        body: const Center(child: Text('Aucune donnée à prévisualiser.')),
      );
    }

    final nom = data['nom'] as String;
    final categorie = (data['categorie'] as String).toUpperCase();
    final prix = data['prix'] as double;
    final stock = data['stock'] as double;
    final description = (data['description'] as String?) ?? '';
    final lieu = data['lieu'] as String;
    final region = data['region'] as String?;
    final telephone = data['telephone'] as String;
    final photoPaths = (data['photos'] as List?)?.cast<String>() ?? const [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Aperçu de l'annonce",
            style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: [
          _photoPreview(photoPaths),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(categorie,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: 0.8)),
          ),
          const SizedBox(height: 10),
          Text(nom,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.darkText)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _bento(
                  label: 'PRIX UNITAIRE',
                  child: RichText(
                    text: TextSpan(children: [
                      TextSpan(
                          text: '${prix.toStringAsFixed(0)} FCFA',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.accentOrange)),
                      const TextSpan(
                          text: '/kg',
                          style: TextStyle(fontSize: 13, color: AppColors.outline, fontWeight: FontWeight.w500)),
                    ]),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _bento(
                  label: 'STOCK DISPONIBLE',
                  child: Text('${stock.toStringAsFixed(0)} kg',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (description.isNotEmpty) ...[
            _card(
              title: 'DÉTAILS DU PRODUIT',
              child: Text(description, style: const TextStyle(fontSize: 14, height: 1.6, color: AppColors.darkText)),
            ),
            const SizedBox(height: 14),
          ],
          _card(
            title: '',
            child: Column(
              children: [
                _infoRow(
                  icon: Icons.place_rounded,
                  label: 'RÉGION',
                  value: region ?? '—',
                ),
                if (lieu.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _infoRow(
                    icon: Icons.location_on_rounded,
                    label: 'LIEU DE RÉCOLTE',
                    value: lieu,
                  ),
                ],
                const SizedBox(height: 12),
                _infoRow(
                  icon: Icons.call_rounded,
                  label: 'CONTACT',
                  value: telephone,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(_me?.initiales ?? '?',
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('VENDEUR',
                        style: TextStyle(
                            fontSize: 10, letterSpacing: 1.2, color: AppColors.outline, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(_me?.nom ?? 'Non connecté',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.darkText)),
                  ],
                ),
                const Spacer(),
                const Icon(Icons.verified_rounded, color: AppColors.primary),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: _publishing ? null : () => _confirmer(data),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryContainer, minimumSize: const Size.fromHeight(52)),
                child: _publishing
                    ? const SizedBox(
                        width: 22, height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                      )
                    : const Text('Confirmer et Publier'),
              ),
              const SizedBox(height: 8),
              const Text("En publiant, vous acceptez les conditions d'utilisation d'AgroLink.",
                  style: TextStyle(fontSize: 11, color: AppColors.outline)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoPreview(List<String> paths) {
    if (paths.isEmpty) {
      return Container(
        height: 240,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.center,
        child: const Text('Aucune photo',
            style: TextStyle(color: AppColors.outline, fontWeight: FontWeight.w600)),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 240,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: paths.length,
              onPageChanged: (i) => setState(() => _photoIndex = i),
              itemBuilder: (_, i) => Image.file(
                File(paths[i]),
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
            if (paths.length > 1)
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < paths.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _photoIndex ? 18 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == _photoIndex ? Colors.white : Colors.white54,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow({required IconData icon, required String label, required String value}) => Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 10, letterSpacing: 0.8, color: AppColors.outline, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.darkText)),
              ],
            ),
          ),
        ],
      );

  Widget _bento({required String label, required Widget child}) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 10, letterSpacing: 0.8, color: AppColors.outline, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            child,
          ],
        ),
      );

  Widget _card({required String title, required Widget child}) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title.isNotEmpty) ...[
              Text(title,
                  style: const TextStyle(
                      fontSize: 11, letterSpacing: 1.2, color: AppColors.outline, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
            ],
            child,
          ],
        ),
      );
}
