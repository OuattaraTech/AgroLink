import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/bottom_nav.dart';
import '../../core/widgets/help_contents.dart';
import '../../core/widgets/help_sheet.dart';
import 'services/diagnostic_history_service.dart';
import 'services/diagnostic_service.dart';
import 'services/disease_info.dart';
import 'traitement_screen.dart' show TraitementArgs;

class DiagnosticScreen extends StatefulWidget {
  const DiagnosticScreen({super.key});

  @override
  State<DiagnosticScreen> createState() => _DiagnosticScreenState();
}

class _DiagnosticScreenState extends State<DiagnosticScreen> {
  final _picker = ImagePicker();
  final _service = DiagnosticService();
  File? _image;
  DiagnosticResult? _result;
  DiseaseInfo? _info;
  bool _loading = false;
  List<DiagnosticEntry> _history = const [];

  @override
  void initState() {
    super.initState();
    _initAll();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      HelpSheet.showIfFirstTime(
        context,
        screenKey: HelpContents.diagnosticKey,
        title: HelpContents.diagnosticTitle,
        subtitle: HelpContents.diagnosticSubtitle,
        steps: HelpContents.diagnosticSteps,
      );
    });
  }

  Future<void> _initAll() async {
    await _service.init();
    final h = await DiagnosticHistoryService.load();
    if (!mounted) return;
    setState(() => _history = h);
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource src) async {
    HapticFeedback.lightImpact();
    final img = await _picker.pickImage(source: src, imageQuality: 90);
    if (img == null) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _image = File(img.path);
      _loading = true;
      _result = null;
      _info = null;
    });
    final res = await _service.predict(File(img.path));
    if (!mounted) return;
    if (res == null) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Modèle indisponible. Veuillez réessayer plus tard.')),
      );
      return;
    }
    final info = DiseaseCatalog.lookup(res.label);
    // Diagnostic terminé : haptique différencié selon état
    final isHealthy = info.nom.toLowerCase().contains('sain') ||
        info.nom.toLowerCase().contains('healthy');
    if (isHealthy) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.heavyImpact();
    }
    await DiagnosticHistoryService.add(DiagnosticEntry(
      label: info.nom,
      confidence: res.confidence,
      imagePath: img.path,
      date: DateTime.now(),
    ));
    final updatedHistory = await DiagnosticHistoryService.load();
    if (!mounted) return;
    setState(() {
      _result = res;
      _info = info;
      _loading = false;
      _history = updatedHistory;
    });
  }

  void _openTraitement() {
    if (_info == null) return;
    Navigator.pushNamed(
      context,
      AppRoutes.traitement,
      arguments: TraitementArgs(info: _info!, confidence: _result?.confidence),
    );
  }

  void _openExperts() {
    Navigator.pushNamed(
      context,
      AppRoutes.experts,
      arguments: _info?.nom,
    );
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
        title: const Text('Diagnostic IA',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
        actions: [
          HelpButton(
            screenKey: HelpContents.diagnosticKey,
            title: HelpContents.diagnosticTitle,
            subtitle: HelpContents.diagnosticSubtitle,
            steps: HelpContents.diagnosticSteps,
          ),
          _modelBadge(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          _sectionTitle('NOUVELLE ANALYSE'),
          const SizedBox(height: 10),
          _pickerCard(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_rounded),
                  label: const Text('Camera'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Galerie'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    side: const BorderSide(color: AppColors.primary),
                    foregroundColor: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_loading) _loadingCard(),
          if (_result != null && _info != null) _resultCard(_info!, _result!),
          if (_result == null && !_loading) _emptyResultCard(),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionTitle('HISTORIQUE'),
              if (_history.isNotEmpty)
                TextButton.icon(
                  onPressed: () => Navigator.pushNamed(
                      context, AppRoutes.diagnosticHistorique),
                  icon: const Icon(Icons.tune_rounded,
                      size: 16, color: AppColors.primary),
                  label: const Text('Voir tout',
                      style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _historyCard(),
        ],
      ),
      bottomNavigationBar: const AgroBottomNav(currentIndex: 2),
    );
  }

  Widget _modelBadge() {
    final ready = _service.isReady;
    final color = ready ? AppColors.primary : AppColors.error;
    final text = ready ? 'HORS-LIGNE' : 'MODÈLE KO';
    return Container(
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(text,
              style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8)),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) => Text(t,
      style: const TextStyle(
          fontSize: 12,
          letterSpacing: 1.2,
          color: AppColors.onSurfaceVariant,
          fontWeight: FontWeight.w700));

  Widget _pickerCard() => Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.25), width: 2),
        ),
        child: _image != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(_image!,
                    fit: BoxFit.cover, width: double.infinity),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.photo_camera_rounded,
                      size: 48, color: AppColors.primary),
                  SizedBox(height: 10),
                  Text('Prends une photo de la feuille',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkText)),
                  SizedBox(height: 4),
                  Text('Fonctionne sans connexion internet',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.onSurfaceVariant)),
                ],
              ),
      );

  Widget _loadingCard() => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))
            ]),
        child: Row(
          children: const [
            SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: AppColors.primary)),
            SizedBox(width: 16),
            Expanded(child: Text("Analyse de l'image en cours...")),
          ],
        ),
      );

  Widget _emptyResultCard() => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surfaceContainer),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.onSurfaceVariant),
                SizedBox(width: 10),
                Text('Aucune analyse pour le moment',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText,
                        fontSize: 15)),
              ],
            ),
            SizedBox(height: 6),
            Text(
              'Prenez une photo d\'une feuille atteinte pour obtenir un diagnostic instantané, '
              'disponible hors ligne.',
              style: TextStyle(
                  fontSize: 13, color: AppColors.onSurfaceVariant, height: 1.5),
            ),
            SizedBox(height: 8),
            Text(
              'Cultures qui seront prises en charge par le modèle : manioc, maïs, tomate, piment '
              '(datasets PlantVillage et iCassava).',
              style: TextStyle(
                  fontSize: 12, color: AppColors.outline, height: 1.5, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      );

  Widget _resultCard(DiseaseInfo info, DiagnosticResult r) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: info.severiteColor, width: 4)),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(info.nom,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkText)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _tag(info.severiteLabel, info.severiteColor),
                        _tag(info.type, AppColors.secondary),
                        if (info.traitement.isNotEmpty)
                          _tag('Traitement possible', AppColors.primary),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text('${(r.confidence * 100).toStringAsFixed(0)}% Confiance',
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(info.description,
              style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 14,
                  height: 1.5)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _openTraitement,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(44)),
                  child: const Text('Voir traitement'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openExperts,
                  icon: const Icon(Icons.support_agent_rounded, size: 18),
                  label: const Text('Avis expert', maxLines: 1, overflow: TextOverflow.ellipsis),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      minimumSize: const Size.fromHeight(44)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(String t, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(t,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700, color: color)),
      );

  Widget _historyCard() {
    if (_history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surfaceContainer),
        ),
        child: const Row(
          children: [
            Icon(Icons.history_rounded, color: AppColors.outline),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Aucun diagnostic enregistré. Votre historique local apparaîtra ici.',
                style: TextStyle(
                    fontSize: 13, color: AppColors.onSurfaceVariant, height: 1.4),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < _history.length; i++) ...[
            _historyTile(_history[i]),
            if (i < _history.length - 1)
              const Divider(height: 1, color: AppColors.surfaceContainer),
          ],
        ],
      ),
    );
  }

  Widget _historyTile(DiagnosticEntry e) {
    final info = DiseaseCatalog.lookup(e.label);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.traitement,
        arguments: TraitementArgs(info: info, confidence: e.confidence),
      ),
      leading: Container(
        width: 48,
        height: 48,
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
      title: Text(e.label,
          style: const TextStyle(
              fontWeight: FontWeight.w700, color: AppColors.darkText)),
      subtitle: Text('${(e.confidence * 100).toStringAsFixed(0)}% Confiance',
          style: const TextStyle(
              fontSize: 11,
              color: AppColors.onSurfaceVariant,
              fontWeight: FontWeight.w600)),
      trailing: Text(_formatDate(e.date),
          style: const TextStyle(
              fontSize: 11,
              color: AppColors.onSurfaceVariant,
              fontWeight: FontWeight.w600)),
    );
  }

  String _formatDate(DateTime d) {
    const mois = [
      'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin',
      'Juil', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc',
    ];
    return '${d.day.toString().padLeft(2, '0')} ${mois[d.month - 1]}.';
  }

}
