import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/config/supabase_config.dart';
import '../../core/constants/regions_ci.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/annonces_service.dart';
import '../../core/services/favoris_service.dart';
import '../../core/services/recent_searches_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/bottom_nav.dart';
import '../../core/widgets/help_contents.dart';
import '../../core/widgets/help_sheet.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/theme/palette.dart';
import 'marche_map_view.dart';

class MarcheScreen extends StatefulWidget {
  const MarcheScreen({super.key});

  @override
  State<MarcheScreen> createState() => _MarcheScreenState();
}

class _MarcheScreenState extends State<MarcheScreen> {
  final _searchCtrl = TextEditingController();
  String? _categorie;
  String? _region;
  List<Annonce> _items = [];
  bool _loading = true;
  String? _error;
  UserMode _mode = UserMode.none;
  Set<String> _favoris = const {};
  bool _showMap = false;

  final _searchFocus = FocusNode();
  bool _searchHasFocus = false;
  Timer? _searchDebounce;
  List<String> _recentSearches = const [];

  /// Cultures populaires en Côte d'Ivoire (suggestions par défaut).
  static const _popularCrops = <String>[
    'Manioc', 'Igname', 'Riz', 'Maïs', 'Banane plantain',
    'Gombo', 'Tomate', 'Piment', 'Cacao', 'Café', 'Anacarde',
  ];

  @override
  void initState() {
    super.initState();
    _loadMode();
    _load();
    _loadFavoris();
    _loadRecent();
    _searchFocus.addListener(() {
      if (mounted) setState(() => _searchHasFocus = _searchFocus.hasFocus);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      HelpSheet.showIfFirstTime(
        context,
        screenKey: HelpContents.marcheKey,
        title: HelpContents.marcheTitle,
        subtitle: HelpContents.marcheSubtitle,
        steps: HelpContents.marcheSteps,
      );
    });
  }

  Future<void> _loadRecent() async {
    final r = await RecentSearchesService.all();
    if (!mounted) return;
    setState(() => _recentSearches = r);
  }

  /// Filtre les suggestions à afficher selon la saisie en cours.
  List<String> _suggestionsFor(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final pool = <String>{..._recentSearches, ..._popularCrops};
    return pool
        .where((s) => s.toLowerCase().contains(q) && s.toLowerCase() != q)
        .take(6)
        .toList();
  }

  Future<void> _loadFavoris() async {
    final ids = await FavorisService.all();
    if (!mounted) return;
    setState(() => _favoris = ids.toSet());
  }

  Future<void> _toggleFavori(Annonce a) async {
    HapticFeedback.lightImpact();
    final added = await FavorisService.toggle(a.id);
    if (!mounted) return;
    setState(() {
      if (added) {
        _favoris = {..._favoris, a.id};
      } else {
        _favoris = _favoris.where((x) => x != a.id).toSet();
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(added
            ? '« ${a.nom} » ajouté aux favoris ❤'
            : '« ${a.nom} » retiré des favoris'),
      ),
    );
  }

  Future<void> _loadMode() async {
    final m = await SettingsService.getUserMode();
    if (!mounted) return;
    setState(() => _mode = m);
  }

  bool get _isAcheteur => _mode == UserMode.acheteur;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchFocus.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Lance la recherche serveur après 350ms d'inactivité de frappe.
  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) _load();
    });
  }

  Future<void> _runSearch(String term) async {
    HapticFeedback.lightImpact();
    _searchCtrl.text = term;
    _searchCtrl.selection = TextSelection.fromPosition(
        TextPosition(offset: _searchCtrl.text.length));
    _searchFocus.unfocus();
    await RecentSearchesService.add(term);
    await _loadRecent();
    await _load();
  }

  Future<void> _removeRecent(String term) async {
    await RecentSearchesService.remove(term);
    await _loadRecent();
  }

  Future<void> _load() async {
    if (!SupabaseConfig.isConfigured) {
      setState(() { _loading = false; _error = 'Supabase non configuré'; });
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final list = await AnnoncesService.list(
        categorie: _categorie,
        region: _region,
        search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() { _items = list; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  void _selectCategorie(String? cat) {
    setState(() => _categorie = _categorie == cat ? null : cat);
    _load();
  }

  Future<void> _openRegionSheet() async {
    final picked = await showModalBottomSheet<String?>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Filtrer par région',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.darkText)),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.public_rounded, color: AppColors.primary),
                      title: const Text('Toutes les régions'),
                      trailing: _region == null ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
                      onTap: () => Navigator.pop(ctx, null),
                    ),
                    for (final r in regionsCI)
                      ListTile(
                        leading: const Icon(Icons.location_on_rounded, color: AppColors.primary),
                        title: Text(r),
                        trailing: _region == r ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
                        onTap: () => Navigator.pop(ctx, r),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _region = picked);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          color: p.isDark ? p.surface : const Color(0xFFECFDF5),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SafeArea(
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    _isAcheteur ? Icons.home_rounded : Icons.arrow_back_rounded,
                    color: AppColors.primary,
                  ),
                  tooltip: _isAcheteur ? 'Changer de mode' : 'Retour',
                  onPressed: () async {
                    if (_isAcheteur) {
                      await SettingsService.setUserMode(UserMode.none);
                      if (!context.mounted) return;
                      Navigator.pushReplacementNamed(context, AppRoutes.welcome);
                    } else {
                      Navigator.pop(context);
                    }
                  },
                ),
                const Text('Place de Marché',
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary)),
                const Spacer(),
                IconButton(
                  tooltip: _showMap ? 'Vue liste' : 'Vue carte',
                  icon: Icon(
                      _showMap ? Icons.view_list_rounded : Icons.map_outlined,
                      color: AppColors.primary),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    setState(() => _showMap = !_showMap);
                  },
                ),
                HelpButton(
                  screenKey: HelpContents.marcheKey,
                  title: HelpContents.marcheTitle,
                  subtitle: HelpContents.marcheSubtitle,
                  steps: HelpContents.marcheSteps,
                ),
                IconButton(
                  tooltip: 'Mes favoris',
                  icon: const Icon(Icons.favorite_outline_rounded,
                      color: AppColors.primary),
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.favoris),
                ),
                IconButton(
                    icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
                    onPressed: _loading ? null : _load),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          if (_showMap)
            MarcheMapView(annonces: _items)
          else
          RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
              children: [
                _searchBar(),
                const SizedBox(height: 12),
                _regionChip(),
                const SizedBox(height: 16),
                _categoryRow(),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Text('Annonces récentes',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.darkText)),
                    const Spacer(),
                    if (!_loading && _error == null)
                      Text('${_items.length}',
                          style: const TextStyle(color: AppColors.outline, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 12),
                if (_loading)
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 28,
                    childAspectRatio: 0.74,
                    children: List.generate(6, (_) => _productSkeleton()),
                  )
                else if (_error != null)
                  _emptyState(Icons.cloud_off_rounded, 'Erreur', _error!)
                else if (_items.isEmpty)
                  _emptyState(
                      Icons.storefront_rounded,
                      'Aucune annonce',
                      _categorie != null || _region != null
                          ? 'Aucun résultat pour ce filtre.'
                          : (_isAcheteur
                              ? 'Aucun produit disponible pour le moment.\nRevenez plus tard.'
                              : 'Soyez le premier à publier !'))
                else
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 28,
                    childAspectRatio: 0.74,
                    children: [for (final a in _items) _productCard(a)],
                  ),
              ],
            ),
          ),
          if (!_isAcheteur)
            Positioned(
              right: 20,
              bottom: 20,
              child: FloatingActionButton.extended(
                backgroundColor: AppColors.primaryContainer,
                foregroundColor: Colors.white,
                onPressed: () async {
                  await Navigator.pushNamed(context, AppRoutes.publierProduit);
                  _load();
                },
                icon: const Icon(Icons.add),
                label: const Text('PUBLIER', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _isAcheteur ? null : const AgroBottomNav(currentIndex: 3),
    );
  }

  Widget _emptyState(IconData icon, String title, String msg) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Icon(icon, size: 64, color: AppColors.outline),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.darkText)),
            const SizedBox(height: 4),
            Text(msg, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.onSurfaceVariant)),
          ],
        ),
      );

  Widget _searchBar() {
    final suggestions = _suggestionsFor(_searchCtrl.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _searchHasFocus
                  ? AppColors.primary
                  : AppColors.outlineVariant,
              width: _searchHasFocus ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: AppColors.outline),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  focusNode: _searchFocus,
                  onChanged: _onSearchChanged,
                  onSubmitted: (v) => _runSearch(v),
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Produit, vendeur, localité...',
                    border: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              if (_searchCtrl.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() {});
                    _load();
                  },
                ),
            ],
          ),
        ),
        // ── Panneau de suggestions
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          child: _searchHasFocus
              ? _suggestionsPanel(suggestions)
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _suggestionsPanel(List<String> filtered) {
    final hasQuery = _searchCtrl.text.trim().isNotEmpty;

    if (hasQuery && filtered.isEmpty) {
      // Aucune suggestion pour cette saisie
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outlineVariant),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasQuery) ...[
            for (final s in filtered) _suggestionRow(s, Icons.search_rounded),
          ] else ...[
            if (_recentSearches.isNotEmpty) ...[
              _suggHeader('Recherches récentes', onClear: () async {
                await RecentSearchesService.clear();
                await _loadRecent();
              }),
              for (final s in _recentSearches.take(4))
                _suggestionRow(s, Icons.history_rounded,
                    onRemove: () => _removeRecent(s)),
              const Divider(height: 1, color: AppColors.outlineVariant),
            ],
            _suggHeader('Cultures populaires'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _popularCrops
                    .map((c) => InkWell(
                          onTap: () => _runSearch(c),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.20)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.eco_rounded,
                                    size: 14, color: AppColors.primary),
                                const SizedBox(width: 5),
                                Text(c,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary)),
                              ],
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }

  Widget _suggHeader(String label, {VoidCallback? onClear}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
      child: Row(
        children: [
          Text(label.toUpperCase(),
              style: const TextStyle(
                  fontSize: 10,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurfaceVariant)),
          const Spacer(),
          if (onClear != null)
            TextButton(
              onPressed: onClear,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.outline,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Effacer',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }

  Widget _suggestionRow(String term, IconData icon, {VoidCallback? onRemove}) {
    return InkWell(
      onTap: () => _runSearch(term),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.outline),
            const SizedBox(width: 12),
            Expanded(
              child: Text(term,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.darkText)),
            ),
            if (onRemove != null)
              InkWell(
                onTap: onRemove,
                customBorder: const CircleBorder(),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close_rounded,
                      size: 16, color: AppColors.outline),
                ),
              )
            else
              const Icon(Icons.north_west_rounded,
                  size: 16, color: AppColors.outline),
          ],
        ),
      ),
    );
  }

  Widget _regionChip() {
    final selected = _region != null;
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: _openRegionSheet,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.place_rounded,
                  size: 16, color: selected ? Colors.white : AppColors.primary),
              const SizedBox(width: 6),
              Text(
                selected ? _region! : 'Toutes les régions',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: selected ? Colors.white : AppColors.primary,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.keyboard_arrow_down_rounded,
                  size: 18, color: selected ? Colors.white : AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryRow() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _Category(
              bg: const Color(0xFFDCFCE7),
              fg: const Color(0xFF047857),
              label: 'LÉGUMES',
              selected: _categorie == 'legumes',
              onTap: () => _selectCategorie('legumes')),
          _Category(
              bg: const Color(0xFFFFEDD5),
              fg: const Color(0xFFC2410C),
              label: 'FRUITS',
              selected: _categorie == 'fruits',
              onTap: () => _selectCategorie('fruits')),
          _Category(
              bg: const Color(0xFFFEF3C7),
              fg: const Color(0xFFB45309),
              label: 'CÉRÉALES',
              selected: _categorie == 'cereales',
              onTap: () => _selectCategorie('cereales')),
          _Category(
              bg: const Color(0xFFDBEAFE),
              fg: const Color(0xFF1D4ED8),
              label: 'TUBERCULES',
              selected: _categorie == 'tubercules',
              onTap: () => _selectCategorie('tubercules')),
        ],
      );

  Widget _productCard(Annonce a) {
    final lieu = a.region != null && a.region!.isNotEmpty ? '${a.vendeurNom ?? '—'}, ${a.region}' : (a.vendeurNom ?? a.lieu);
    final isFav = _favoris.contains(a.id);
    return GestureDetector(
      onTap: () async {
        await Navigator.pushNamed(context, AppRoutes.detailProduit, arguments: a.id);
        // Au retour, recharger l'état des favoris (peut avoir changé sur le détail)
        _loadFavoris();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    color: const Color(0xFFF5F3EF),
                    child: _photoThumb(a),
                  ),
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _toggleFavori(a),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_outline_rounded,
                        color: isFav
                            ? const Color(0xFFEF4444)
                            : AppColors.outline,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            a.nom,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.darkText,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            lieu,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF78716C),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${a.prix.toStringAsFixed(0)} FCFA',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText,
                  ),
                ),
                const TextSpan(
                  text: ' /kg',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFFA8A29E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _productSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Skeleton.box(height: 0, radius: 4),
        ),
        const SizedBox(height: 10),
        Skeleton.line(width: 120, height: 14),
        const SizedBox(height: 6),
        Skeleton.line(width: 90, height: 12),
        const SizedBox(height: 8),
        Skeleton.line(width: 80, height: 14),
      ],
    );
  }

  Widget _photoThumb(Annonce a) {
    final url = a.photoPrincipale;
    if (url == null) {
      return Container(
        color: AppColors.surfaceContainer,
        alignment: Alignment.center,
        child: const Text('Sans photo',
            style: TextStyle(color: AppColors.outline, fontSize: 11, fontWeight: FontWeight.w600)),
      );
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return Container(
          color: AppColors.surfaceContainer,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 22, height: 22,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
          ),
        );
      },
      errorBuilder: (_, __, ___) => Container(
        color: AppColors.surfaceContainer,
        alignment: Alignment.center,
        child: const Text('Image indisponible',
            style: TextStyle(color: AppColors.outline, fontSize: 10)),
      ),
    );
  }
}

class _Category extends StatelessWidget {
  final Color bg;
  final Color fg;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Category({
    required this.bg,
    required this.fg,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: selected ? Border.all(color: fg, width: 2) : null,
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w800, color: fg, letterSpacing: 0.5)),
        ),
      );
}
