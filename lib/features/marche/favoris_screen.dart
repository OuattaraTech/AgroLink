import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/annonces_service.dart';
import '../../core/services/favoris_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/skeleton.dart';

class FavorisScreen extends StatefulWidget {
  const FavorisScreen({super.key});

  @override
  State<FavorisScreen> createState() => _FavorisScreenState();
}

class _FavorisScreenState extends State<FavorisScreen> {
  List<Annonce> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final ids = await FavorisService.all();
      if (ids.isEmpty) {
        if (!mounted) return;
        setState(() {
          _items = const [];
          _loading = false;
        });
        return;
      }
      // Charger chaque annonce (peuvent ne plus exister → ignorer les erreurs)
      final results = await Future.wait(ids.map((id) async {
        try {
          return await AnnoncesService.getById(id);
        } catch (_) {
          return null;
        }
      }));
      final list = results.whereType<Annonce>().toList();
      if (!mounted) return;
      setState(() {
        _items = list;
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

  Future<void> _removeFavori(Annonce a) async {
    HapticFeedback.lightImpact();
    await FavorisService.remove(a.id);
    if (!mounted) return;
    setState(() => _items = _items.where((x) => x.id != a.id).toList());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('« ${a.nom} » retiré des favoris'),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () async {
            await FavorisService.add(a.id);
            if (mounted) _load();
          },
        ),
      ),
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
        title: const Text('Mes favoris',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primary,
        child: _loading
            ? _skeletonGrid()
            : _error != null
                ? _errorView(_error!)
                : _items.isEmpty
                    ? _emptyView()
                    : _grid(),
      ),
    );
  }

  Widget _skeletonGrid() {
    return GridView.count(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 28,
      childAspectRatio: 0.74,
      children: List.generate(
        4,
        (_) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(aspectRatio: 1, child: Skeleton.box(height: 0, radius: 4)),
            const SizedBox(height: 10),
            Skeleton.line(width: 120, height: 14),
            const SizedBox(height: 6),
            Skeleton.line(width: 90, height: 12),
            const SizedBox(height: 8),
            Skeleton.line(width: 80, height: 14),
          ],
        ),
      ),
    );
  }

  Widget _errorView(String err) => ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                const Icon(Icons.cloud_off_rounded, size: 64, color: AppColors.outline),
                const SizedBox(height: 12),
                const Text('Erreur', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(err,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      );

  Widget _emptyView() => ListView(
        children: const [
          Padding(
            padding: EdgeInsets.all(40),
            child: Column(
              children: [
                Icon(Icons.favorite_border_rounded, size: 72, color: AppColors.outline),
                SizedBox(height: 14),
                Text('Aucun favori',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText)),
                SizedBox(height: 6),
                Text(
                  'Touchez le cœur sur un produit pour le sauvegarder ici.\nVos favoris restent sur votre téléphone, sans inscription.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 13, color: AppColors.onSurfaceVariant, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _grid() {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: _items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 28,
        childAspectRatio: 0.74,
      ),
      itemBuilder: (_, i) => _favCard(_items[i]),
    );
  }

  Widget _favCard(Annonce a) {
    final url = a.photoPrincipale;
    final lieu = a.region != null && a.region!.isNotEmpty ? a.region! : a.lieu;
    return GestureDetector(
      onTap: () async {
        HapticFeedback.lightImpact();
        await Navigator.pushNamed(context, AppRoutes.detailProduit, arguments: a.id);
        // Au retour, recharger au cas où l'utilisateur aurait dé-favorisé
        _load();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    color: const Color(0xFFF5F3EF),
                    child: url != null
                        ? Image.network(url,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const _NoPhoto())
                        : const _NoPhoto(),
                  ),
                ),
              ),
              // Bouton cœur en haut à droite
              Positioned(
                top: 6,
                right: 6,
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _removeFavori(a),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.favorite_rounded,
                          color: Color(0xFFEF4444), size: 18),
                    ),
                  ),
                ),
              ),
            ],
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
          Text('${a.vendeurNom ?? '—'}, $lieu',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontSize: 12, color: Color(0xFF78716C), height: 1.2)),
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
