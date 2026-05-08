import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/speak_button.dart';
import 'services/disease_info.dart';

class TraitementArgs {
  final DiseaseInfo info;
  final double? confidence;
  const TraitementArgs({required this.info, this.confidence});
}

class TraitementScreen extends StatefulWidget {
  const TraitementScreen({super.key, required this.info, this.confidence});

  final DiseaseInfo info;
  final double? confidence;

  @override
  State<TraitementScreen> createState() => _TraitementScreenState();
}

class _TraitementScreenState extends State<TraitementScreen> {
  final _shareKey = GlobalKey();
  bool _sharing = false;

  DiseaseInfo get info => widget.info;
  double? get confidence => widget.confidence;

  /// Texte préparé pour la lecture vocale (TTS) — phrases pleines, sans listes,
  /// pour une diction naturelle.
  String _buildSpeakText() {
    final lines = <String>[
      'Diagnostic : ${info.nom}.',
      'Niveau de gravité : ${info.severiteLabel}.',
      if (confidence != null)
        'Indice de confiance : ${(confidence! * 100).round()} pour cent.',
      info.description,
    ];
    if (info.symptomes.isNotEmpty) {
      lines.add('Symptômes principaux : ${info.symptomes.join(", ")}.');
    }
    if (info.traitement.isNotEmpty) {
      lines.add('Traitements recommandés : ${info.traitement.join(". ")}.');
    }
    if (info.prevention.isNotEmpty) {
      lines.add('Prévention : ${info.prevention.join(". ")}.');
    }
    return lines.join(' ');
  }

  String _buildShareText() {
    final lines = <String>[
      '🌱 *AgroLink — Diagnostic*',
      '',
      'Maladie identifiée : *${info.nom}*',
      'Sévérité : ${info.severiteLabel}',
      if (confidence != null)
        'Confiance : ${(confidence! * 100).toStringAsFixed(0)} %',
      '',
      'ℹ️  ${info.description}',
    ];
    if (info.symptomes.isNotEmpty) {
      lines.add('');
      lines.add('👀 *Symptômes :*');
      for (final s in info.symptomes) {
        lines.add('• $s');
      }
    }
    if (info.traitement.isNotEmpty) {
      lines.add('');
      lines.add('💊 *Traitement recommandé :*');
      for (final s in info.traitement) {
        lines.add('• $s');
      }
    }
    if (info.prevention.isNotEmpty) {
      lines.add('');
      lines.add('🛡️  *Prévention :*');
      for (final s in info.prevention) {
        lines.add('• $s');
      }
    }
    lines.add('');
    lines.add('— Diagnostic généré par AgroLink CI');
    return lines.join('\n');
  }

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    HapticFeedback.lightImpact();
    try {
      // 1) Capture du widget en image PNG
      final boundary = _shareKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) {
        throw Exception('Impossible de capturer le résultat.');
      }
      final image = await boundary.toImage(pixelRatio: 2.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) {
        throw Exception('Conversion PNG échouée.');
      }
      final pngBytes = bytes.buffer.asUint8List();

      // 2) Sauvegarde temporaire
      final tmpDir = await getTemporaryDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;
      final file = File('${tmpDir.path}/agrolink_diagnostic_$ts.png');
      await file.writeAsBytes(pngBytes);

      // 3) Partage natif (WhatsApp, SMS, mail, etc.)
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: _buildShareText(),
        subject: 'Diagnostic AgroLink — ${info.nom}',
      );
      HapticFeedback.mediumImpact();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Partage impossible : $e')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _shareWhatsAppDirect() async {
    // Variante : envoie uniquement le texte via WhatsApp en 1 clic.
    // Utilise share_plus pour la cohérence cross-plateforme.
    HapticFeedback.lightImpact();
    await Share.share(_buildShareText(),
        subject: 'Diagnostic AgroLink — ${info.nom}');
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
        title: const Text('Fiche de traitement',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SpeakButton(
              text: _buildSpeakText(),
              size: 36,
              tooltip: 'Écouter le diagnostic à voix haute',
            ),
          ),
          IconButton(
            tooltip: 'Partager le texte',
            icon: const Icon(Icons.send_rounded, color: AppColors.primary),
            onPressed: _sharing ? null : _shareWhatsAppDirect,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              // ── Zone capturable pour partage image
              RepaintBoundary(
                key: _shareKey,
                child: _ShareableContent(info: info, confidence: confidence),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.experts,
                  arguments: info.nom,
                ),
                icon: const Icon(Icons.support_agent_rounded),
                label: const Text('Consulter l\'avis d\'un expert'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Les recommandations ci-dessus sont indicatives. Validez avec un expert '
                'avant tout traitement chimique.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AppColors.outline, height: 1.5),
              ),
            ],
          ),
          // ── Bouton Partager flottant en bas
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: SafeArea(
              top: false,
              child: ElevatedButton.icon(
                onPressed: _sharing ? null : _share,
                icon: _sharing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.4, color: Colors.white),
                      )
                    : const Icon(Icons.share_rounded),
                label: Text(_sharing
                    ? 'Préparation…'
                    : 'Partager le diagnostic'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentOrange,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  textStyle:
                      const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Contenu rendu en image (partage)
class _ShareableContent extends StatelessWidget {
  final DiseaseInfo info;
  final double? confidence;
  const _ShareableContent({required this.info, this.confidence});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Fond blanc explicite : RepaintBoundary doit avoir un fond opaque
      // sinon la capture inclut la transparence.
      decoration: const BoxDecoration(color: AppColors.background),
      padding: const EdgeInsets.all(2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border(left: BorderSide(color: info.severiteColor, width: 4)),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.eco_rounded, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'AgroLink CI',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          letterSpacing: 0.4),
                    ),
                    const Spacer(),
                    Text(
                      _today(),
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.outline, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(info.nom,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _chip(info.severiteLabel, info.severiteColor),
                    _chip(info.type, AppColors.secondary),
                    if (confidence != null)
                      _chip('${(confidence! * 100).toStringAsFixed(0)} % confiance',
                          AppColors.primary),
                  ],
                ),
                const SizedBox(height: 12),
                Text(info.description,
                    style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.onSurfaceVariant,
                        height: 1.5)),
              ],
            ),
          ),
          if (info.symptomes.isNotEmpty) ...[
            const SizedBox(height: 20),
            _section('SYMPTÔMES', Icons.visibility_rounded, info.symptomes),
          ],
          if (info.traitement.isNotEmpty) ...[
            const SizedBox(height: 20),
            _section('TRAITEMENT', Icons.medical_services_rounded, info.traitement,
                color: AppColors.accentOrange),
          ],
          if (info.prevention.isNotEmpty) ...[
            const SizedBox(height: 20),
            _section('PRÉVENTION', Icons.shield_rounded, info.prevention,
                color: AppColors.primary),
          ],
        ],
      ),
    );
  }

  String _today() {
    final d = DateTime.now();
    const mois = [
      'jan', 'fév', 'mar', 'avr', 'mai', 'juin',
      'juil', 'août', 'sep', 'oct', 'nov', 'déc'
    ];
    return '${d.day} ${mois[d.month - 1]}. ${d.year}';
  }

  Widget _chip(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700, color: color)),
      );

  Widget _section(String title, IconData icon, List<String> items,
          {Color color = AppColors.darkText}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Text(title,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: color)),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.surfaceContainer),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 6, right: 10),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Expanded(
                        child: Text(items[i],
                            style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.darkText,
                                height: 1.5)),
                      ),
                    ],
                  ),
                  if (i < items.length - 1) const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
      );
}
