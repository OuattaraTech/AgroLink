import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/calendrier_cultural_service.dart';
import '../../core/services/mes_cultures_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/skeleton.dart';

class MesCulturesScreen extends StatefulWidget {
  const MesCulturesScreen({super.key});

  @override
  State<MesCulturesScreen> createState() => _MesCulturesScreenState();
}

class _MesCulturesScreenState extends State<MesCulturesScreen> {
  Set<String> _selected = {};
  bool _loading = true;
  bool _saving = false;

  // Cultures regroupées par catégorie agronomique — couverture complète CI
  final Map<String, List<String>> _grouped = const {
    'CULTURES DE RENTE': [
      'Cacao', 'Café', 'Hévéa', 'Palmier à huile', 'Anacarde', 'Coton',
    ],
    'TUBERCULES & CÉRÉALES': [
      'Manioc', 'Igname', 'Patate douce', 'Taro', 'Macabo',
      'Riz', 'Maïs', 'Mil', 'Sorgho', 'Fonio',
    ],
    'LÉGUMINEUSES': [
      'Niébé', 'Arachide', 'Soja', 'Voandzou', 'Haricot vert',
    ],
    'BANANIERS & PLANTAINS': [
      'Banane plantain', 'Banane douce',
    ],
    'CULTURES MARAÎCHÈRES': [
      'Tomate', 'Gombo', 'Piment', 'Aubergine', 'Aubergine africaine',
      'Concombre', 'Pastèque', 'Laitue', 'Chou', 'Carotte',
      'Oignon', 'Poivron', 'Persil', 'Basilic', 'Bissap',
      'Brèdes', 'Céleri', 'Coriandre', 'Courgette', 'Épinard',
    ],
    'FRUITIERS': [
      'Mangue', 'Orange', 'Ananas', 'Papaye', 'Avocat',
      'Goyave', 'Citron', 'Coco', 'Corossol',
    ],
    'ÉPICES & AROMATIQUES': [
      'Gingembre', 'Curcuma', 'Menthe', 'Citronnelle',
    ],
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await MesCulturesService.asSet();
    if (!mounted) return;
    setState(() {
      _selected = s;
      _loading = false;
    });
  }

  Future<void> _toggle(String culture) async {
    HapticFeedback.lightImpact();
    setState(() {
      if (_selected.contains(culture)) {
        _selected.remove(culture);
      } else {
        _selected.add(culture);
      }
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    HapticFeedback.mediumImpact();
    final list = _selected.toList()..sort();
    await MesCulturesService.save(list);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(list.isEmpty
            ? 'Sélection vide — vous verrez tous les conseils.'
            : '${list.length} culture${list.length > 1 ? 's' : ''} enregistrée${list.length > 1 ? 's' : ''} ✓'),
      ),
    );
    Navigator.pop(context, true);
  }

  Future<void> _clearAll() async {
    HapticFeedback.lightImpact();
    setState(() => _selected.clear());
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
        title: const Text('Mes cultures',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
        actions: [
          if (_selected.isNotEmpty)
            TextButton(
              onPressed: _clearAll,
              child: const Text('Effacer',
                  style: TextStyle(
                      color: AppColors.error, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      body: _loading ? _skeleton() : _content(),
      bottomNavigationBar: _loading ? null : _saveBar(),
    );
  }

  Widget _content() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        _explainer(),
        const SizedBox(height: 20),
        for (final entry in _grouped.entries) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(entry.key,
                style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurfaceVariant)),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: entry.value.map(_chip).toList(),
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }

  Widget _chip(String culture) {
    final selected = _selected.contains(culture);
    return InkWell(
      onTap: () => _toggle(culture),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? Icons.check_circle_rounded : Icons.eco_rounded,
              size: 16,
              color: selected ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(culture,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : AppColors.darkText)),
          ],
        ),
      ),
    );
  }

  Widget _explainer() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.20)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              color: AppColors.primary, size: 18),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Sélectionnez les cultures que vous pratiquez. Vos conseils, alertes et calendrier seront personnalisés en conséquence.',
              style: TextStyle(
                  fontSize: 13, color: AppColors.darkText, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _saveBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.surfaceContainer)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Text(
                _selected.isEmpty
                    ? 'Aucune culture sélectionnée'
                    : '${_selected.length} sélectionnée${_selected.length > 1 ? 's' : ''}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _selected.isEmpty
                      ? AppColors.outline
                      : AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.check_rounded, size: 18),
              label: const Text('Enregistrer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(140, 48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _skeleton() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Skeleton.box(height: 70, radius: 14),
        const SizedBox(height: 24),
        for (int i = 0; i < 3; i++) ...[
          Skeleton.line(width: 160, height: 10),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
                4, (_) => Skeleton.line(width: 90, height: 36, radius: 999)),
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }

  // Garde la dépendance au service pour s'assurer du parallélisme avec le calendrier
  // (au cas où on ajouterait des cultures dynamiquement plus tard).
  // ignore: unused_element
  Future<void> _refreshCalendrier() async {
    // Pas de re-rendu nécessaire — la sélection est appliquée à la sauvegarde.
    // Référence symbolique pour conserver l'import potentiel.
    final _ = CalendrierCulturalService.cultures;
    return;
  }
}
