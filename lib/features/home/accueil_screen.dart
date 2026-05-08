import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/annonces_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/calendrier_cultural_service.dart';
import '../../core/services/mes_cultures_service.dart';
import '../../core/services/profile_service.dart';
import '../../core/services/weather_service.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/bottom_nav.dart';
import '../../core/widgets/help_contents.dart';
import '../../core/widgets/help_sheet.dart';
import '../../core/widgets/skeleton.dart';
import '../diagnostic/services/diagnostic_history_service.dart';
import '../diagnostic/services/disease_info.dart';
import '../diagnostic/traitement_screen.dart' show TraitementArgs;

// Palette dérivée de la maquette HTML
class _Tokens {
  static const bg = Color(0xFFF8FAF2);
  static const primary = Color(0xFF11511F);
  static const primaryDark = Color(0xFF0E3A11);
  static const primaryFixed = Color(0xFFB0F3AF);
  static const onSurfaceVariant = Color(0xFF41493F);
  static const outlineVariant = Color(0xFFC0C9BC);
  static const surfaceContainer = Color(0xFFECEFE7);
  static const secondary = Color(0xFFA33E00);
  static const secondaryContainer = Color(0xFFFD6C1A);
  static const error = Color(0xFFBA1A1A);
}

class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  WeatherData? _weather;
  UserProfile? _profile;
  List<DiagnosticEntry> _history = const [];
  bool _historyLoaded = false;
  List<Annonce> _myAnnonces = const [];
  Set<String> _mesCultures = const {};

  @override
  void initState() {
    super.initState();
    _loadWeather();
    _loadProfile();
    _loadHistory();
    _loadMyAnnonces();
    _loadMesCultures();
  }

  Future<void> _loadMesCultures() async {
    final s = await MesCulturesService.asSet();
    if (!mounted) return;
    setState(() => _mesCultures = s);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Premier passage : afficher le tutoriel d'aide
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      HelpSheet.showIfFirstTime(
        context,
        screenKey: HelpContents.accueilKey,
        title: HelpContents.accueilTitle,
        subtitle: HelpContents.accueilSubtitle,
        steps: HelpContents.accueilSteps,
      );
    });
  }

  Future<void> _loadHistory() async {
    final h = await DiagnosticHistoryService.load();
    if (!mounted) return;
    setState(() {
      _history = h;
      _historyLoaded = true;
    });
  }

  Future<void> _loadMyAnnonces() async {
    if (!AuthService.isLoggedIn) {
      if (!mounted) return;
      setState(() => _myAnnonces = const []);
      return;
    }
    try {
      final uid = AuthService.currentUser?.id;
      if (uid == null) return;
      final list = await AnnoncesService.listByUser(uid, limit: 50);
      if (!mounted) return;
      setState(() => _myAnnonces = list);
    } catch (_) {
      // silencieux
    }
  }

  Future<void> _refreshAll() async {
    await Future.wait([
      _loadWeather(),
      _loadProfile(),
      _loadHistory(),
      _loadMyAnnonces(),
      _loadMesCultures(),
    ]);
  }

  /// Compte des diagnostics ce mois-ci.
  int get _diagnosticsCeMois {
    final now = DateTime.now();
    return _history
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .length;
  }

  /// L'action calendrier la plus pertinente du mois.
  /// Priorité 1 : actions sur MES cultures (si déclarées).
  /// Priorité 2 : récoltes/semis avant entretien/traitement.
  CulturalAction? get _actionPrioritaire {
    final all =
        CalendrierCulturalService.actionsForMonth(DateTime.now().month);
    if (all.isEmpty) return null;

    // Filtre sur les cultures déclarées de l'utilisateur (si applicable)
    final mes = _mesCultures.isNotEmpty
        ? all.where((a) => _mesCultures.contains(a.culture)).toList()
        : all;
    final pool = mes.isNotEmpty ? mes : all;

    // Priorité aux récoltes et semis (les plus actionnables)
    return pool.firstWhere(
      (a) => a.type == ActionType.recolte || a.type == ActionType.semis,
      orElse: () => pool.first,
    );
  }

  bool get _isProducteurConnecte =>
      AuthService.isLoggedIn && _profile?.role.toLowerCase() == 'producteur';

  /// Helper : haptique léger + navigation
  void _go(String route) {
    HapticFeedback.lightImpact();
    Navigator.pushNamed(context, route);
  }

  Future<void> _loadWeather() async {
    try {
      final w = await WeatherService.fetch();
      if (!mounted) return;
      setState(() => _weather = w);
    } catch (_) {
      // Silencieux — le bandeau affiche les valeurs par défaut
    }
  }

  Future<void> _loadProfile() async {
    final p = await ProfileService.currentProfile();
    if (!mounted) return;
    setState(() => _profile = p);
  }

  // ============== LOGIQUE — INCHANGÉE ==============
  String? _alertMessage() {
    final w = _weather;
    if (w == null) return null;
    final today = DateTime.now();
    for (final d in w.daily) {
      final isRain = d.weatherCode >= 51 && d.weatherCode <= 82;
      if (!isRain) continue;
      final diff = d.date.difference(DateTime(today.year, today.month, today.day)).inDays;
      if (diff < 0 || diff > 3) continue;
      final jour = diff == 0
          ? "aujourd'hui"
          : diff == 1
              ? 'demain'
              : _jourSemaine(d.date.weekday);
      return 'Pluie prévue $jour — évitez les traitements phytosanitaires la veille (lessivage).';
    }
    if (w.uvIndex >= 8) {
      return 'Indice UV très élevé (${w.uvIndex.round()}) — protégez les jeunes pousses et hydratez les sols.';
    }
    if (w.windKmh >= 30) {
      return 'Vent fort (${w.windKmh.round()} km/h) — reportez tout traitement par pulvérisation.';
    }
    return null;
  }

  String _jourSemaine(int w) {
    const j = ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche'];
    return j[(w - 1).clamp(0, 6)];
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dDay = DateTime(d.year, d.month, d.day);
    final diff = today.difference(dDay).inDays;
    if (diff == 0) return "AUJOURD'HUI";
    if (diff == 1) return 'HIER';
    const mois = ['JAN', 'FÉV', 'MAR', 'AVR', 'MAI', 'JUIN', 'JUIL', 'AOÛ', 'SEP', 'OCT', 'NOV', 'DÉC'];
    return '${d.day} ${mois[d.month - 1]}.';
  }

  // ============== BUILD ==============
  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: _appBar(),
      body: RefreshIndicator(
        onRefresh: _refreshAll,
        color: _Tokens.primary,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            _welcomeSection(),
            const SizedBox(height: 16),
            _weather == null ? _weatherSkeleton() : _weatherCard(),
            const SizedBox(height: 20),
            if (_isProducteurConnecte) ...[
              _dashboardCard(),
              const SizedBox(height: 20),
            ],
            _modulesGrid(),
            const SizedBox(height: 20),
            _calendrierBanner(),
            const SizedBox(height: 24),
            _analysesHeader(),
            const SizedBox(height: 12),
            _analysesScroll(),
          ],
        ),
      ),
      bottomNavigationBar: const AgroBottomNav(currentIndex: 0),
    );
  }

  // ============== APP BAR ==============
  PreferredSizeWidget _appBar() {
    final p = context.p;
    return PreferredSize(
      preferredSize: const Size.fromHeight(64),
      child: Container(
        decoration: BoxDecoration(
          color: p.surface.withValues(alpha: 0.85),
          border: Border(
            bottom: BorderSide(color: _Tokens.primary.withValues(alpha: 0.10), width: 1),
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 2)),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _go(AppRoutes.profil),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _Tokens.primary.withValues(alpha: 0.20), width: 2),
                      color: _Tokens.primaryFixed,
                    ),
                    child: Center(
                      child: Text(
                        _profile?.initiales ?? '?',
                        style: const TextStyle(
                            color: _Tokens.primary, fontWeight: FontWeight.w800, fontSize: 14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'AgroLink CI',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _Tokens.primaryDark,
                      letterSpacing: -0.2),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Aide',
                  icon: const Icon(Icons.help_outline_rounded,
                      color: _Tokens.primaryDark),
                  onPressed: () => HelpSheet.showManually(
                    context,
                    screenKey: HelpContents.accueilKey,
                    title: HelpContents.accueilTitle,
                    subtitle: HelpContents.accueilSubtitle,
                    steps: HelpContents.accueilSteps,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.notifications_none_rounded, color: _Tokens.primaryDark),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============== WELCOME ==============
  Widget _welcomeSection() {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, d MMMM', 'fr').format(now).toUpperCase();
    final nom = _profile?.nom ?? 'Producteur';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dateStr,
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 2,
            fontWeight: FontWeight.w700,
            color: _Tokens.primary.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Heureux de vous revoir, ',
                style: GoogleFonts.newsreader(
                  fontSize: 26,
                  fontWeight: FontWeight.w500,
                  fontStyle: FontStyle.italic,
                  color: _Tokens.primary,
                  height: 1.2,
                ),
              ),
              TextSpan(
                text: nom,
                style: GoogleFonts.newsreader(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: _Tokens.primary,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============== WEATHER CARD ==============
  Widget _weatherCard() {
    final w = _weather;
    final temp = w != null ? '${w.tempC.round()}°C' : '—';
    final cond = w != null ? '${w.condition} • ${w.city}' : 'Chargement...';
    final humid = w != null ? '${w.humidity}%' : '--';
    final wind = w != null ? '${w.windKmh.round()}' : '--';
    final uv = w != null ? w.uvIndex : 0.0;
    final uvLabel = uv >= 8 ? 'Élevé' : uv >= 6 ? 'Modéré' : 'Faible';

    // Mini-bar pour les températures sur 7 prochains points (utilise daily si dispo)
    final bars = (w?.daily ?? const [])
        .take(7)
        .map((d) => d.tempMaxC)
        .toList();

    return GestureDetector(
      onTap: () => _go(AppRoutes.climat),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 12, offset: const Offset(0, 2)),
          ],
        ),
        child: Stack(
          children: [
            // Soleil discret en arrière-plan
            Positioned(
              top: -8,
              right: -8,
              child: Opacity(
                opacity: 0.10,
                child: Icon(w?.icon ?? Icons.wb_sunny_rounded, size: 90, color: _Tokens.primary),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            temp,
                            style: GoogleFonts.newsreader(
                              fontSize: 52,
                              fontWeight: FontWeight.w500,
                              color: _Tokens.primary,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cond,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _Tokens.primary.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: _Tokens.secondary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: _Tokens.secondary.withValues(alpha: 0.20)),
                      ),
                      child: Text(
                        'UV ${uv.toStringAsFixed(1)} $uvLabel',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: _Tokens.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: _Tokens.primary.withValues(alpha: 0.05))),
                  ),
                  child: Row(
                    children: [
                      _weatherStat(Icons.water_drop_outlined, humid, 'Humidité'),
                      Container(
                          width: 1,
                          height: 40,
                          color: _Tokens.primary.withValues(alpha: 0.05)),
                      _weatherStat(Icons.air_rounded, wind, 'Vent (km/h)', smallSuffix: true),
                      Container(
                          width: 1,
                          height: 40,
                          color: _Tokens.primary.withValues(alpha: 0.05)),
                      _weatherStat(Icons.wb_sunny_outlined,
                          w != null ? w.precipitationMm.toStringAsFixed(1) : '--', 'Pluie (mm)'),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                _miniBars(bars),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _weatherStat(IconData icon, String value, String label, {bool smallSuffix = false}) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: _Tokens.primary.withValues(alpha: 0.6), size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: _Tokens.primary),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w700,
              color: _Tokens.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniBars(List<double> values) {
    if (values.isEmpty) {
      return SizedBox(
        height: 36,
        child: Opacity(
          opacity: 0.4,
          child: Row(
            children: List.generate(7, (i) {
              final h = [0.5, 0.65, 0.8, 1.0, 0.85, 0.55, 0.4][i];
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      heightFactor: h,
                      child: Container(
                        decoration: BoxDecoration(
                          color: _Tokens.primary.withValues(alpha: 0.20 + h * 0.4),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      );
    }
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final minV = values.reduce((a, b) => a < b ? a : b);
    final range = (maxV - minV).abs() < 0.1 ? 1.0 : (maxV - minV);
    return SizedBox(
      height: 36,
      child: Opacity(
        opacity: 0.5,
        child: Row(
          children: values.map((v) {
            final h = ((v - minV) / range).clamp(0.15, 1.0);
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    heightFactor: h,
                    child: Container(
                      decoration: BoxDecoration(
                        color: _Tokens.primary.withValues(alpha: 0.20 + h * 0.4),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ============== MODULES GRID ==============
  Widget _modulesGrid() {
    final hasAlert = _alertMessage() != null;
    return SizedBox(
      height: 420,
      child: Column(
        children: [
          // Top : Diagnostic IA (full width)
          Expanded(child: _diagnosticHero()),
          const SizedBox(height: 12),
          // Bottom : 2 colonnes
          Expanded(
            child: Row(
              children: [
                Expanded(child: _prixCard()),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(child: _smallCard(
                        icon: Icons.storefront_rounded,
                        title: 'Marché',
                        subtitle: 'Vente directe',
                        bg: _Tokens.primaryFixed.withValues(alpha: 0.4),
                        iconBg: _Tokens.primaryFixed,
                        iconColor: _Tokens.primary,
                        textColor: _Tokens.primary,
                        onTap: () => _go(AppRoutes.marche),
                      )),
                      const SizedBox(height: 12),
                      Expanded(child: _smallCard(
                        icon: hasAlert ? Icons.warning_amber_rounded : Icons.cloud_rounded,
                        title: 'Climat',
                        subtitle: hasAlert ? 'Alerte active' : 'Prévisions 6 j',
                        bg: hasAlert
                            ? _Tokens.secondaryContainer.withValues(alpha: 0.10)
                            : Colors.white,
                        iconBg: hasAlert
                            ? _Tokens.secondaryContainer.withValues(alpha: 0.20)
                            : const Color(0xFFFEF3C7),
                        iconColor: hasAlert ? _Tokens.secondary : const Color(0xFFF4A800),
                        textColor: hasAlert ? _Tokens.secondary : _Tokens.primary,
                        borderColor: hasAlert ? _Tokens.secondaryContainer.withValues(alpha: 0.20) : null,
                        onTap: () => _go(AppRoutes.climat),
                      )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _diagnosticHero() {
    return GestureDetector(
      onTap: () => _go(AppRoutes.diagnostic),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image de fond
            Image.network(
              'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=900&q=80',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: _Tokens.primary),
            ),
            // Gradient sombre du bas vers le haut
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    _Tokens.primary.withValues(alpha: 0.92),
                    _Tokens.primary.withValues(alpha: 0.20),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            // Contenu en bas
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.psychology_rounded, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Diagnostic IA',
                    style: TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white, height: 1.2),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Analysez vos cultures instantanément',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.photo_camera_rounded, color: _Tokens.primary, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Scanner maintenant',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w800, color: _Tokens.primary),
                        ),
                      ],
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

  Widget _prixCard() {
    return GestureDetector(
      onTap: () => _go(AppRoutes.prix),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 1)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Icon(Icons.trending_up_rounded, color: _Tokens.secondary),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '+4%',
                    style: TextStyle(
                        fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFF166534)),
                  ),
                ),
              ],
            ),
            const Spacer(),
            const Text(
              'CACAO (KG)',
              style: TextStyle(
                  fontSize: 9, letterSpacing: 0.8, fontWeight: FontWeight.w700, color: _Tokens.onSurfaceVariant),
            ),
            const SizedBox(height: 2),
            const Text(
              '1 500 FCFA',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _Tokens.primary),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 26,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [0.5, 0.65, 0.35, 0.75, 1.0]
                    .map((h) => Padding(
                          padding: const EdgeInsets.only(right: 3),
                          child: Container(
                            width: 6,
                            height: 26 * h,
                            decoration: BoxDecoration(
                              color: _Tokens.primary.withValues(alpha: 0.15 + h * 0.45),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color bg,
    required Color iconBg,
    required Color iconColor,
    required Color textColor,
    Color? borderColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor ?? Colors.white.withValues(alpha: 0.4)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 1)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: textColor),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w700,
                      color: textColor.withValues(alpha: 0.7),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============== ANALYSES ==============
  Widget _analysesHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Analyses Récentes',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _Tokens.primary),
        ),
        if (_history.isNotEmpty)
          GestureDetector(
            onTap: () => _go(AppRoutes.diagnosticHistorique),
            child: Container(
              padding: const EdgeInsets.only(bottom: 2),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: _Tokens.primary.withValues(alpha: 0.20)),
                ),
              ),
              child: const Text(
                'VOIR TOUT',
                style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                    color: _Tokens.primary),
              ),
            ),
          ),
      ],
    );
  }

  Widget _analysesScroll() {
    // Skeleton pendant le chargement initial
    if (!_historyLoaded) {
      return SizedBox(
        height: 220,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, __) => _analyseSkeletonCard(),
        ),
      );
    }
    if (_history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: const [
            Icon(Icons.psychology_outlined, color: _Tokens.onSurfaceVariant),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "Aucune analyse pour le moment. Lancez un diagnostic depuis l'accueil.",
                style: TextStyle(fontSize: 13, color: _Tokens.onSurfaceVariant, height: 1.4),
              ),
            ),
          ],
        ),
      );
    }
    return SizedBox(
      height: 220,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _history.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          if (i == _history.length) return _analyseAddCard();
          return _analyseCard(_history[i]);
        },
      ),
    );
  }

  Widget _analyseCard(DiagnosticEntry e) {
    final info = DiseaseCatalog.lookup(e.label);
    final isHealthy = e.label.toLowerCase().contains('sain') ||
        e.label.toLowerCase().contains('healthy');
    final statusColor = isHealthy ? _Tokens.primary : _Tokens.error;
    final statusText = isHealthy ? 'Culture saine' : 'Anomalie détectée';
    final statusIcon = isHealthy ? Icons.verified_rounded : Icons.error_outline_rounded;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.traitement,
        arguments: TraitementArgs(info: info, confidence: e.confidence),
      ),
      child: Container(
        width: 176,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 1)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: double.infinity,
                height: 110,
                child: e.imagePath != null && File(e.imagePath!).existsSync()
                    ? Image.file(File(e.imagePath!), fit: BoxFit.cover)
                    : Container(
                        color: _Tokens.surfaceContainer,
                        child: const Icon(Icons.eco_rounded,
                            color: _Tokens.primary, size: 36),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              e.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600, color: _Tokens.primary),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(statusIcon, size: 11, color: statusColor),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    statusText,
                    style: TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w700, color: statusColor),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _formatDate(e.date),
              style: const TextStyle(
                  fontSize: 9, color: _Tokens.outlineVariant, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _analyseAddCard() {
    return GestureDetector(
      onTap: () => _go(AppRoutes.diagnostic),
      child: Container(
        width: 176,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _Tokens.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 110,
              decoration: BoxDecoration(
                color: _Tokens.surfaceContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add_a_photo_outlined,
                  color: _Tokens.outlineVariant, size: 32),
            ),
            const SizedBox(height: 10),
            const Text(
              'Nouvelle analyse',
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600, color: _Tokens.primary),
            ),
            const SizedBox(height: 4),
            const Text(
              'Toucher pour scanner',
              style: TextStyle(
                  fontSize: 10, color: _Tokens.onSurfaceVariant, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  // ============== SKELETONS ==============
  Widget _weatherSkeleton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 12, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Skeleton.line(width: 100, height: 48, radius: 8),
                    const SizedBox(height: 8),
                    Skeleton.line(width: 160, height: 14),
                  ],
                ),
              ),
              Skeleton.line(width: 90, height: 24, radius: 999),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: const [
              Expanded(child: _WeatherStatSkeleton()),
              SizedBox(width: 8),
              Expanded(child: _WeatherStatSkeleton()),
              SizedBox(width: 8),
              Expanded(child: _WeatherStatSkeleton()),
            ],
          ),
          const SizedBox(height: 12),
          Skeleton.box(height: 36, radius: 4),
        ],
      ),
    );
  }

  Widget _analyseSkeletonCard() {
    return Container(
      width: 176,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Skeleton.box(height: 110, radius: 10),
          const SizedBox(height: 10),
          Skeleton.line(width: 130, height: 13),
          const SizedBox(height: 6),
          Skeleton.line(width: 100, height: 10),
          const SizedBox(height: 6),
          Skeleton.line(width: 70, height: 9),
        ],
      ),
    );
  }

  // ============== DASHBOARD PRODUCTEUR ==============
  Widget _dashboardCard() {
    final hasAlert = _alertMessage() != null;
    final action = _actionPrioritaire;
    final nbAnnonces = _myAnnonces.length;
    final nbDiagMois = _diagnosticsCeMois;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _Tokens.primary,
            _Tokens.primaryDark,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _Tokens.primary.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.dashboard_rounded,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MON ACTIVITÉ',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w800,
                            color: Colors.white.withValues(alpha: 0.85),
                          )),
                      const SizedBox(height: 2),
                      Text(
                        'Bonjour ${_profile?.nom.split(" ").first ?? "producteur"}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Stats row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Expanded(
                  child: _statTile(
                    value: '$nbAnnonces',
                    label: nbAnnonces > 1 ? 'ANNONCES ACTIVES' : 'ANNONCE ACTIVE',
                    onTap: () => _go(AppRoutes.marche),
                  ),
                ),
                Container(
                    width: 1, height: 50,
                    color: Colors.white.withValues(alpha: 0.15)),
                Expanded(
                  child: _statTile(
                    value: '$nbDiagMois',
                    label: 'DIAGNOSTICS CE MOIS',
                    onTap: () => _go(AppRoutes.diagnostic),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.10)),
          // Action prioritaire ou alerte
          if (hasAlert)
            _dashboardAlert(_alertMessage()!)
          else if (action != null)
            _dashboardAction(action)
          else
            _dashboardEmpty(),
        ],
      ),
    );
  }

  Widget _statTile({
    required String value,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Text(value,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1)),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                  fontSize: 9,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.85),
                )),
          ],
        ),
      ),
    );
  }

  Widget _dashboardAction(CulturalAction a) {
    return InkWell(
      onTap: () => _go(AppRoutes.calendrier),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 14, 16),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: a.type.color.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(a.type.icon, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('À FAIRE CE MOIS',
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w800,
                        color: Colors.white.withValues(alpha: 0.75),
                      )),
                  const SizedBox(height: 2),
                  Text(
                    '${a.culture} — ${a.type.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_rounded,
                color: Colors.white.withValues(alpha: 0.85), size: 18),
          ],
        ),
      ),
    );
  }

  Widget _dashboardAlert(String message) {
    return InkWell(
      onTap: () => _go(AppRoutes.climat),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 14, 16),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: _Tokens.secondaryContainer.withValues(alpha: 0.30),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ALERTE MÉTÉO',
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w800,
                        color: Colors.white.withValues(alpha: 0.75),
                      )),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_rounded,
                color: Colors.white.withValues(alpha: 0.85), size: 18),
          ],
        ),
      ),
    );
  }

  Widget _dashboardEmpty() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.check_circle_outline_rounded,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Aucune action urgente. Belle journée pour observer vos parcelles !',
              style: TextStyle(
                fontSize: 12.5,
                color: Colors.white.withValues(alpha: 0.90),
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============== CALENDRIER BANNER ==============
  Widget _calendrierBanner() {
    final now = DateTime.now();
    final actions = CalendrierCulturalService.actionsForMonth(now.month);
    final saison = CalendrierCulturalService.saisonDuMois(now.month);
    final preview = actions.take(2).toList();

    return GestureDetector(
      onTap: () => _go(AppRoutes.calendrier),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [saison.color, saison.color.withValues(alpha: 0.65)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: saison.color.withValues(alpha: 0.25),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(saison.icon, color: Colors.white, size: 18),
                const SizedBox(width: 6),
                Text('CALENDRIER • ${saison.label.toUpperCase()}',
                    style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w800,
                        color: Colors.white.withValues(alpha: 0.90))),
                const Spacer(),
                Icon(Icons.arrow_forward_rounded,
                    size: 18, color: Colors.white.withValues(alpha: 0.85)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              actions.isEmpty
                  ? 'Aucune action critique ce mois-ci.'
                  : '${actions.length} action${actions.length > 1 ? 's' : ''} '
                      'recommandée${actions.length > 1 ? 's' : ''} ce mois-ci',
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.3),
            ),
            if (preview.isNotEmpty) ...[
              const SizedBox(height: 10),
              for (final a in preview) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 4, right: 8),
                      width: 6, height: 6,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${a.culture} — ${a.type.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.95)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
              ],
              if (actions.length > preview.length)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '+ ${actions.length - preview.length} autre${actions.length - preview.length > 1 ? 's' : ''}',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WeatherStatSkeleton extends StatelessWidget {
  const _WeatherStatSkeleton();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Skeleton.circle(size: 22),
        const SizedBox(height: 6),
        Skeleton.line(width: 40, height: 16),
        const SizedBox(height: 4),
        Skeleton.line(width: 50, height: 9),
      ],
    );
  }
}
