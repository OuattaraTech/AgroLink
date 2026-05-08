import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';

class AideSupportScreen extends StatelessWidget {
  const AideSupportScreen({super.key});

  static const _supportPhone = '+22527202020';
  static const _supportWhatsapp = '22507000000';
  static const _supportEmail = 'support@agrolink.ci';

  Future<void> _open(Uri uri) async {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      // silent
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
        title: const Text('Aide & Support',
            style: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.support_agent_rounded, color: AppColors.primary),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nous sommes là pour vous',
                          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary, fontSize: 15)),
                      SizedBox(height: 4),
                      Text('Notre équipe répond en français et en dioula, du lundi au samedi, de 8h à 19h.',
                          style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant, height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle('NOUS CONTACTER'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _contactTile(Icons.call_rounded, 'Appeler', _supportPhone,
                    () => _open(Uri.parse('tel:$_supportPhone'))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _contactTile(Icons.chat_rounded, 'WhatsApp', '+225 07 00 00 00 00',
                    () => _open(Uri.parse('https://wa.me/$_supportWhatsapp?text=Bonjour%20AgroLink%2C%20j%27ai%20besoin%20d%27aide.'))),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _contactTile(Icons.mail_rounded, 'Email', _supportEmail,
              () => _open(Uri.parse('mailto:$_supportEmail')), fullWidth: true),
          const SizedBox(height: 24),
          _sectionTitle('QUESTIONS FRÉQUENTES'),
          const SizedBox(height: 10),
          _faq('Comment publier une annonce sur le marché ?',
              "Depuis l'écran Marché, touchez le bouton « + ». Prenez jusqu'à 5 photos réelles de votre récolte, renseignez le nom du produit, la catégorie (fruit, légume, céréale, tubercule), le prix au kg, la quantité disponible, la région et le lieu de récolte, puis votre numéro de contact. Vérifiez l'aperçu avant de confirmer la publication."),
          _faq('Comment fonctionne le diagnostic IA des maladies ?',
              "Prenez une photo nette d'une feuille touchée, de préférence à la lumière du jour. L'IA embarquée analyse l'image hors-ligne et propose un diagnostic avec un niveau de confiance. Des recommandations de traitement adaptées à la Côte d'Ivoire vous sont ensuite proposées. Le diagnostic reste indicatif : en cas de doute, contactez un expert."),
          _faq("L'application fonctionne-t-elle sans Internet ?",
              "Oui. Le diagnostic IA fonctionne entièrement hors-ligne. Le marché et les prix sont synchronisés dès que la connexion est rétablie. Activez le « Mode hors-ligne uniquement » dans les paramètres pour limiter la consommation de données."),
          _faq('Comment contacter un acheteur ou un producteur ?',
              "Ouvrez l'annonce qui vous intéresse. Utilisez le bouton « Appeler » pour joindre directement par téléphone le numéro fourni lors de la publication, ou « WhatsApp » pour démarrer une discussion. AgroLink ne prend aucune commission : la négociation et le paiement se font entre vous."),
          _faq('Comment modifier mon numéro ou mon mot de passe ?',
              "Allez dans Profil → Paramètres du compte. Vous y trouverez la modification du nom, du numéro, de l'email et du mot de passe. Un email de confirmation est envoyé à toute modification sensible."),
          _faq('Comment signaler une annonce frauduleuse ?',
              "Ouvrez l'annonce suspecte et contactez-nous par WhatsApp ou email en précisant le nom du produit et du vendeur. Nous examinons chaque signalement sous 48h et supprimons les annonces non conformes à nos conditions d'utilisation."),
          const SizedBox(height: 24),
          _sectionTitle('RESSOURCES'),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
            ),
            child: Column(
              children: [
                ListTile(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.cgu),
                  leading: const Icon(Icons.description_rounded, color: AppColors.primary),
                  title: const Text("Conditions générales d'utilisation",
                      style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.darkText)),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.outline),
                ),
                const Divider(height: 1, color: AppColors.surfaceContainer),
                const ListTile(
                  leading: Icon(Icons.info_outline_rounded, color: AppColors.primary),
                  title: Text("À propos d'AgroLink",
                      style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.darkText)),
                  trailing: Text('v1.0.0',
                      style: TextStyle(color: AppColors.outline, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text('AgroLink CI · Abidjan, Côte d\'Ivoire',
                style: TextStyle(color: AppColors.outline, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) => Text(t,
      style: const TextStyle(
          fontSize: 11, letterSpacing: 1.2, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w800));

  Widget _contactTile(IconData icon, String title, String sub, VoidCallback onTap,
      {bool fullWidth = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkText, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(sub,
                      style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            if (fullWidth) const Icon(Icons.chevron_right_rounded, color: AppColors.outline),
          ],
        ),
      ),
    );
  }

  Widget _faq(String question, String answer) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 2))],
        ),
        child: Theme(
          data: ThemeData(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            iconColor: AppColors.outline,
            collapsedIconColor: AppColors.outline,
            title: Text(question,
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.darkText, fontSize: 14)),
            children: [
              Text(answer,
                  style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13, height: 1.6)),
            ],
          ),
        ),
      );
}
