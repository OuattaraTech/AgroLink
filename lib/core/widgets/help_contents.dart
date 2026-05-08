import 'package:flutter/material.dart';
import 'help_sheet.dart';

/// Contenu d'aide centralisé pour tous les écrans.
/// Permet d'unifier le ton, de garder la cohérence et de modifier facilement.
class HelpContents {
  HelpContents._();

  // ============== ACCUEIL ==============
  static const accueilKey = 'accueil';
  static const accueilTitle = 'Bienvenue sur l\'accueil';
  static const accueilSubtitle =
      'Toutes vos informations clés en un coup d\'œil.';
  static const List<HelpStep> accueilSteps = [
    HelpStep(
      icon: Icons.cloud_rounded,
      title: 'Météo locale',
      description:
          'En haut de l\'écran : température, conditions et alertes pour votre village. '
          'Touchez la carte pour voir les détails et conseils.',
    ),
    HelpStep(
      icon: Icons.dashboard_rounded,
      title: 'Mon activité',
      description:
          'Suivez vos annonces actives, vos diagnostics du mois et l\'action prioritaire '
          'à effectuer (récolte, semis, etc.).',
    ),
    HelpStep(
      icon: Icons.grid_view_rounded,
      title: 'Modules',
      description:
          'Diagnostic IA, Marché, Climat, Prix — accès rapide aux 4 fonctionnalités principales.',
    ),
    HelpStep(
      icon: Icons.event_note_rounded,
      title: 'Calendrier cultural',
      description:
          'Bandeau vert : aperçu des actions agronomiques recommandées ce mois '
          'pour vos cultures déclarées.',
    ),
    HelpStep(
      icon: Icons.history_rounded,
      title: 'Analyses récentes',
      description:
          'Vos derniers diagnostics IA. Touchez "Voir tout" pour l\'historique complet.',
    ),
  ];

  // ============== DIAGNOSTIC ==============
  static const diagnosticKey = 'diagnostic';
  static const diagnosticTitle = 'Diagnostiquer une maladie';
  static const diagnosticSubtitle =
      'Identifiez les maladies de vos cultures par photo en moins de 3 secondes.';
  static const List<HelpStep> diagnosticSteps = [
    HelpStep(
      icon: Icons.photo_camera_rounded,
      title: 'Prenez une photo nette',
      description:
          'Cadrez UNE seule feuille ou cabosse présentant des symptômes. '
          'Évitez les arbres entiers ou les paysages.',
    ),
    HelpStep(
      icon: Icons.wb_sunny_rounded,
      title: 'Bonne lumière naturelle',
      description:
          'Photographiez de jour, sans flash. Évitez l\'ombre dense ou le contre-jour. '
          'Tenez le téléphone à 20-30 cm.',
    ),
    HelpStep(
      icon: Icons.crop_free_rounded,
      title: 'Symptôme bien visible',
      description:
          'Le résultat sera plus précis si la zone malade occupe au moins 60 % de la photo.',
    ),
    HelpStep(
      icon: Icons.psychology_rounded,
      title: 'Diagnostic instantané',
      description:
          'L\'IA analyse votre photo en local — fonctionne même sans connexion internet.',
    ),
    HelpStep(
      icon: Icons.share_rounded,
      title: 'Partagez avec un expert',
      description:
          'Bouton "Partager" sur le résultat → envoyez photo + diagnostic à votre agronome '
          'via WhatsApp pour une seconde validation.',
    ),
  ];

  // ============== MARCHÉ ==============
  static const marcheKey = 'marche';
  static const marcheTitle = 'Place de marché';
  static const marcheSubtitle =
      'Vendez vos produits ou trouvez des produits de qualité.';
  static const List<HelpStep> marcheSteps = [
    HelpStep(
      icon: Icons.search_rounded,
      title: 'Recherche & filtres',
      description:
          'Utilisez la barre de recherche pour trouver un produit. '
          'Filtrez par catégorie ou région avec les chips.',
    ),
    HelpStep(
      icon: Icons.map_outlined,
      title: 'Vue liste ou carte',
      description:
          'Bouton en haut à droite pour basculer entre la liste et la carte géolocalisée. '
          'Pratique pour trouver les producteurs près de chez vous.',
    ),
    HelpStep(
      icon: Icons.favorite_outline_rounded,
      title: 'Mes favoris',
      description:
          'Touchez le cœur sur une annonce pour la sauvegarder. '
          'Vos favoris sont stockés localement, sans inscription.',
    ),
    HelpStep(
      icon: Icons.add_circle_outline_rounded,
      title: 'Publier (producteurs)',
      description:
          'Bouton vert "Publier" en bas à droite pour ajouter une nouvelle annonce. '
          'Photos, prix, lieu, contact en 1 minute.',
    ),
    HelpStep(
      icon: Icons.call_rounded,
      title: 'Contact direct',
      description:
          'Téléphone ou WhatsApp en 1 clic. Aucun intermédiaire, aucune commission.',
    ),
  ];

  // ============== CLIMAT ==============
  static const climatKey = 'climat';
  static const climatTitle = 'Climat & conseils';
  static const climatSubtitle =
      'Météo précise et recommandations agronomiques quotidiennes.';
  static const List<HelpStep> climatSteps = [
    HelpStep(
      icon: Icons.location_on_rounded,
      title: 'Position locale',
      description:
          'La météo est calculée pour vos coordonnées GPS — précision au km près '
          '(via WeatherAPI.com).',
    ),
    HelpStep(
      icon: Icons.water_drop_rounded,
      title: 'Probabilité de pluie',
      description:
          'Graphique sur 8 heures. Le pic en orange signale le moment le plus risqué. '
          'Anticipez vos travaux extérieurs.',
    ),
    HelpStep(
      icon: Icons.opacity_rounded,
      title: 'Humidité 24h',
      description:
          'Courbe d\'humidité de l\'air. Une humidité élevée + chaleur = risque fongique élevé '
          'sur cacao, tomate, manioc.',
    ),
    HelpStep(
      icon: Icons.local_florist_rounded,
      title: 'Conseils culturaux',
      description:
          'Recommandations dynamiques basées sur les conditions actuelles '
          '(traitement, irrigation, séchage). Sources : FAO, INERA, ANADER.',
    ),
    HelpStep(
      icon: Icons.cloud_off_rounded,
      title: 'Mode hors-ligne',
      description:
          'Si vous n\'avez pas de réseau, l\'app affiche les dernières données en cache '
          'avec un bandeau jaune indiquant la date de mise à jour.',
    ),
  ];

  // ============== CALENDRIER ==============
  static const calendrierKey = 'calendrier';
  static const calendrierTitle = 'Calendrier cultural';
  static const calendrierSubtitle =
      'Les bonnes actions au bon moment selon les saisons CI.';
  static const List<HelpStep> calendrierSteps = [
    HelpStep(
      icon: Icons.calendar_month_rounded,
      title: 'Sélectionner un mois',
      description:
          'Bande de mois en haut. Le mois courant est marqué d\'un point orange. '
          'Touchez n\'importe quel mois pour voir ses recommandations.',
    ),
    HelpStep(
      icon: Icons.star_rounded,
      title: 'Filtre "Mes cultures"',
      description:
          'Si vous avez déclaré vos cultures dans Profil → Mes cultures, '
          'le filtre "Mes cultures" est activé par défaut. '
          'Touchez "Toutes" pour voir l\'ensemble.',
    ),
    HelpStep(
      icon: Icons.eco_rounded,
      title: 'Filtre par culture',
      description:
          'Faites défiler horizontalement les chips pour cibler une culture précise '
          '(Cacao, Manioc, Tomate…).',
    ),
    HelpStep(
      icon: Icons.list_alt_rounded,
      title: 'Actions groupées',
      description:
          'Les actions sont triées par type : Semis, Récolte, Entretien, Traitement, '
          'Taille, Irrigation. Couleur dédiée pour chaque type.',
    ),
    HelpStep(
      icon: Icons.verified_rounded,
      title: 'Sources fiables',
      description:
          'Les recommandations s\'appuient sur les pratiques courantes en CI : '
          'ANADER, FAO, CIRAD.',
    ),
  ];

  // ============== PRIX ==============
  static const prixKey = 'prix';
  static const prixTitle = 'Prix du marché';
  static const prixSubtitle =
      'Connaître le vrai prix pour mieux négocier.';
  static const List<HelpStep> prixSteps = [
    HelpStep(
      icon: Icons.location_on_rounded,
      title: 'Choisir une localisation',
      description:
          'Chips de villes (Yamoussoukro, Abidjan, Bouaké, Korhogo) — les prix '
          'varient selon le marché de référence.',
    ),
    HelpStep(
      icon: Icons.trending_up_rounded,
      title: 'Lire les variations',
      description:
          'Flèche verte ↑ = prix en hausse. Rouge ↓ = en baisse. '
          'Pourcentage par rapport à la semaine précédente.',
    ),
    HelpStep(
      icon: Icons.campaign_rounded,
      title: 'Signaler un prix (producteurs)',
      description:
          'Bouton orange "Signaler un prix" pour partager le tarif que vous avez observé '
          'sur votre marché. Aide la communauté.',
    ),
    HelpStep(
      icon: Icons.verified_rounded,
      title: 'Source officielle',
      description:
          'Les prix de référence proviennent de l\'OCPV-CI '
          '(Office d\'Aide à la Commercialisation des Produits Vivriers).',
    ),
  ];
}
