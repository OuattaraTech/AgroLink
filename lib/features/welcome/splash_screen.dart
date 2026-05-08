import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _scaleCtrl;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _scale = CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeOutBack);
    _fade = CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeIn);

    _scaleCtrl.forward();
    _boot();
  }

  Future<void> _boot() async {
    await Future.delayed(const Duration(milliseconds: 2400));
    if (!mounted) return;
    final onboardingDone = await SettingsService.isOnboardingDone();
    if (!mounted) return;
    final mode = await SettingsService.getUserMode();
    if (!mounted) return;

    if (!onboardingDone && mode == UserMode.none) {
      Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
      return;
    }

    if (mode == UserMode.producteur && AuthService.isLoggedIn) {
      Navigator.pushReplacementNamed(context, AppRoutes.accueil);
    } else if (mode == UserMode.acheteur) {
      Navigator.pushReplacementNamed(context, AppRoutes.marche);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.welcome);
    }
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: Tween<double>(begin: 0.6, end: 1).animate(_scale),
              child: FadeTransition(
                opacity: _fade,
                child: AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (_, child) {
                    final t = 0.92 + (_pulseCtrl.value * 0.08);
                    return Transform.scale(scale: t, child: child);
                  },
                  child: _LogoPlaceholder(),
                ),
              ),
            ),
            const SizedBox(height: 28),
            FadeTransition(
              opacity: _fade,
              child: const Text(
                'AgroLink',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 10),
            FadeTransition(
              opacity: _fade,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Liens entre producteurs et opportunités',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 48),
            const SizedBox(
              height: 28,
              width: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: AppColors.primaryFixed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 220,
      child: Image.asset(
        'assets/images/logo.png',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.eco_rounded,
          size: 140,
          color: Colors.white,
        ),
      ),
    );
  }
}
