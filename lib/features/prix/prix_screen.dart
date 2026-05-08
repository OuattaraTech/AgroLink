import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/prix_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/bottom_nav.dart';
import '../../core/widgets/help_contents.dart';
import '../../core/widgets/help_sheet.dart';
import '../../core/widgets/skeleton.dart';

class PrixScreen extends StatefulWidget {
  const PrixScreen({super.key});

  @override
  State<PrixScreen> createState() => _PrixScreenState();
}

class _PrixScreenState extends State<PrixScreen> {
  int _location = 0;
  bool _isProducteur = false;
  List<PrixSignale> _mesSignalements = const [];
  bool _loadingSignalements = false;

  @override
  void initState() {
    super.initState();
    _init();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      HelpSheet.showIfFirstTime(
        context,
        screenKey: HelpContents.prixKey,
        title: HelpContents.prixTitle,
        subtitle: HelpContents.prixSubtitle,
        steps: HelpContents.prixSteps,
      );
    });
  }

  Future<void> _init() async {
    final mode = await SettingsService.getUserMode();
    final producteur = mode == UserMode.producteur && AuthService.isLoggedIn;
    if (!mounted) return;
    setState(() => _isProducteur = producteur);
    if (producteur) _loadSignalements();
  }

  Future<void> _loadSignalements() async {
    setState(() => _loadingSignalements = true);
    try {
      final list = await PrixService.mesSignalements(limit: 10);
      if (!mounted) return;
      setState(() => _mesSignalements = list);
    } catch (_) {
      // silencieux
    } finally {
      if (mounted) setState(() => _loadingSignalements = false);
    }
  }

  Future<void> _openSignaler() async {
    final ok = await Navigator.pushNamed(context, AppRoutes.signalerPrix);
    if (ok == true) _loadSignalements();
  }

  final _locs = const ['YAMOUSSOUKRO', 'ABIDJAN', 'BOUAKÉ', 'KORHOGO'];

  final _prices = const [
    _PriceRow('Manioc', 'Marché Central / Lacs', 180, 1.1, true),
    _PriceRow('Igname', 'Marché de Morofè / Lacs', 350, 3.5, true),
    _PriceRow('Banane plantain', 'Marché de Morofè / Lacs', 420, -1.2, false),
    _PriceRow('Riz local', 'Marché de Gouro / Lacs', 500, 0.8, true),
    _PriceRow('Maïs', 'Marché Central / Lacs', 260, -0.5, false),
    _PriceRow('Taro', 'Marché de Morofè / Lacs', 310, 1.8, true),
  ];

  final _tickers = const [
    ('MANIOC', 180, 1.1, true),
    ('IGNAME', 350, 3.5, true),
    ('RIZ', 500, 0.8, true),
    ('MAÏS', 260, -0.5, false),
  ];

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
        title: const Text('Prix du Marché',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
        actions: [
          HelpButton(
            screenKey: HelpContents.prixKey,
            title: HelpContents.prixTitle,
            subtitle: HelpContents.prixSubtitle,
            steps: HelpContents.prixSteps,
          ),
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text('OCPV-CI',
                style: TextStyle(
                    color: AppColors.secondary, fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 0.8)),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (_isProducteur) await _loadSignalements();
        },
        color: AppColors.primary,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            _summaryCard(),
            const SizedBox(height: 16),
            _sectionHeader(),
            const SizedBox(height: 10),
            _locationChips(),
            const SizedBox(height: 16),
            for (final p in _prices) ...[
              _priceCard(p),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 10),
            const Center(
              child: Text('DONNÉES OFFICIELLES OCPV-CI',
                  style: TextStyle(fontSize: 10, letterSpacing: 1.2, color: AppColors.outline)),
            ),
            if (_isProducteur) ...[
              const SizedBox(height: 28),
              _mesSignalementsSection(),
            ],
          ],
        ),
      ),
      bottomNavigationBar: const AgroBottomNav(currentIndex: 1),
      floatingActionButton: _isProducteur
          ? FloatingActionButton.extended(
              onPressed: _openSignaler,
              backgroundColor: AppColors.secondary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.campaign_rounded),
              label: const Text('Signaler un prix',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            )
          : null,
    );
  }

  Widget _mesSignalementsSection() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: const [
                Icon(Icons.campaign_rounded, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text('MES SIGNALEMENTS',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        letterSpacing: 1.1)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_loadingSignalements)
            Column(
              children: List.generate(2, (i) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.surfaceContainer),
                  ),
                  child: Row(
                    children: [
                      Skeleton.circle(size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Skeleton.line(width: 120, height: 14),
                            const SizedBox(height: 6),
                            Skeleton.line(width: 180, height: 11),
                          ],
                        ),
                      ),
                      Skeleton.line(width: 60, height: 16),
                    ],
                  ),
                ),
              )),
            )
          else if (_mesSignalements.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.surfaceContainer),
              ),
              child: const Text(
                'Aucun signalement pour le moment. Appuyez sur "Signaler un prix" '
                'pour partager le prix constaté sur votre marché local.',
                style: TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant),
              ),
            )
          else
            for (final s in _mesSignalements) ...[
              _signalementCard(s),
              const SizedBox(height: 10),
            ],
        ],
      );

  Widget _signalementCard(PrixSignale s) {
    final (color, icon, label) = switch (s.status) {
      PrixStatus.valide => (AppColors.primary, Icons.verified_rounded, 'Validé'),
      PrixStatus.ecart => (AppColors.accentOrange, Icons.warning_amber_rounded, 'Écart'),
      PrixStatus.enAttente => (AppColors.outline, Icons.hourglass_top_rounded, 'En attente'),
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceContainer),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(s.produit,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.darkText)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 14, color: color),
                    const SizedBox(width: 4),
                    Text(label,
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w800, color: color)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('${s.marche} · ${s.lieu}',
              style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('${s.prix.toStringAsFixed(0)} FCFA/kg',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.darkText)),
              if (s.prixOfficiel != null) ...[
                const SizedBox(width: 8),
                Text('· officiel ${s.prixOfficiel!.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.onSurfaceVariant)),
              ],
              if (s.ecartPct != null) ...[
                const SizedBox(width: 6),
                Text('(${s.ecartPct! >= 0 ? '+' : ''}${s.ecartPct!.toStringAsFixed(1)}%)',
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700, color: color)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryCard() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8F5),
          borderRadius: BorderRadius.circular(14),
          border: const Border(left: BorderSide(color: AppColors.secondary, width: 4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Marché ce matin',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.darkText)),
                      SizedBox(height: 2),
                      Text('Mise à jour 08h30 · Yamoussoukro',
                          style: TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant)),
                    ],
                  ),
                ),
                Icon(Icons.update_rounded, color: AppColors.secondary),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final t in _tickers) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFFD3BE)),
                      ),
                      child: Row(
                        children: [
                          Text(t.$1, style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w700)),
                          const SizedBox(width: 6),
                          Text('${t.$2}', style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: t.$4 ? const Color(0xFFDCFCE7) : const Color(0xFFFFDAD6),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text('${t.$4 ? '+' : ''}${t.$3}%',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: t.$4 ? AppColors.primary : AppColors.error)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                ],
              ),
            ),
          ],
        ),
      );

  Widget _sectionHeader() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: const [
            Icon(Icons.grass_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('PRODUITS VIVRIERS',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    letterSpacing: 1.1)),
          ],
        ),
      );

  Widget _locationChips() => SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _locs.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final sel = i == _location;
            return GestureDetector(
              onTap: () => setState(() => _location = i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: sel ? AppColors.secondary : AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: sel ? AppColors.secondary : AppColors.outlineVariant),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (sel) const Icon(Icons.location_on_rounded, size: 14, color: Colors.white),
                    if (sel) const SizedBox(width: 4),
                    Text(_locs[i],
                        style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 0.6,
                            color: sel ? Colors.white : AppColors.onSurfaceVariant,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            );
          },
        ),
      );

  Widget _priceCard(_PriceRow p) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surfaceContainer),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaryFixed.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.grass_rounded, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.darkText)),
                  const SizedBox(height: 2),
                  Text(p.market,
                      style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _miniBars(p.up),
                const SizedBox(height: 6),
                Text.rich(TextSpan(children: [
                  TextSpan(
                      text: '${p.price} ',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.darkText)),
                  const TextSpan(
                      text: 'FCFA/kg',
                      style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant)),
                ])),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(p.up ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                        size: 12, color: p.up ? AppColors.primary : AppColors.error),
                    const SizedBox(width: 2),
                    Text('${p.up ? '+' : ''}${p.change}%',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: p.up ? AppColors.primary : AppColors.error)),
                  ],
                ),
              ],
            ),
          ],
        ),
      );

  Widget _miniBars(bool up) {
    final primary = up ? AppColors.primary : AppColors.error;
    final dim = up ? AppColors.primaryFixed : const Color(0xFFFFB4AB);
    final heights = up ? [12, 20, 16, 22, 26, 30] : [30, 26, 22, 18, 14, 10];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < heights.length; i++) ...[
          Container(
            width: 6,
            height: heights[i].toDouble(),
            decoration: BoxDecoration(
              color: i < 3 ? dim : primary,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
            ),
          ),
          if (i != heights.length - 1) const SizedBox(width: 3),
        ],
      ],
    );
  }
}

class _PriceRow {
  final String name;
  final String market;
  final int price;
  final double change;
  final bool up;
  const _PriceRow(this.name, this.market, this.price, this.change, this.up);
}
