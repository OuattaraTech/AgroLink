import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';

class Expert {
  final String nom;
  final String specialite;
  final String organisation;
  final String ville;
  final String telephone;
  final bool whatsapp;

  const Expert({
    required this.nom,
    required this.specialite,
    required this.organisation,
    required this.ville,
    required this.telephone,
    this.whatsapp = true,
  });
}

class ExpertsScreen extends StatelessWidget {
  const ExpertsScreen({super.key, this.diagnosticLabel});

  final String? diagnosticLabel;

  static const _experts = <Expert>[
    Expert(
      nom: 'ing. ouattara yaya',
      specialite: 'Phytopathologie — Cacao & Café',
      organisation: 'CNRA Divo',
      ville: 'Divo',
      telephone: '+2250707112233',
    ),
    Expert(
      nom: 'Ing. Traoré Moussa',
      specialite: 'Cultures vivrières — Manioc & Igname',
      organisation: 'ANADER — Direction Régionale Lacs',
      ville: 'Yamoussoukro',
      telephone: '+2250102030405',
    ),
    Expert(
      nom: 'Dr. Bamba Fatou',
      specialite: 'Riziculture & gestion de l\'eau',
      organisation: 'AfricaRice Bouaké',
      ville: 'Bouaké',
      telephone: '+2250505061007',
    ),
    Expert(
      nom: 'Ing. Kouassi Jean',
      specialite: 'Bananeraies & plantain',
      organisation: 'CNRA Azaguié',
      ville: 'Azaguié',
      telephone: '+2250708091011',
    ),
    Expert(
      nom: 'Dr. Ouattara Seydou',
      specialite: 'Maïs, sorgho, niébé (nord)',
      organisation: 'CNRA Ferkessédougou',
      ville: 'Ferkessédougou',
      telephone: '+2250112131415',
    ),
    Expert(
      nom: 'Mme. Koné Aïcha',
      specialite: 'Agroécologie & lutte biologique',
      organisation: 'ESA — Yamoussoukro',
      ville: 'Yamoussoukro',
      telephone: '+2250161718192',
      whatsapp: false,
    ),
  ];

  Future<void> _call(BuildContext context, String tel) async {
    final uri = Uri(scheme: 'tel', path: tel);
    if (!await launchUrl(uri)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir l\'application téléphone.')),
        );
      }
    }
  }

  Future<void> _whatsapp(BuildContext context, String tel, String? label) async {
    final phone = tel.replaceAll(RegExp(r'[^0-9]'), '');
    final msg = Uri.encodeComponent(
      label == null
          ? 'Bonjour, je suis producteur AgroLink. Je souhaite votre avis sur un diagnostic.'
          : 'Bonjour, je suis producteur AgroLink. AgroScan a diagnostiqué "$label" sur ma plante. '
              'Pouvez-vous me donner votre avis ?',
    );
    final uri = Uri.parse('https://wa.me/$phone?text=$msg');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('WhatsApp n\'est pas disponible.')),
        );
      }
    }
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
        title: const Text('Consulter un expert',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryFixed.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.support_agent_rounded, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Avis d\'un expert',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, color: AppColors.darkText),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        diagnosticLabel == null
                            ? 'Contactez un phytopathologiste pour confirmer un diagnostic.'
                            : 'Diagnostic suspecté : $diagnosticLabel. Sélectionnez un expert ci-dessous pour confirmation.',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.darkText, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('SPÉCIALISTES DISPONIBLES',
              style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.2,
                  color: AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (final e in _experts) ...[
            _expertCard(context, e),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 10),
          const Center(
            child: Text('RÉSEAU AGROLINK — CNRA / ANADER / ESA',
                style: TextStyle(fontSize: 10, letterSpacing: 1.2, color: AppColors.outline)),
          ),
        ],
      ),
    );
  }

  Widget _expertCard(BuildContext context, Expert e) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surfaceContainer),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primaryFixed.withValues(alpha: 0.35),
                  child: const Icon(Icons.person_rounded, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.nom,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppColors.darkText)),
                      const SizedBox(height: 2),
                      Text(e.specialite,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.apartment_rounded, size: 14, color: AppColors.outline),
                const SizedBox(width: 4),
                Expanded(
                  child: Text('${e.organisation} · ${e.ville}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.onSurfaceVariant)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _call(context, e.telephone),
                    icon: const Icon(Icons.call_rounded, size: 18),
                    label: const Text('Appeler'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(40),
                    ),
                  ),
                ),
                if (e.whatsapp) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _whatsapp(context, e.telephone, diagnosticLabel),
                      icon: const Icon(Icons.chat_rounded, size: 18),
                      label: const Text('WhatsApp'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        minimumSize: const Size.fromHeight(40),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Text(e.telephone,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.outline, fontFamily: 'monospace')),
          ],
        ),
      );
}
