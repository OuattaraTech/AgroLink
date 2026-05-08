import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/settings_service.dart';

class _T {
  static const bg = Color(0xFFF8FAF2);
  static const primary = Color(0xFF11511F);
  static const primaryContainer = Color(0xFF2D6A35);
  static const secondaryContainer = Color(0xFFFD6C1A);
  static const tertiary = Color(0xFF752E45);
  static const onSurface = Color(0xFF191D18);
  static const onSurfaceVariant = Color(0xFF41493F);
  static const outlineVariant = Color(0xFFC0C9BC);
}

class _Slide {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String tag;
  final String title;
  final String highlight;
  final String description;
  final String imageUrl;

  const _Slide({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.tag,
    required this.title,
    required this.highlight,
    required this.description,
    required this.imageUrl,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _index = 0;

  static const _slides = <_Slide>[
    _Slide(
      icon: Icons.psychology_rounded,
      iconBg: Color(0x1F11511F),
      iconColor: _T.primary,
      tag: 'DIAGNOSTIC IA',
      title: 'Identifiez les maladies',
      highlight: 'par photo',
      description:
          'Photographiez une feuille ou un fruit malade et recevez un diagnostic précis '
          'en moins de 3 secondes même sans connexion internet.',
      imageUrl: 'assets/images/onboarding_diagnostic.jpg',
    ),
    _Slide(
      icon: Icons.storefront_rounded,
      iconBg: Color(0x1FFD6C1A),
      iconColor: _T.secondaryContainer,
      tag: 'PLACE DE MARCHÉ',
      title: 'Vendez directement',
      highlight: 'aux acheteurs',
      description:
          'Publiez vos produits en 1 minute, contactez les acheteurs en direct par téléphone '
          'ou WhatsApp. Aucun intermédiaire, aucune commission.',
      imageUrl: 'assets/images/onboarding_marche.jpg',
    ),
    _Slide(
      icon: Icons.cloud_rounded,
      iconBg: Color(0x1F2D6A35),
      iconColor: _T.primaryContainer,
      tag: 'MÉTÉO & CONSEILS',
      title: 'Conseils adaptés',
      highlight: 'à votre village',
      description:
          'Météo précise au kilomètre près et conseils culturaux quotidiens basés sur '
          'votre localisation et la nature de vos cultures.',
      imageUrl: 'assets/images/onboarding_climat.jpg',
    ),
    _Slide(
      icon: Icons.trending_up_rounded,
      iconBg: Color(0x1F752E45),
      iconColor: _T.tertiary,
      tag: 'PRIX DE RÉFÉRENCE',
      title: 'Suivez les cours',
      highlight: 'en temps réel',
      description:
          'Cacao, café, anacarde, vivriers — accédez aux prix officiels du marché ivoirien '
          'et négociez en confiance, sans dépendre des intermédiaires.',
      imageUrl: 'assets/images/onboarding_prix.jpg',
    ),
  ];

  Future<void> _finish() async {
    HapticFeedback.mediumImpact();
    await SettingsService.setOnboardingDone();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.welcome);
  }

  void _next() {
    if (_index == _slides.length - 1) {
      _finish();
    } else {
      HapticFeedback.lightImpact();
      _ctrl.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _slides.length - 1;
    return Scaffold(
      backgroundColor: _T.bg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar : Skip
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_index + 1} / ${_slides.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w700,
                      color: _T.onSurfaceVariant,
                    ),
                  ),
                  TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      foregroundColor: _T.onSurfaceVariant,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                    child: const Text(
                      'Passer',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            // ── Slides
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _SlideView(slide: _slides[i]),
              ),
            ),
            // ── Indicateurs
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? _T.primary : _T.outlineVariant,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
            ),
            // ── Bouton CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _T.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isLast ? 'Commencer' : 'Suivant',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  final _Slide slide;
  const _SlideView({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 16),
          // ── Image illustrative
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                color: _T.outlineVariant.withValues(alpha: 0.20),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    slide.imageUrl.startsWith('assets/')
                        ? Image.asset(
                            slide.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: slide.iconColor.withValues(alpha: 0.15),
                              child: Icon(slide.icon,
                                  size: 100, color: slide.iconColor),
                            ),
                          )
                        : Image.network(
                            slide.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: slide.iconColor.withValues(alpha: 0.15),
                              child: Icon(slide.icon,
                                  size: 100, color: slide.iconColor),
                            ),
                          ),
                    // Gradient pour faire ressortir le badge en bas
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.center,
                          colors: [
                            Colors.black.withValues(alpha: 0.30),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    // Pastille icône en haut à gauche
                    Positioned(
                      top: 16,
                      left: 16,
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.10),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(slide.icon, color: slide.iconColor, size: 28),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          // ── Tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: slide.iconBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              slide.tag,
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
                color: slide.iconColor,
              ),
            ),
          ),
          const SizedBox(height: 14),
          // ── Titre + highlight (italique Newsreader)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${slide.title}\n',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: _T.onSurface,
                    height: 1.25,
                  ),
                ),
                TextSpan(
                  text: slide.highlight,
                  style: GoogleFonts.newsreader(
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                    fontStyle: FontStyle.italic,
                    color: _T.primary,
                    height: 1.25,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          // ── Description
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                slide.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: _T.onSurfaceVariant,
                  height: 1.55,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
