import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/annonces_service.dart';
import '../../core/services/profile_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/skeleton.dart';

/// Vue publique d'un producteur : profil, stats, annonces actives.
/// Argument de route : `userId` (String) du producteur.
class ProducteurProfilScreen extends StatefulWidget {
  const ProducteurProfilScreen({super.key});

  @override
  State<ProducteurProfilScreen> createState() => _ProducteurProfilScreenState();
}

class _ProducteurProfilScreenState extends State<ProducteurProfilScreen> {
  UserProfile? _profile;
  ProfileStats _stats = ProfileStats.empty;
  List<Annonce> _annonces = const [];
  bool _loading = true;
  String? _error;
  String? _userId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) {
      _userId = ModalRoute.of(context)?.settings.arguments as String?;
      _load();
    }
  }

  Future<void> _load() async {
    if (_userId == null) {
      setState(() {
        _loading = false;
        _error = 'Producteur introuvable';
      });
      return;
    }
    try {
      final results = await Future.wait([
        ProfileService.publicProfile(_userId!),
        ProfileService.publicStats(_userId!),
        AnnoncesService.listByUser(_userId!),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = results[0] as UserProfile?;
        _stats = results[1] as ProfileStats;
        _annonces = results[2] as List<Annonce>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  /// Cultures principales déduites des annonces (les 5 plus fréquentes).
  List<String> _topCultures() {
    final counts = <String, int>{};
    for (final a in _annonces) {
      final n = a.nom.trim();
      if (n.isEmpty) continue;
      counts[n] = (counts[n] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(5).map((e) => e.key).toList();
  }

  Future<void> _call() async {
    final phone = _profile?.telephone ?? '';
    if (phone.trim().isEmpty) return;
    HapticFeedback.lightImpact();
    final uri = Uri(scheme: 'tel', path: phone.trim());
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _whatsapp() async {
    final phone = _profile?.telephone ?? '';
    if (phone.trim().isEmpty) return;
    HapticFeedback.lightImpact();
    final cleaned = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final msg = Uri.encodeComponent(
        'Bonjour ${_profile?.nom ?? ''}, je vous contacte via AgroLink à propos de vos produits.');
    final uri = Uri.parse('https://wa.me/$cleaned?text=$msg');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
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
        title: const Text('Profil producteur',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? _skeleton()
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error!,
                        style: const TextStyle(color: AppColors.outline)),
                  ),
                )
              : _content(),
    );
  }

  Widget _skeleton() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(
          children: [
            Skeleton.circle(size: 80),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Skeleton.line(width: 160, height: 18),
                  const SizedBox(height: 8),
                  Skeleton.line(width: 100, height: 14),
                  const SizedBox(height: 6),
                  Skeleton.line(width: 130, height: 12),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Skeleton.box(height: 80, radius: 14),
        const SizedBox(height: 24),
        Skeleton.line(width: 140, height: 16),
        const SizedBox(height: 12),
        Skeleton.box(height: 100, radius: 14),
      ],
    );
  }

  Widget _content() {
    final p = _profile;
    final nom = p?.nom ?? 'Producteur';
    final ville = p?.adresse ?? '';
    final cultures = _topCultures();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        // ── Header profil
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2)),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  _avatar(p, 80),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(nom,
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkText)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            p != null ? ProfileService.roleLabel(p.role) : 'PRODUCTEUR',
                            style: const TextStyle(
                                fontSize: 10,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary),
                          ),
                        ),
                        if (ville.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.location_on_rounded, size: 14, color: AppColors.outline),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(ville,
                                    style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
                                    overflow: TextOverflow.ellipsis),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // ── Stats : annonces / avis / note
              Row(
                children: [
                  _statTile('${_stats.annonces}', 'annonces'),
                  Container(
                      width: 1, height: 36, color: AppColors.surfaceContainer),
                  _statTile(_stats.avis > 0 ? '${_stats.avis}' : '—', 'avis'),
                  Container(
                      width: 1, height: 36, color: AppColors.surfaceContainer),
                  _statTile(
                    _stats.note > 0 ? _stats.note.toStringAsFixed(1) : '—',
                    'note',
                    icon: Icons.star_rounded,
                  ),
                ],
              ),
              if (p != null && p.telephone.trim().isNotEmpty) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _call,
                        icon: const Icon(Icons.call_rounded, size: 18),
                        label: const Text('Appeler'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary, width: 1.5),
                          minimumSize: const Size.fromHeight(44),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _whatsapp,
                        icon: const Icon(Icons.chat_rounded, size: 18),
                        label: const Text('WhatsApp'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(44),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // ── Cultures principales
        if (cultures.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text('CULTURES PRINCIPALES',
              style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: cultures
                .map((c) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.surfaceContainer),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.eco_rounded,
                              size: 14, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Text(c,
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkText)),
                        ],
                      ),
                    ))
                .toList(),
          ),
        ],

        // ── Annonces actives
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('ANNONCES ACTIVES (${_annonces.length})',
                style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 12),
        if (_annonces.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.surfaceContainer),
            ),
            child: const Text(
              'Ce producteur n\'a publié aucune annonce pour le moment.',
              style: TextStyle(color: AppColors.outline, fontSize: 13),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _annonces.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 24,
              childAspectRatio: 0.74,
            ),
            itemBuilder: (_, i) => _annonceCard(_annonces[i]),
          ),
      ],
    );
  }

  Widget _avatar(UserProfile? p, double size) {
    final initiales = p?.initiales ?? '?';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withValues(alpha: 0.10),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.20), width: 2),
      ),
      child: p?.avatarUrl != null && p!.avatarUrl!.isNotEmpty
          ? ClipOval(
              child: Image.network(
                p.avatarUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(
                  child: Text(initiales,
                      style: TextStyle(
                          fontSize: size / 2.8,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary)),
                ),
              ),
            )
          : Center(
              child: Text(initiales,
                  style: TextStyle(
                      fontSize: size / 2.8,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary)),
            ),
    );
  }

  Widget _statTile(String value, String label, {IconData? icon}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: AppColors.accentOrange),
                  const SizedBox(width: 4),
                ],
                Text(value,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText)),
              ],
            ),
            const SizedBox(height: 2),
            Text(label.toUpperCase(),
                style: const TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Widget _annonceCard(Annonce a) {
    final lieu = a.region != null && a.region!.isNotEmpty
        ? a.region!
        : (a.lieu.isEmpty ? '—' : a.lieu);
    final url = a.photoPrincipale;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.pushReplacementNamed(context, AppRoutes.detailProduit,
            arguments: a.id);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                color: const Color(0xFFF5F3EF),
                child: url != null
                    ? Image.network(url, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const _NoPhoto())
                    : const _NoPhoto(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(a.nom,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkText,
                  height: 1.2)),
          const SizedBox(height: 2),
          Text(lieu,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 12, color: Color(0xFF78716C), height: 1.2)),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(children: [
              TextSpan(
                text: '${NumberFormat.decimalPattern('fr_FR').format(a.prix)} FCFA',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText),
              ),
              const TextSpan(
                text: ' /kg',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFFA8A29E)),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _NoPhoto extends StatelessWidget {
  const _NoPhoto();
  @override
  Widget build(BuildContext context) => const Center(
        child: Icon(Icons.image_outlined, color: AppColors.outline, size: 32),
      );
}
