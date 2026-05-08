import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/services/weather_service.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/bottom_nav.dart';
import '../../core/widgets/help_contents.dart';
import '../../core/widgets/help_sheet.dart';
import '../../core/widgets/speak_button.dart';

// Palette dérivée de la maquette HTML
class _T {
  static const bg = Color(0xFFF8FAF2);
  static const primary = Color(0xFF11511F);
  static const primaryContainer = Color(0xFF2D6A35);
  static const primaryFixed = Color(0xFFB0F3AF);
  static const onSurface = Color(0xFF191D18);
  static const onSurfaceVariant = Color(0xFF41493F);
  static const outline = Color(0xFF71796E);
  static const outlineVariant = Color(0xFFC0C9BC);
  static const surfaceContainerLow = Color(0xFFF2F5ED);
  static const secondary = Color(0xFFA33E00);
  static const secondaryContainer = Color(0xFFFD6C1A);
  static const blue = Color(0xFF3B82F6);
}

class ClimatScreen extends StatefulWidget {
  const ClimatScreen({super.key});

  @override
  State<ClimatScreen> createState() => _ClimatScreenState();
}

class _ClimatScreenState extends State<ClimatScreen> {
  WeatherData? _weather;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      HelpSheet.showIfFirstTime(
        context,
        screenKey: HelpContents.climatKey,
        title: HelpContents.climatTitle,
        subtitle: HelpContents.climatSubtitle,
        steps: HelpContents.climatSteps,
      );
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final w = await WeatherService.fetch();
      if (!mounted) return;
      setState(() {
        _weather = w;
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

  // ============== LOGIQUE — INCHANGÉE ==============
  List<(IconData, Color, String, String)> _buildAdvices(WeatherData w) {
    final list = <(IconData, Color, String, String)>[];

    final rainSoon = w.daily.take(3).any((d) => d.weatherCode >= 51 && d.weatherCode <= 82);
    if (rainSoon) {
      list.add((Icons.water_drop_rounded, _T.blue, 'Irrigation',
          "Suspension recommandée — pluies prévues dans les 3 prochains jours, évitez les pulvérisations (lessivage). Source : FAO."));
    }

    if (w.tempC >= 30) {
      list.add((Icons.local_florist_rounded, _T.primary, 'Traitement phytosanitaire',
          "Conditions optimales : pas de pluie attendue avant 18h. Arrosez tôt le matin ou en soirée pour limiter l'évapotranspiration. Source : INERA."));
    } else if (w.tempC < 22 && w.humidity > 80) {
      list.add((Icons.water_damage_rounded, _T.blue, 'Risque fongique',
          "Humidité ${w.humidity}% et température douce favorisent mildiou et anthracnose sur cacao. Surveillez les cabosses et aérez les plantations."));
    }

    if (w.uvIndex >= 8) {
      list.add((Icons.wb_sunny_rounded, _T.secondary, 'UV élevé (${w.uvIndex.round()})',
          "Indice UV ${WeatherService.uvLabel(w.uvIndex)}. Protégez pépinières et jeunes plants par ombrage. Évitez les travaux en plein soleil entre 11h-15h."));
    }

    if (w.windKmh >= 25) {
      list.add((Icons.air_rounded, _T.secondary, 'Vent fort (${w.windKmh.round()} km/h)',
          "Reportez les pulvérisations : la dérive des produits phyto réduit l'efficacité et peut contaminer les parcelles voisines."));
    } else if (w.windKmh < 15) {
      list.add((Icons.agriculture_rounded, _T.primary, 'Récolte / Séchage',
          "Vent faible (${w.windKmh.round()} km/h) — fenêtre favorable aux traitements ciblés et au séchage du cacao au soleil."));
    }

    if (w.humidity > 85 && w.tempC > 24) {
      list.add((Icons.bug_report_rounded, _T.secondary, 'Surveillance ravageurs',
          "Conditions chaudes et humides favorables aux mirides (cacao) et chenilles. Inspectez le revers des feuilles 2 fois par semaine."));
    }

    if (list.isEmpty) {
      list.add((Icons.check_circle_rounded, _T.primary, 'Conditions normales',
          "Aucun risque climatique majeur détecté. Poursuivez vos pratiques habituelles. Données : Open-Meteo."));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: _appBar(),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading && _weather == null
            ? const Center(child: CircularProgressIndicator(color: _T.primary))
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: [
                  if (_error != null) _errorBanner(_error!),
                  if (_weather != null && _weather!.isCached) _cacheBanner(_weather!),
                  if (_weather != null) ...[
                    _heroCard(_weather!),
                    const SizedBox(height: 16),
                    _quickStats(_weather!),
                    const SizedBox(height: 16),
                    _precipitationChart(_weather!),
                    const SizedBox(height: 16),
                    _humidityChart(_weather!),
                    const SizedBox(height: 24),
                    const Text('Prévisions 6 jours',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: _T.onSurface)),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 130,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _weather!.daily.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (_, i) => _forecastCard(_weather!.daily[i], i == 0),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text('Conseils culturaux',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: _T.onSurface)),
                    const SizedBox(height: 12),
                    for (final a in _buildAdvices(_weather!)) ...[
                      _adviceCard(a),
                      const SizedBox(height: 12),
                    ],
                  ],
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
            bottom: BorderSide(color: _T.primary.withValues(alpha: 0.10), width: 1),
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 1)),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  icon: const Icon(Icons.arrow_back_rounded, color: _T.primary),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LOCALISATION',
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: _T.outline,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _weather?.city ?? 'Chargement…',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700, color: _T.onSurface, height: 1.1),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                HelpButton(
                  screenKey: HelpContents.climatKey,
                  title: HelpContents.climatTitle,
                  subtitle: HelpContents.climatSubtitle,
                  steps: HelpContents.climatSteps,
                ),
                IconButton(
                  icon: Icon(Icons.refresh_rounded, color: _T.primary.withValues(alpha: _loading ? 0.4 : 1)),
                  onPressed: _loading ? null : _load,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============== HERO ==============
  Widget _heroCard(WeatherData w) {
    return _glassCard(
      padding: const EdgeInsets.all(24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -16,
            bottom: -16,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                color: _T.primary.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      w.condition,
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w700, color: _T.onSurface, height: 1.2),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ressenti ${w.feelsLikeC.round()}°C',
                      style: const TextStyle(
                          fontSize: 13, color: _T.onSurfaceVariant, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${w.tempC.round()}°',
                          style: GoogleFonts.newsreader(
                            fontSize: 64,
                            fontWeight: FontWeight.w500,
                            color: _T.primary,
                            height: 1,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'C',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: _T.primary.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: _T.secondaryContainer.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(w.icon, size: 56, color: _T.secondaryContainer),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============== QUICK STATS ==============
  Widget _quickStats(WeatherData w) {
    final stats = [
      (Icons.water_drop_outlined, 'Humidité', '${w.humidity}%'),
      (Icons.air_rounded, 'Vent', '${w.windKmh.round()} km/h'),
      (Icons.umbrella_outlined, 'Pluie', '${w.precipitationMm.toStringAsFixed(1)} mm'),
      (Icons.wb_sunny_outlined, 'UV', '${w.uvIndex.round()}'),
    ];
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.4,
      children: stats.map((s) => _glassCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _T.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(s.$1, color: _T.primary, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.$2.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w700,
                      color: _T.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s.$3,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600, color: _T.primary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      )).toList(),
    );
  }

  // ============== CHART 1 — PRECIPITATION ==============
  Widget _precipitationChart(WeatherData w) {
    // 8 prochaines heures à partir de maintenant
    final now = DateTime.now();
    final upcoming = w.hourly
        .where((h) => h.time.isAfter(now.subtract(const Duration(hours: 1))))
        .take(8)
        .toList();

    // Trouver l'heure avec la prob max pour la mettre en avant
    int peakIdx = 0;
    int peakValue = -1;
    for (int i = 0; i < upcoming.length; i++) {
      if (upcoming[i].precipProb > peakValue) {
        peakValue = upcoming[i].precipProb;
        peakIdx = i;
      }
    }

    String tip;
    if (peakValue >= 60) {
      tip = "Risque élevé de précipitations. Anticipez vos travaux extérieurs avant ${DateFormat('HH\'h\'').format(upcoming[peakIdx].time)}.";
    } else if (peakValue >= 30) {
      tip = "Risque modéré de précipitations en soirée. Anticipez vos travaux extérieurs.";
    } else if (peakValue >= 0) {
      tip = "Faible probabilité de pluie sur les prochaines heures. Conditions favorables aux activités extérieures.";
    } else {
      tip = "Données horaires indisponibles.";
    }

    return _glassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text('Probabilité de pluie',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600, color: _T.onSurface)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _T.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'AUJOURD\'HUI',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                    color: _T.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 140,
            child: upcoming.isEmpty
                ? const Center(
                    child: Text('Données horaires indisponibles',
                        style: TextStyle(color: _T.onSurfaceVariant, fontSize: 12)))
                : Stack(
                    children: [
                      // Lignes de grille
                      Positioned.fill(
                        child: Column(
                          children: [
                            const Spacer(),
                            Container(height: 1, color: _T.outlineVariant.withValues(alpha: 0.3)),
                            const Spacer(),
                            Container(height: 1, color: _T.outlineVariant.withValues(alpha: 0.3)),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                      // Barres
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: upcoming.asMap().entries.map((entry) {
                          final i = entry.key;
                          final p = entry.value;
                          final isPeak = i == peakIdx && peakValue > 0;
                          // Hauteur min 4% pour qu'on voit la barre, max 100%
                          final h = (p.precipProb / 100).clamp(0.04, 1.0);
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      '${p.precipProb}%',
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: isPeak ? _T.secondaryContainer : _T.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: double.infinity,
                                    height: (140 - 30) * h,
                                    decoration: BoxDecoration(
                                      color: isPeak ? _T.secondaryContainer : _T.primaryFixed,
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    DateFormat('HH\'h\'').format(p.time),
                                    style: TextStyle(
                                      fontSize: 10,
                                      letterSpacing: 0.5,
                                      fontWeight: FontWeight.w700,
                                      color: isPeak ? _T.onSurface : _T.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _T.surfaceContainerLow.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, color: _T.secondary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(tip,
                      style: const TextStyle(
                          fontSize: 13, color: _T.onSurfaceVariant, height: 1.4)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============== CHART 2 — HUMIDITY ==============
  Widget _humidityChart(WeatherData w) {
    final now = DateTime.now();
    final pts = w.hourly
        .where((h) => h.time.isAfter(now.subtract(const Duration(hours: 1))))
        .take(24)
        .toList();
    final avg = pts.isEmpty
        ? 0
        : (pts.map((p) => p.humidity).reduce((a, b) => a + b) / pts.length).round();

    // Étiquettes : 5 valeurs régulièrement espacées
    final labels = <String>[];
    if (pts.length >= 2) {
      final step = (pts.length - 1) / 4;
      for (int i = 0; i < 5; i++) {
        final idx = (i * step).round().clamp(0, pts.length - 1);
        labels.add(DateFormat('HH:mm').format(pts[idx].time));
      }
    }

    return _glassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Humidité (24h)',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w600, color: _T.onSurface)),
              Text(
                pts.isEmpty ? '—' : 'Moy. $avg%',
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600, color: _T.primaryContainer),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: pts.isEmpty
                ? const Center(
                    child: Text('Données indisponibles',
                        style: TextStyle(color: _T.onSurfaceVariant, fontSize: 12)))
                : CustomPaint(
                    painter: _HumidityPainter(pts.map((p) => p.humidity.toDouble()).toList()),
                    child: const SizedBox.expand(),
                  ),
          ),
          const SizedBox(height: 8),
          if (labels.length == 5)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: labels
                  .map((l) => Text(
                        l,
                        style: const TextStyle(
                          fontSize: 10,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w700,
                          color: _T.onSurfaceVariant,
                        ),
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }

  // ============== FORECAST ==============
  Widget _forecastCard(DailyForecast d, bool isToday) {
    final isRain = d.weatherCode >= 51 && d.weatherCode <= 82;
    final iconColor = isRain ? _T.blue : _T.secondaryContainer;
    final borderColor = isRain
        ? _T.blue.withValues(alpha: 0.3)
        : _T.primary.withValues(alpha: 0.20);
    String label;
    if (isToday) {
      label = "AUJ.";
    } else {
      label = DateFormat('EEE', 'fr').format(d.date).replaceAll('.', '').toUpperCase();
      if (label.length > 4) label = label.substring(0, 3);
      label = '$label.';
    }
    return Container(
      width: 92,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(14),
        border: Border(
          bottom: BorderSide(color: borderColor, width: 4),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 1)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 10,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w700,
                  color: _T.onSurfaceVariant)),
          Icon(d.icon, size: 32, color: iconColor),
          Text('${d.tempMaxC.round()}°',
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w700, color: _T.onSurface)),
        ],
      ),
    );
  }

  // ============== ADVICE CARD ==============
  Widget _adviceCard((IconData, Color, String, String) a) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(14),
        border: Border(
          left: BorderSide(color: a.$2, width: 4),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 1)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: a.$2.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(a.$1, color: a.$2, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.$3,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600, color: _T.onSurface, height: 1.2)),
                const SizedBox(height: 4),
                Text(a.$4,
                    style: const TextStyle(
                        fontSize: 13, color: _T.onSurfaceVariant, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SpeakButton(
            text: '${a.$3}. ${a.$4}',
            size: 36,
            color: a.$2,
            tooltip: 'Écouter ce conseil',
          ),
        ],
      ),
    );
  }

  // ============== UTILS ==============
  Widget _glassCard({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 12, offset: const Offset(0, 2)),
        ],
      ),
      child: child,
    );
  }

  Widget _errorBanner(String err) => Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text('Erreur : $err',
            style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 12)),
      );

  Widget _cacheBanner(WeatherData w) {
    final hours = DateTime.now().difference(w.fetchedAt).inHours;
    final mins = DateTime.now().difference(w.fetchedAt).inMinutes;
    final ago = hours >= 1
        ? 'il y a ${hours}h'
        : (mins >= 1 ? 'il y a $mins min' : 'à l\'instant');
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFCD34D)),
      ),
      child: Row(
        children: [
          const Icon(Icons.history_rounded,
              size: 18, color: Color(0xFFB45309)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Données du cache — dernière mise à jour $ago. Connectez-vous pour rafraîchir.',
              style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF78350F),
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// ============== PAINTER POUR LA COURBE D'HUMIDITÉ ==============
class _HumidityPainter extends CustomPainter {
  final List<double> values; // 0..100
  _HumidityPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    // Lignes verticales de grille (5 séparateurs)
    final gridPaint = Paint()
      ..color = _T.outlineVariant.withValues(alpha: 0.3)
      ..strokeWidth = 1;
    for (int i = 0; i < 5; i++) {
      final x = size.width * i / 4;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    // Construire le path
    final path = Path();
    final fillPath = Path();

    final n = values.length;
    final step = n > 1 ? size.width / (n - 1) : size.width;

    // Normaliser : on utilise toujours 0..100 pour l'humidité (échelle absolue)
    double yFor(double v) {
      // marge en haut 10%, en bas 5%
      const topPad = 0.1;
      const botPad = 0.95;
      final norm = (v / 100).clamp(0.0, 1.0);
      return size.height * (botPad - norm * (botPad - topPad));
    }

    final points = <Offset>[
      for (int i = 0; i < n; i++) Offset(i * step, yFor(values[i])),
    ];

    path.moveTo(points[0].dx, points[0].dy);
    fillPath.moveTo(points[0].dx, size.height);
    fillPath.lineTo(points[0].dx, points[0].dy);

    // Courbe Bézier lissée entre les points
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final cp1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final cp2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p1.dx, p1.dy);
      fillPath.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p1.dx, p1.dy);
    }

    fillPath.lineTo(points.last.dx, size.height);
    fillPath.close();

    // Fill avec gradient
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _T.primaryContainer.withValues(alpha: 0.30),
          _T.primaryContainer.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    // Trait
    final strokePaint = Paint()
      ..color = _T.primaryContainer
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _HumidityPainter old) =>
      old.values.length != values.length ||
      old.values.indexed.any((e) => values[e.$1] != e.$2);
}
