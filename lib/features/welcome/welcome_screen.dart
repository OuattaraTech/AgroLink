import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/settings_service.dart';

// Palette dérivée de la maquette HTML
class _T {
  static const bg = Color(0xFFF8FAF2);
  static const primary = Color(0xFF11511F);
  static const secondaryContainer = Color(0xFFFD6C1A);
  static const onSurface = Color(0xFF191D18);
  static const onSurfaceVariant = Color(0xFF41493F);
  static const outlineVariant = Color(0xFFC0C9BC);
  static const surfaceContainer = Color(0xFFECEFE7);
  static const white = Colors.white;
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  // ============== LOGIQUE — INCHANGÉE ==============
  Future<void> _chooseProducteur(BuildContext context) async {
    HapticFeedback.mediumImpact();
    await SettingsService.setUserMode(UserMode.producteur);
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.connexion);
  }

  Future<void> _chooseAcheteur(BuildContext context) async {
    HapticFeedback.mediumImpact();
    await SettingsService.setUserMode(UserMode.acheteur);
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.marche);
  }

  void _openHelp(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _T.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Besoin d\'aide ?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _T.primary)),
            SizedBox(height: 12),
            Text(
              'Choisissez "Producteur" si vous êtes agriculteur et souhaitez vendre vos produits, '
              'consulter la météo, diagnostiquer vos cultures.\n\n'
              'Choisissez "Acheteur" si vous voulez simplement parcourir le marché et contacter '
              'directement les producteurs, sans inscription.',
              style: TextStyle(fontSize: 14, color: _T.onSurfaceVariant, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  // ============== BUILD ==============
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _T.bg,
      body: Stack(
        children: [
          // ── Formes abstraites de fond (équivalent des blurs HTML)
          Positioned(
            top: -120,
            left: -120,
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _T.primary.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            top: 320,
            right: -160,
            child: Container(
              width: 420,
              height: 420,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _T.secondaryContainer.withValues(alpha: 0.06),
              ),
            ),
          ),
          // ── Contenu défilant
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 80),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  children: [
                    _hero(),
                    const SizedBox(height: 24),
                    _featuresRecap(),
                    const SizedBox(height: 32),
                    _profileSelectionCard(context),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
          // ── FAB d'aide
          Positioned(
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: GestureDetector(
                onTap: () => _openHelp(context),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: _T.secondaryContainer,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.help_outline_rounded, color: _T.white, size: 26),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============== HERO ==============
  Widget _hero() {
    return Column(
      children: [
        // Badge "Innovation Durable"
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _T.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Text(
            'INNOVATION DURABLE',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
              color: _T.primary,
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Titre principal
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Cultiver l\'avenir de la Côte d\'Ivoire par la ',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: _T.onSurface,
                  height: 1.2,
                ),
              ),
              TextSpan(
                text: 'Technologie',
                style: GoogleFonts.newsreader(
                  fontSize: 30,
                  fontWeight: FontWeight.w500,
                  fontStyle: FontStyle.italic,
                  color: _T.primary,
                  height: 1.2,
                ),
              ),
              TextSpan(
                text: '.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: _T.onSurface,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        // Sous-titre
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'AgroLink est une plateforme tout-en-un qui connecte les producteurs aux marchés '
            'nationaux et optimise chaque récolte grâce à l\'IA.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: _T.onSurfaceVariant,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  // ============== FEATURES RECAP — typographique sobre ==============
  Widget _featuresRecap() {
    const labels = ['Diagnostic', 'Marché', 'Météo', 'Prix'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        children: [
          for (int i = 0; i < labels.length; i++) ...[
            Text(
              labels[i].toUpperCase(),
              style: const TextStyle(
                fontSize: 12,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w700,
                color: _T.primary,
              ),
            ),
            if (i < labels.length - 1)
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: _T.outlineVariant,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ],
      ),
    );
  }

  // ============== PROFILE SELECTION CARD ==============
  Widget _profileSelectionCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _T.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.outlineVariant.withValues(alpha: 0.30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Titre + sous-titre
          const Center(
            child: Text(
              'Prêt à commencer ?',
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w600, color: _T.onSurface),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Choisissez votre profil pour une expérience personnalisée.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: _T.onSurfaceVariant, height: 1.5),
            ),
          ),
          const SizedBox(height: 24),

          // Producteur (carte verte pleine)
          _profileButton(
            onTap: () => _chooseProducteur(context),
            backgroundColor: _T.primary,
            iconBgColor: _T.white.withValues(alpha: 0.20),
            iconColor: _T.white,
            icon: Icons.agriculture_rounded,
            title: 'Producteur',
            titleColor: _T.white,
            subtitle:
                'Accès complet aux outils (IA, Météo, Ventes et prix du marché). Connexion requise.',
            subtitleColor: _T.white.withValues(alpha: 0.80),
            arrowColor: _T.white,
          ),
          const SizedBox(height: 12),

          // Acheteur (carte vert clair)
          _profileButton(
            onTap: () => _chooseAcheteur(context),
            backgroundColor: _T.primary.withValues(alpha: 0.10),
            iconBgColor: _T.primary.withValues(alpha: 0.10),
            iconColor: _T.primary,
            icon: Icons.shopping_cart_rounded,
            title: 'Acheteur',
            titleColor: _T.primary,
            subtitle:
                'Accès direct au marché pour vos achats de produits agricoles (sans inscription).',
            subtitleColor: _T.onSurfaceVariant,
            arrowColor: _T.primary.withValues(alpha: 0.40),
          ),

          const SizedBox(height: 24),
          Container(height: 1, color: _T.outlineVariant.withValues(alpha: 0.30)),
          const SizedBox(height: 16),

          // Lien connexion
          Center(
            child: GestureDetector(
              onTap: () => _chooseProducteur(context),
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(fontSize: 14, color: _T.onSurfaceVariant),
                  children: [
                    const TextSpan(text: 'Déjà utilisateur ? '),
                    TextSpan(
                      text: 'Connectez-vous ici',
                      style: TextStyle(
                        color: _T.primary,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                        decorationColor: _T.primary.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Pied : drapeau CI + label
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _T.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Row(
                    children: [
                      Expanded(child: Container(color: const Color(0xFFF77F00))),
                      Expanded(child: Container(color: Colors.white)),
                      Expanded(child: Container(color: const Color(0xFF009E60))),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'AgroLink CI',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w700,
                  color: _T.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _profileButton({
    required VoidCallback onTap,
    required Color backgroundColor,
    required Color iconBgColor,
    required Color iconColor,
    required IconData icon,
    required String title,
    required Color titleColor,
    required String subtitle,
    required Color subtitleColor,
    required Color arrowColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: subtitleColor,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, color: arrowColor),
            ],
          ),
        ),
      ),
    );
  }
}

