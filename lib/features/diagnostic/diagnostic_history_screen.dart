import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/skeleton.dart';
import 'services/diagnostic_history_service.dart';
import 'services/disease_info.dart';
import 'traitement_screen.dart' show TraitementArgs;

enum _Filter { tous, sains, malades, surveiller }
enum _Sort { dateDesc, dateAsc, severiteDesc }

class DiagnosticHistoryScreen extends StatefulWidget {
  const DiagnosticHistoryScreen({super.key});

  @override
  State<DiagnosticHistoryScreen> createState() => _DiagnosticHistoryScreenState();
}

class _DiagnosticHistoryScreenState extends State<DiagnosticHistoryScreen> {
  final _searchCtrl = TextEditingController();
  List<DiagnosticEntry> _all = const [];
  bool _loading = true;
  _Filter _filter = _Filter.tous;
  _Sort _sort = _Sort.dateDesc;

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final h = await DiagnosticHistoryService.load();
    if (!mounted) return;
    setState(() {
      _all = h;
      _loading = false;
    });
  }

  Severity _severityOf(DiagnosticEntry e) =>
      DiseaseCatalog.lookup(e.label).severite;

  bool _matchFilter(DiagnosticEntry e) {
    final s = _severityOf(e);
    switch (_filter) {
      case _Filter.tous:
        return true;
      case _Filter.sains:
        return s == Severity.sain;
      case _Filter.malades:
        return s == Severity.severe || s == Severity.modere;
      case _Filter.surveiller:
        return s == Severity.leger;
    }
  }

  bool _matchSearch(DiagnosticEntry e) {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return true;
    return e.label.toLowerCase().contains(q);
  }

  int _severityRank(Severity s) => switch (s) {
        Severity.severe => 3,
        Severity.modere => 2,
        Severity.leger => 1,
        Severity.sain => 0,
      };

  List<DiagnosticEntry> get _filtered {
    final list = _all.where((e) => _matchFilter(e) && _matchSearch(e)).toList();
    switch (_sort) {
      case _Sort.dateDesc:
        list.sort((a, b) => b.date.compareTo(a.date));
        break;
      case _Sort.dateAsc:
        list.sort((a, b) => a.date.compareTo(b.date));
        break;
      case _Sort.severiteDesc:
        list.sort((a, b) =>
            _severityRank(_severityOf(b)).compareTo(_severityRank(_severityOf(a))));
        break;
    }
    return list;
  }

  Future<void> _confirmDelete(DiagnosticEntry e) async {
    HapticFeedback.lightImpact();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce diagnostic ?'),
        content: Text(
            '« ${e.label} » sera retiré de votre historique. Cette action est irréversible.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await DiagnosticHistoryService.removeEntry(e);
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      _load();
    }
  }

  Future<void> _confirmClearAll() async {
    HapticFeedback.lightImpact();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tout effacer ?'),
        content: const Text(
            'Tout votre historique de diagnostics sera supprimé définitivement.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Tout effacer'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await DiagnosticHistoryService.clear();
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Historique des diagnostics',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
        actions: [
          PopupMenuButton<_Sort>(
            tooltip: 'Trier',
            icon: const Icon(Icons.sort_rounded, color: AppColors.darkText),
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => [
              const PopupMenuItem(value: _Sort.dateDesc, child: Text('Plus récent d\'abord')),
              const PopupMenuItem(value: _Sort.dateAsc, child: Text('Plus ancien d\'abord')),
              const PopupMenuItem(
                  value: _Sort.severiteDesc,
                  child: Text('Gravité décroissante')),
            ],
          ),
          if (_all.isNotEmpty)
            IconButton(
              tooltip: 'Tout effacer',
              icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.error),
              onPressed: _confirmClearAll,
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primary,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _searchBar(),
            const SizedBox(height: 12),
            _filterChips(),
            const SizedBox(height: 16),
            if (_loading) ...[
              for (int i = 0; i < 3; i++) ...[
                _itemSkeleton(),
                const SizedBox(height: 12),
              ],
            ] else if (list.isEmpty)
              _emptyView()
            else ...[
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  '${list.length} diagnostic${list.length > 1 ? 's' : ''}',
                  style: const TextStyle(
                      fontSize: 11,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurfaceVariant),
                ),
              ),
              for (final e in list) ...[
                _historyTile(e),
                const SizedBox(height: 10),
              ],
            ],
          ],
        ),
      ),
    );
  }

  // ============== UI parts ==============
  Widget _searchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: AppColors.outline),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                hintText: 'Rechercher une culture ou maladie...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          if (_searchCtrl.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: () => _searchCtrl.clear(),
            ),
        ],
      ),
    );
  }

  Widget _filterChips() {
    Widget chip(_Filter f, String label, IconData icon, Color color) {
      final selected = _filter == f;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _filter = f);
          },
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? color : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: selected ? color : AppColors.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: selected ? Colors.white : color),
                const SizedBox(width: 6),
                Text(label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppColors.darkText,
                    )),
              ],
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          chip(_Filter.tous, 'Tous', Icons.all_inbox_rounded, AppColors.primary),
          chip(_Filter.sains, 'Sains', Icons.verified_rounded,
              const Color(0xFF15803D)),
          chip(_Filter.malades, 'Malades', Icons.warning_rounded,
              AppColors.error),
          chip(_Filter.surveiller, 'À surveiller',
              Icons.remove_red_eye_rounded, AppColors.accentOrange),
        ],
      ),
    );
  }

  Widget _itemSkeleton() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Skeleton.box(width: 56, height: 56, radius: 10),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Skeleton.line(width: 160, height: 14),
                const SizedBox(height: 6),
                Skeleton.line(width: 110, height: 12),
                const SizedBox(height: 6),
                Skeleton.line(width: 80, height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyView() {
    final hasQuery = _searchCtrl.text.trim().isNotEmpty;
    final hasFilter = _filter != _Filter.tous;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(
            hasQuery || hasFilter
                ? Icons.search_off_rounded
                : Icons.psychology_outlined,
            size: 64,
            color: AppColors.outline,
          ),
          const SizedBox(height: 12),
          Text(
            hasQuery || hasFilter
                ? 'Aucun résultat'
                : 'Aucun diagnostic enregistré',
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              hasQuery || hasFilter
                  ? 'Essayez de modifier vos filtres ou votre recherche.'
                  : 'Lancez votre premier diagnostic depuis l\'écran Diagnostic.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyTile(DiagnosticEntry e) {
    final info = DiseaseCatalog.lookup(e.label);
    final color = info.severiteColor;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.pushNamed(
            context,
            AppRoutes.traitement,
            arguments: TraitementArgs(info: info, confidence: e.confidence),
          );
        },
        onLongPress: () => _confirmDelete(e),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border(left: BorderSide(color: color, width: 4)),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: e.imagePath != null && File(e.imagePath!).existsSync()
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(File(e.imagePath!), fit: BoxFit.cover),
                      )
                    : const Icon(Icons.eco_rounded, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkText)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(info.severiteLabel,
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: color)),
                        ),
                        const SizedBox(width: 6),
                        Text('${(e.confidence * 100).round()} %',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.onSurfaceVariant,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(_formatDate(e.date),
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.outline)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_vert_rounded,
                    color: AppColors.outline, size: 20),
                onPressed: () => _showActions(e),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showActions(DiagnosticEntry e) {
    final info = DiseaseCatalog.lookup(e.label);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.visibility_rounded,
                  color: AppColors.primary),
              title: const Text('Voir la fiche complète'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(
                  context,
                  AppRoutes.traitement,
                  arguments:
                      TraitementArgs(info: info, confidence: e.confidence),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.error),
              title: const Text('Supprimer',
                  style: TextStyle(color: AppColors.error)),
              onTap: () {
                Navigator.pop(ctx);
                _confirmDelete(e);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dDay = DateTime(d.year, d.month, d.day);
    final diff = today.difference(dDay).inDays;
    if (diff == 0) return "Aujourd'hui à ${DateFormat('HH:mm').format(d)}";
    if (diff == 1) return 'Hier à ${DateFormat('HH:mm').format(d)}';
    return DateFormat("d MMM yyyy 'à' HH:mm", 'fr').format(d);
  }
}
