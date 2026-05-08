import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/annonces_service.dart';
import '../../core/services/favoris_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/palette.dart';
import 'photo_gallery_screen.dart';

class DetailProduitScreen extends StatefulWidget {
  const DetailProduitScreen({super.key});

  @override
  State<DetailProduitScreen> createState() => _DetailProduitScreenState();
}

class _DetailProduitScreenState extends State<DetailProduitScreen> {
  Annonce? _annonce;
  bool _loading = true;
  String? _error;
  int _photoIndex = 0;
  bool _isFavori = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_annonce == null && _loading) _load();
  }

  Future<void> _load() async {
    final id = ModalRoute.of(context)?.settings.arguments as String?;
    if (id == null) {
      setState(() { _loading = false; _error = 'Annonce introuvable'; });
      return;
    }
    try {
      final a = await AnnoncesService.getById(id);
      final fav = await FavorisService.contains(id);
      if (!mounted) return;
      setState(() {
        _annonce = a;
        _isFavori = fav;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _shareProduct() async {
    final a = _annonce;
    if (a == null) return;
    HapticFeedback.lightImpact();
    final lieu = a.region != null && a.region!.isNotEmpty ? a.region : a.lieu;
    final lines = <String>[
      '🌾 *${a.nom}* — ${a.prix.toStringAsFixed(0)} FCFA/kg',
      if (lieu != null && lieu.isNotEmpty) '📍 $lieu',
      'Disponible : ${a.stock.toStringAsFixed(0)} kg',
      if (a.description.isNotEmpty) '',
      if (a.description.isNotEmpty) a.description,
      '',
      'Vendeur : ${a.vendeurNom ?? '—'}',
      if (a.telephone.isNotEmpty) 'Contact : ${a.telephone}',
      '',
      '— Vu sur AgroLink CI',
    ];
    await Share.share(lines.join('\n'),
        subject: 'AgroLink — ${a.nom}');
  }

  void _openGallery(int initialIndex) {
    final a = _annonce;
    if (a == null || a.photos.isEmpty) return;
    HapticFeedback.lightImpact();
    Navigator.pushNamed(
      context,
      AppRoutes.photoGallery,
      arguments: PhotoGalleryArgs(
        urls: a.photos,
        initialIndex: initialIndex,
        heroTitle: a.nom,
      ),
    );
  }

  Future<void> _toggleFavori() async {
    final a = _annonce;
    if (a == null) return;
    HapticFeedback.lightImpact();
    final added = await FavorisService.toggle(a.id);
    if (!mounted) return;
    setState(() => _isFavori = added);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(added
            ? '« ${a.nom} » ajouté aux favoris ❤'
            : '« ${a.nom} » retiré des favoris'),
      ),
    );
  }

  Future<void> _call(String phone) async {
    if (phone.trim().isEmpty) return;
    final uri = Uri(scheme: 'tel', path: phone.trim());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de passer l\'appel.')),
      );
    }
  }

  Future<void> _whatsapp(String phone, String produit) async {
    if (phone.trim().isEmpty) return;
    final cleaned = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final msg = Uri.encodeComponent(
        'Bonjour, je suis intéressé par votre annonce « $produit » sur AgroLink.');
    final uri = Uri.parse('https://wa.me/$cleaned?text=$msg');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        backgroundColor: p.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Détails du Produit',
            style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
        actions: [
          if (_annonce != null)
            IconButton(
              tooltip: 'Partager le produit',
              icon: const Icon(Icons.share_rounded, color: AppColors.primary),
              onPressed: _shareProduct,
            ),
          if (_annonce != null)
            IconButton(
              tooltip: _isFavori ? 'Retirer des favoris' : 'Ajouter aux favoris',
              icon: Icon(
                _isFavori
                    ? Icons.favorite_rounded
                    : Icons.favorite_outline_rounded,
                color: _isFavori
                    ? const Color(0xFFEF4444)
                    : AppColors.primary,
              ),
              onPressed: _toggleFavori,
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
              : _buildContent(_annonce!),
      bottomNavigationBar: _annonce == null
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AppColors.surfaceContainer)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _annonce!.telephone.isEmpty
                            ? null
                            : () => _whatsapp(_annonce!.telephone, _annonce!.nom),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary, width: 1.5),
                          minimumSize: const Size.fromHeight(52),
                        ),
                        icon: const Icon(Icons.chat_rounded),
                        label: const Text('WHATSAPP',
                            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _annonce!.telephone.isEmpty ? null : () => _call(_annonce!.telephone),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          minimumSize: const Size.fromHeight(52),
                        ),
                        icon: const Icon(Icons.call_rounded),
                        label: const Text('APPELER',
                            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildContent(Annonce a) => ListView(
        padding: EdgeInsets.zero,
        children: [
          _photoGallery(a),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _identityCard(a),
                if (a.description.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _descriptionCard(a),
                ],
                const SizedBox(height: 14),
                _sellerCard(a),
                const SizedBox(height: 14),
                _sectionTitle('INFORMATIONS PRODUIT'),
                const SizedBox(height: 10),
                _statsGrid(a),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      );

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text(t,
            style: const TextStyle(
                fontSize: 11,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurfaceVariant)),
      );

  Widget _descriptionCard(Annonce a) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border(left: BorderSide(color: AppColors.primary, width: 4)),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.description_rounded,
                    size: 16, color: AppColors.primary),
                SizedBox(width: 6),
                Text('DESCRIPTION DU PRODUIT',
                    style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 10),
            Text(a.description,
                style: const TextStyle(
                    fontSize: 14, color: AppColors.darkText, height: 1.6)),
          ],
        ),
      );

  Widget _photoGallery(Annonce a) {
    if (a.photos.isEmpty) {
      return Container(
        height: 300,
        color: AppColors.surfaceContainer,
        alignment: Alignment.center,
        child: const Text('Aucune photo fournie par le producteur',
            style: TextStyle(color: AppColors.outline, fontWeight: FontWeight.w600)),
      );
    }
    return SizedBox(
      height: 320,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: a.photos.length,
            onPageChanged: (i) => setState(() => _photoIndex = i),
            itemBuilder: (_, i) => GestureDetector(
              onTap: () => _openGallery(i),
              child: Image.network(
                a.photos[i],
                fit: BoxFit.cover,
                width: double.infinity,
                loadingBuilder: (_, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    color: AppColors.surfaceContainer,
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(color: AppColors.primary),
                  );
                },
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.surfaceContainer,
                  alignment: Alignment.center,
                  child: const Text('Image indisponible',
                      style: TextStyle(color: AppColors.outline)),
                ),
              ),
            ),
          ),
          // Indicateur "tap pour zoomer" en haut à droite
          Positioned(
            top: 14,
            right: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.zoom_in_rounded, size: 14, color: Colors.white),
                  SizedBox(width: 4),
                  Text('Zoom',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.6)),
                ],
              ),
            ),
          ),
          if (a.photos.length > 1)
            Positioned(
              bottom: 14,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < a.photos.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _photoIndex ? 20 : 7,
                      height: 7,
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
    );
  }

  Widget _identityCard(Annonce a) {
    final isRecent = DateTime.now().difference(a.createdAt).inDays <= 3;
    final inStock = a.stock > 0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(a.nom,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${a.prix.toStringAsFixed(0)} FCFA',
                      style: const TextStyle(
                          color: AppColors.secondary,
                          fontSize: 22,
                          fontWeight: FontWeight.w800)),
                  const Text('/ kg',
                      style: TextStyle(
                          color: AppColors.onSurfaceVariant, fontSize: 13)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _badge(a.categorie.toUpperCase(),
                  AppColors.primary, AppColors.primary),
              if (inStock)
                _badge('${a.stock.toStringAsFixed(0)} kg dispo',
                    const Color(0xFF15803D), const Color(0xFF15803D),
                    icon: Icons.inventory_2_rounded),
              if (!inStock)
                _badge('Rupture', AppColors.error, AppColors.error,
                    icon: Icons.do_not_disturb_rounded),
              if (isRecent)
                _badge('Récent', AppColors.accentOrange, AppColors.accentOrange,
                    icon: Icons.bolt_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badge(String label, Color textColor, Color bgColor, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: bgColor.withValues(alpha: 0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(label,
              style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  letterSpacing: 0.6)),
        ],
      ),
    );
  }

  Widget _sellerCard(Annonce a) {
    final initiales = (a.vendeurNom ?? '?').trim().isEmpty
        ? '?'
        : a.vendeurNom!.trim().split(' ').map((s) => s.isNotEmpty ? s[0] : '').take(2).join().toUpperCase();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.pushNamed(context, AppRoutes.producteurProfil,
                arguments: a.userId);
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            width: 2),
                      ),
                      child: Center(
                        child: Text(initiales,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.vendeurNom ?? 'Vendeur',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkText)),
                          const SizedBox(height: 4),
                          Text(
                              a.telephone.isNotEmpty
                                  ? a.telephone
                                  : 'Contact non disponible',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    if (a.telephone.isNotEmpty)
                      InkWell(
                        onTap: () => _call(a.telephone),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFDCFCE7),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.call_rounded,
                              color: AppColors.primary),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(height: 1, color: AppColors.surfaceContainer),
                const SizedBox(height: 10),
                Row(
                  children: const [
                    Icon(Icons.person_search_rounded,
                        size: 16, color: AppColors.primary),
                    SizedBox(width: 6),
                    Text('Voir le profil du producteur',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary)),
                    Spacer(),
                    Icon(Icons.chevron_right_rounded,
                        color: AppColors.primary),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statsGrid(Annonce a) {
    final items = [
      (Icons.place_rounded, 'RÉGION', a.region ?? '—'),
      (Icons.location_on_rounded, 'LIEU DE RÉCOLTE', a.lieu.isEmpty ? '—' : a.lieu),
      (Icons.inventory_2_rounded, 'DISPONIBILITÉ', '${a.stock.toStringAsFixed(0)} kg'),
      (Icons.schedule_rounded, 'PUBLIÉ LE', DateFormat('d MMM yyyy', 'fr').format(a.createdAt)),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: [
        for (final it in items)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(it.$1, color: AppColors.primary, size: 18),
                const SizedBox(height: 6),
                Text(it.$2,
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w700, letterSpacing: 0.6)),
                Text(it.$3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.darkText, fontSize: 14)),
              ],
            ),
          ),
      ],
    );
  }
}
