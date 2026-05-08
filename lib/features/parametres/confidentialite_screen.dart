import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class ConfidentialiteScreen extends StatelessWidget {
  const ConfidentialiteScreen({super.key});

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
        title: const Text('Politique de confidentialité',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        children: const [
          _Header(),
          SizedBox(height: 20),
          _Section(
            titre: '1. Responsable du traitement',
            corps:
                "AgroLink CI est éditée par Yaya Ouattara, dans le cadre d'un projet agricole en Côte d'Ivoire. "
                "Pour toute question relative à vos données : yayaouattara7875@gmail.com.",
          ),
          _Section(
            titre: '2. Données collectées',
            corps:
                "• Données de compte : nom, email, téléphone, rôle (producteur/acheteur).\n"
                "• Localisation approximative : utilisée uniquement pour la météo locale (jamais partagée).\n"
                "• Photos : prises pour le diagnostic IA. Elles sont analysées localement sur l'appareil et "
                "ne sont pas envoyées sur nos serveurs.\n"
                "• Annonces : produits que vous publiez sur la place de marché (visible des autres utilisateurs).",
          ),
          _Section(
            titre: '3. Finalités',
            corps:
                "Les données sont utilisées uniquement pour :\n"
                "• Authentifier votre compte ;\n"
                "• Afficher la météo et les conseils culturaux locaux ;\n"
                "• Permettre la mise en relation entre producteurs et acheteurs ;\n"
                "• Conserver localement votre historique de diagnostics.",
          ),
          _Section(
            titre: '4. Diagnostic IA et photos',
            corps:
                "Le modèle de reconnaissance fonctionne hors ligne, directement sur votre téléphone. "
                "Les photos prises ne quittent pas votre appareil et ne sont accessibles qu'à vous. "
                "Vous pouvez supprimer l'historique à tout moment depuis l'écran Diagnostic.",
          ),
          _Section(
            titre: '5. Partage avec des tiers',
            corps:
                "Aucune donnée n'est revendue. Les seuls services tiers utilisés sont :\n"
                "• Supabase (hébergement du compte et des annonces) ;\n"
                "• Open-Meteo (données météo, localisation envoyée sans identifiant) ;\n"
                "• Google (uniquement si vous choisissez la connexion Google).",
          ),
          _Section(
            titre: '6. Conservation',
            corps:
                "Vos données de compte sont conservées tant que votre compte est actif. "
                "Vous pouvez demander la suppression de votre compte à tout moment via "
                "yayaouattara7875@gmail.com — la suppression est effective sous 30 jours.",
          ),
          _Section(
            titre: '7. Vos droits',
            corps:
                "Conformément à la loi ivoirienne n°2013-450 sur la protection des données personnelles "
                "et au RGPD (UE), vous disposez d'un droit d'accès, de rectification, de suppression, "
                "d'opposition et de portabilité de vos données. Pour exercer ces droits : "
                "yayaouattara7875@gmail.com.",
          ),
          _Section(
            titre: '8. Sécurité',
            corps:
                "Les communications avec nos serveurs sont chiffrées (HTTPS). Les mots de passe sont stockés "
                "sous forme hachée. Malgré ces mesures, aucun système n'est invulnérable — utilisez un mot de "
                "passe unique et fort.",
          ),
          _Section(
            titre: '9. Mineurs',
            corps:
                "L'application n'est pas destinée aux personnes de moins de 16 ans. Si vous pensez qu'un "
                "mineur a créé un compte, contactez-nous pour suppression.",
          ),
          _Section(
            titre: '10. Modifications',
            corps:
                "Cette politique peut évoluer. Toute modification importante vous sera notifiée dans "
                "l'application avant son entrée en vigueur.",
          ),
          SizedBox(height: 24),
          Center(
            child: Text(
              'Dernière mise à jour : avril 2026',
              style: TextStyle(fontSize: 12, color: AppColors.outline),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primaryFixed.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(14),
          border: const Border(left: BorderSide(color: AppColors.primary, width: 4)),
        ),
        child: const Row(
          children: [
            Icon(Icons.shield_outlined, color: AppColors.primary),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "Vos données vous appartiennent. AgroLink ne vend rien, "
                "ne partage rien sans votre consentement, et fonctionne en grande partie hors ligne.",
                style: TextStyle(fontSize: 13, color: AppColors.darkText, height: 1.5),
              ),
            ),
          ],
        ),
      );
}

class _Section extends StatelessWidget {
  final String titre;
  final String corps;
  const _Section({required this.titre, required this.corps});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titre,
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.darkText)),
            const SizedBox(height: 6),
            Text(corps,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.onSurfaceVariant, height: 1.6)),
          ],
        ),
      );
}
