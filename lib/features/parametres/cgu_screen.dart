import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class CguScreen extends StatelessWidget {
  const CguScreen({super.key});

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
        title: const Text("Conditions d'utilisation",
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DERNIÈRE MISE À JOUR',
                    style: TextStyle(
                        fontSize: 11, letterSpacing: 1.2, color: AppColors.outline, fontWeight: FontWeight.w800)),
                SizedBox(height: 6),
                Text('24 avril 2026 · Version 1.0',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.darkText)),
                SizedBox(height: 10),
                Text(
                  "Les présentes Conditions Générales d'Utilisation (CGU) régissent l'accès et l'usage de l'application mobile AgroLink CI, éditée en Côte d'Ivoire. En créant un compte, vous reconnaissez les avoir lues et acceptées sans réserve.",
                  style: TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant, height: 1.6),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _article('1. Objet',
              "AgroLink CI est une plateforme mobile destinée aux producteurs, acheteurs et acteurs du secteur agricole ivoirien. Elle met à disposition :",
              bullets: [
                "un marché numérique permettant aux producteurs de publier des annonces de vente de produits agricoles ;",
                "un diagnostic IA des maladies et carences des cultures à partir de photos ;",
                "des informations sur les prix des marchés et le climat local ;",
                "un répertoire d'experts agricoles.",
              ]),
          _article('2. Acceptation et évolution des CGU',
              "L'utilisation d'AgroLink implique l'acceptation pleine et entière des présentes CGU. L'éditeur peut les modifier à tout moment ; la version applicable est celle en vigueur au moment de la connexion. En cas de modification substantielle, un avis vous sera notifié dans l'application."),
          _article('3. Création et sécurité du compte',
              "L'inscription requiert un nom, un numéro de téléphone ivoirien valide, une adresse email et un mot de passe. Vous vous engagez à :",
              bullets: [
                "fournir des informations exactes et à les tenir à jour ;",
                "conserver la confidentialité de vos identifiants ;",
                "signaler sans délai tout usage non autorisé de votre compte à support@agrolink.ci.",
              ],
              trailing:
                  "Un compte est strictement personnel. L'utilisateur est responsable de toutes les actions effectuées depuis son compte."),
          _article('4. Règles du marché numérique',
              "Les annonces publiées sur AgroLink doivent respecter les règles suivantes :",
              bullets: [
                "les photos doivent être réelles, récentes et prises par le producteur lui-même ;",
                "le prix, la quantité, la région et le lieu de récolte doivent être exacts ;",
                "le numéro de contact doit être joignable et correspondre au vendeur ;",
                "les produits illégaux, contrefaits, dangereux ou non conformes à la réglementation ivoirienne sont interdits.",
              ],
              trailing:
                  "AgroLink agit comme un simple intermédiaire technique. La transaction, la livraison et le paiement s'effectuent directement entre le producteur et l'acheteur, sous leur entière responsabilité. Aucune commission n'est prélevée par AgroLink sur les ventes."),
          _article('5. Diagnostic IA — Limites',
              "Le diagnostic automatique des maladies est fourni à titre informatif et indicatif. Il ne remplace pas l'avis d'un agronome ou d'un technicien qualifié. AgroLink ne peut être tenu responsable des pertes agricoles consécutives à une décision prise sur la seule base d'un diagnostic automatique. En cas de doute, consultez un expert via la rubrique dédiée."),
          _article('6. Propriété intellectuelle',
              "L'application, son code, sa charte graphique, ses textes et son modèle IA sont protégés par le droit d'auteur. Toute reproduction, extraction ou rétro-ingénierie non autorisée est interdite. Les photos et textes que vous publiez restent votre propriété ; vous concédez à AgroLink une licence non exclusive, gratuite et mondiale d'affichage aux seules fins de fonctionnement du service."),
          _article('7. Comportements interdits', '',
              bullets: [
                "publier de fausses annonces ou usurper l'identité d'un tiers ;",
                "harceler, insulter ou menacer un autre utilisateur ;",
                "diffuser des contenus discriminatoires, violents ou à caractère sexuel ;",
                "tenter de contourner les mesures de sécurité ou d'extraire massivement les données de la plateforme.",
              ],
              trailing:
                  "Tout manquement peut entraîner la suspension ou la suppression définitive du compte, sans préavis."),
          _article('8. Données personnelles',
              "AgroLink collecte les données strictement nécessaires au fonctionnement du service : identité, contact, annonces, position (si autorisée) et historique de diagnostic. Ces données sont hébergées sur des serveurs sécurisés conformément à la loi ivoirienne n° 2013-450 sur la protection des données à caractère personnel. Vous disposez d'un droit d'accès, de rectification et de suppression à exercer auprès de support@agrolink.ci."),
          _article('9. Responsabilité',
              "AgroLink s'efforce d'assurer la disponibilité du service mais ne peut garantir une disponibilité ininterrompue. L'éditeur décline toute responsabilité en cas de :",
              bullets: [
                "perte de connexion, panne réseau ou force majeure ;",
                "litige commercial entre utilisateurs ;",
                "contenu publié par un tiers.",
              ]),
          _article('10. Résiliation',
              "Vous pouvez supprimer votre compte à tout moment depuis Profil → Paramètres du compte → Supprimer mon compte. La suppression entraîne la désactivation immédiate du compte et la suppression des données dans un délai maximal de 30 jours, sauf obligations légales de conservation."),
          _article('11. Droit applicable et juridiction',
              "Les présentes CGU sont régies par le droit ivoirien. Tout litige relève, à défaut d'accord amiable, des tribunaux compétents d'Abidjan."),
          _article('12. Contact',
              "Éditeur : AgroLink CI — Abidjan, Côte d'Ivoire.\nEmail : support@agrolink.ci · Téléphone : +225 27 20 20 20 20."),
          const SizedBox(height: 18),
          const Center(
            child: Text('© 2026 AgroLink CI — Tous droits réservés',
                style: TextStyle(color: AppColors.outline, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _article(String title, String intro, {List<String>? bullets, String? trailing}) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary, fontSize: 15)),
            if (intro.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(intro,
                  style: const TextStyle(
                      color: AppColors.onSurfaceVariant, fontSize: 13.5, height: 1.6)),
            ],
            if (bullets != null) ...[
              const SizedBox(height: 6),
              for (final b in bullets)
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  ', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900)),
                      Expanded(
                        child: Text(b,
                            style: const TextStyle(
                                color: AppColors.onSurfaceVariant, fontSize: 13.5, height: 1.55)),
                      ),
                    ],
                  ),
                ),
            ],
            if (trailing != null) ...[
              const SizedBox(height: 8),
              Text(trailing,
                  style: const TextStyle(
                      color: AppColors.onSurfaceVariant, fontSize: 13.5, height: 1.6)),
            ],
          ],
        ),
      );
}
