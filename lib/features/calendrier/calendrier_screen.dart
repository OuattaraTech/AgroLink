import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/services/calendrier_cultural_service.dart';
import '../../core/services/mes_cultures_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/help_contents.dart';
import '../../core/widgets/help_sheet.dart';

class CalendrierScreen extends StatefulWidget {
  const CalendrierScreen({super.key});

  @override
  State<CalendrierScreen> createState() => _CalendrierScreenState();
}

/// Marqueur spécial pour le filtre "Mes cultures déclarées".
const String _kFilterMine = '__mine__';

class _CalendrierScreenState extends State<CalendrierScreen> {
  late int _selectedMonth;
  String? _filterCulture;
  Set<String> _mesCultures = const {};

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime.now().month;
    _loadMesCultures();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      HelpSheet.showIfFirstTime(
        context,
        screenKey: HelpContents.calendrierKey,
        title: HelpContents.calendrierTitle,
        subtitle: HelpContents.calendrierSubtitle,
        steps: HelpContents.calendrierSteps,
      );
    });
  }

  Future<void> _loadMesCultures() async {
    final s = await MesCulturesService.asSet();
    if (!mounted) return;
    setState(() {
      _mesCultures = s;
      // Si l'utilisateur a déclaré des cultures, on filtre par défaut sur elles
      if (s.isNotEmpty && _filterCulture == null) {
        _filterCulture = _kFilterMine;
      }
    });
  }

  /// Liste filtrée selon : (a) culture précise, (b) "Mes cultures", (c) tout.
  List<CulturalAction> _filteredActions(int month) {
    if (_filterCulture == _kFilterMine) {
      return CalendrierCulturalService.actionsForMonth(month)
          .where((a) => _mesCultures.contains(a.culture))
          .toList();
    }
    return CalendrierCulturalService.actionsForMonth(month,
        culture: _filterCulture);
  }

  @override
  Widget build(BuildContext context) {
    final actions = _filteredActions(_selectedMonth);
    final saison = CalendrierCulturalService.saisonDuMois(_selectedMonth);

    // Groupement par type d'action
    final byType = <ActionType, List<CulturalAction>>{};
    for (final a in actions) {
      byType.putIfAbsent(a.type, () => []).add(a);
    }
    final orderedTypes = [
      ActionType.semis,
      ActionType.recolte,
      ActionType.entretien,
      ActionType.traitement,
      ActionType.taille,
      ActionType.irrigation,
    ].where(byType.containsKey).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Calendrier cultural',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
        actions: [
          HelpButton(
            screenKey: HelpContents.calendrierKey,
            title: HelpContents.calendrierTitle,
            subtitle: HelpContents.calendrierSubtitle,
            steps: HelpContents.calendrierSteps,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _saisonCard(saison),
          const SizedBox(height: 16),
          _monthSelector(),
          const SizedBox(height: 16),
          _cultureFilter(),
          const SizedBox(height: 20),
          if (actions.isEmpty)
            _emptyView()
          else ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                '${actions.length} action${actions.length > 1 ? 's' : ''} '
                'recommandée${actions.length > 1 ? 's' : ''}',
                style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurfaceVariant),
              ),
            ),
            for (final type in orderedTypes) ...[
              _typeSection(type, byType[type]!),
              const SizedBox(height: 14),
            ],
          ],
          const SizedBox(height: 16),
          _disclaimer(),
        ],
      ),
    );
  }

  // ============== SAISON CARD ==============
  Widget _saisonCard(Saison s) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [s.color, s.color.withValues(alpha: 0.7)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(s.icon, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SAISON ACTUELLE',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w800,
                      color: Colors.white.withValues(alpha: 0.85),
                    )),
                const SizedBox(height: 4),
                Text(s.label,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.2)),
                const SizedBox(height: 2),
                Text(s.periode,
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============== MONTH SELECTOR ==============
  Widget _monthSelector() {
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text('MOIS',
              style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurfaceVariant)),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(12, (i) {
              final month = i + 1;
              final selected = month == _selectedMonth;
              final isCurrent = month == now.month;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedMonth = month);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 64,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? AppColors.primary
                            : AppColors.outlineVariant,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          CalendrierCulturalService.noms[i].substring(0, 3).toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: selected ? Colors.white : AppColors.darkText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$month',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: selected ? Colors.white : AppColors.darkText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          width: 4, height: 4,
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? (selected ? Colors.white : AppColors.accentOrange)
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  // ============== CULTURE FILTER ==============
  Widget _cultureFilter() {
    // Construit la liste avec en tête : Toutes / Mes cultures (si déclarées) / cultures
    final cultures = <String>[
      'Toutes',
      if (_mesCultures.isNotEmpty) _kFilterMine,
      ...CalendrierCulturalService.cultures,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 8),
          child: Text('CULTURE',
              style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurfaceVariant)),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: cultures.map((c) {
              final isAll = c == 'Toutes';
              final isMine = c == _kFilterMine;
              final selected = isAll
                  ? _filterCulture == null
                  : _filterCulture == c;
              final label = isMine ? 'Mes cultures' : c;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _filterCulture = isAll ? null : c);
                  },
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: selected
                            ? AppColors.primary
                            : (isMine
                                ? AppColors.primary.withValues(alpha: 0.40)
                                : AppColors.outlineVariant),
                        width: isMine && !selected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isMine) ...[
                          Icon(Icons.star_rounded,
                              size: 14,
                              color: selected
                                  ? Colors.white
                                  : AppColors.primary),
                          const SizedBox(width: 4),
                        ] else if (!isAll) ...[
                          Icon(Icons.eco_rounded,
                              size: 13,
                              color: selected
                                  ? Colors.white
                                  : AppColors.primary),
                          const SizedBox(width: 4),
                        ],
                        Text(label,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : AppColors.darkText)),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ============== TYPE SECTION ==============
  Widget _typeSection(ActionType type, List<CulturalAction> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: type.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(type.icon, color: type.color, size: 16),
            ),
            const SizedBox(width: 8),
            Text(type.label.toUpperCase(),
                style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w800,
                    color: type.color)),
          ],
        ),
        const SizedBox(height: 8),
        for (final action in items) ...[
          _actionCard(action, type),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _actionCard(CulturalAction action, ActionType type) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: type.color, width: 4)),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.eco_rounded, size: 14, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(action.culture,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 6),
          Text(action.description,
              style: const TextStyle(
                  fontSize: 13.5, color: AppColors.darkText, height: 1.45)),
        ],
      ),
    );
  }

  // ============== EMPTY ==============
  Widget _emptyView() => Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          children: const [
            Icon(Icons.agriculture_rounded, size: 48, color: AppColors.outline),
            SizedBox(height: 10),
            Text('Aucune action ce mois-ci',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText)),
            SizedBox(height: 6),
            Text(
              'Profitez-en pour observer vos parcelles et préparer la prochaine campagne.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 12, color: AppColors.onSurfaceVariant, height: 1.5),
            ),
          ],
        ),
      );

  // ============== DISCLAIMER ==============
  Widget _disclaimer() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        'Recommandations basées sur les pratiques agronomiques courantes en Côte d\'Ivoire '
        '(sources : ANADER, FAO, CIRAD). Les dates exactes peuvent varier selon votre zone et '
        'les conditions climatiques annuelles.',
        textAlign: TextAlign.center,
        style: TextStyle(
            fontSize: 11,
            color: AppColors.outline,
            height: 1.5,
            fontStyle: FontStyle.italic),
      ),
    );
  }
}
