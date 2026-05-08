import 'package:flutter/material.dart';
import '../../features/auth/connexion_screen.dart';
import '../../features/auth/inscription_screen.dart';
import '../../features/home/accueil_screen.dart';
import '../../features/diagnostic/diagnostic_history_screen.dart';
import '../../features/diagnostic/diagnostic_screen.dart';
import '../../features/diagnostic/experts_screen.dart';
import '../../features/diagnostic/traitement_screen.dart' show TraitementScreen, TraitementArgs;
import '../../features/diagnostic/services/disease_info.dart';
import '../../features/prix/prix_screen.dart';
import '../../features/prix/signaler_prix_screen.dart';
import '../../features/climat/climat_screen.dart';
import '../../features/marche/favoris_screen.dart';
import '../../features/marche/marche_screen.dart';
import '../../features/marche/detail_produit_screen.dart';
import '../../features/marche/photo_gallery_screen.dart';
import '../../features/marche/producteur_profil_screen.dart';
import '../../features/marche/publier_produit_screen.dart';
import '../../features/marche/apercu_annonce_screen.dart';
import '../../features/profil/mes_cultures_screen.dart';
import '../../features/profil/profil_screen.dart';
import '../../features/parametres/parametres_screen.dart';
import '../../features/parametres/aide_support_screen.dart';
import '../../features/parametres/cgu_screen.dart';
import '../../features/parametres/confidentialite_screen.dart';
import '../../features/parametres/compte_screen.dart';
import '../../features/parametres/notifications_screen.dart';
import '../../features/calendrier/calendrier_screen.dart';
import '../../features/welcome/onboarding_screen.dart';
import '../../features/welcome/splash_screen.dart';
import '../../features/welcome/welcome_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const connexion = '/connexion';
  static const inscription = '/inscription';
  static const accueil = '/accueil';
  static const diagnostic = '/diagnostic';
  static const diagnosticHistorique = '/diagnostic/historique';
  static const experts = '/diagnostic/experts';
  static const traitement = '/diagnostic/traitement';
  static const prix = '/prix';
  static const signalerPrix = '/prix/signaler';
  static const climat = '/climat';
  static const calendrier = '/calendrier';
  static const marche = '/marche';
  static const detailProduit = '/marche/detail';
  static const producteurProfil = '/marche/producteur';
  static const favoris = '/marche/favoris';
  static const photoGallery = '/marche/photo-gallery';
  static const publierProduit = '/marche/publier';
  static const apercuAnnonce = '/marche/apercu';
  static const profil = '/profil';
  static const mesCultures = '/profil/mes-cultures';
  static const parametres = '/parametres';
  static const aideSupport = '/parametres/aide';
  static const cgu = '/parametres/cgu';
  static const confidentialite = '/parametres/confidentialite';
  static const compte = '/parametres/compte';
  static const notifications = '/parametres/notifications';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashScreen(),
        onboarding: (_) => const OnboardingScreen(),
        welcome: (_) => const WelcomeScreen(),
        connexion: (_) => const ConnexionScreen(),
        inscription: (_) => const InscriptionScreen(),
        accueil: (_) => const AccueilScreen(),
        diagnostic: (_) => const DiagnosticScreen(),
        diagnosticHistorique: (_) => const DiagnosticHistoryScreen(),
        experts: (ctx) {
          final label = ModalRoute.of(ctx)?.settings.arguments as String?;
          return ExpertsScreen(diagnosticLabel: label);
        },
        traitement: (ctx) {
          final args = ModalRoute.of(ctx)?.settings.arguments;
          if (args is TraitementArgs) {
            return TraitementScreen(info: args.info, confidence: args.confidence);
          }
          if (args is DiseaseInfo) return TraitementScreen(info: args);
          return const TraitementScreen(info: DiseaseCatalog.unknown);
        },
        prix: (_) => const PrixScreen(),
        signalerPrix: (_) => const SignalerPrixScreen(),
        climat: (_) => const ClimatScreen(),
        calendrier: (_) => const CalendrierScreen(),
        marche: (_) => const MarcheScreen(),
        detailProduit: (_) => const DetailProduitScreen(),
        producteurProfil: (_) => const ProducteurProfilScreen(),
        favoris: (_) => const FavorisScreen(),
        photoGallery: (ctx) {
          final args = ModalRoute.of(ctx)?.settings.arguments;
          if (args is PhotoGalleryArgs) {
            return PhotoGalleryScreen(args: args);
          }
          return const PhotoGalleryScreen(args: PhotoGalleryArgs(urls: []));
        },
        publierProduit: (_) => const PublierProduitScreen(),
        apercuAnnonce: (_) => const ApercuAnnonceScreen(),
        profil: (_) => const ProfilScreen(),
        mesCultures: (_) => const MesCulturesScreen(),
        parametres: (_) => const ParametresScreen(),
        aideSupport: (_) => const AideSupportScreen(),
        cgu: (_) => const CguScreen(),
        confidentialite: (_) => const ConfidentialiteScreen(),
        compte: (_) => const CompteScreen(),
        notifications: (_) => const NotificationsScreen(),
      };
}
