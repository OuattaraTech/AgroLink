import 'package:flutter/material.dart';

/// Type d'action cultural à effectuer.
enum ActionType { semis, entretien, traitement, recolte, taille, irrigation }

extension ActionTypeUI on ActionType {
  String get label => switch (this) {
        ActionType.semis => 'Semis',
        ActionType.entretien => 'Entretien',
        ActionType.traitement => 'Traitement',
        ActionType.recolte => 'Récolte',
        ActionType.taille => 'Taille',
        ActionType.irrigation => 'Irrigation',
      };

  IconData get icon => switch (this) {
        ActionType.semis => Icons.grass_rounded,
        ActionType.entretien => Icons.cleaning_services_rounded,
        ActionType.traitement => Icons.medical_services_rounded,
        ActionType.recolte => Icons.agriculture_rounded,
        ActionType.taille => Icons.content_cut_rounded,
        ActionType.irrigation => Icons.water_drop_rounded,
      };

  Color get color => switch (this) {
        ActionType.semis => const Color(0xFF15803D),
        ActionType.entretien => const Color(0xFF2563EB),
        ActionType.traitement => const Color(0xFFDC2626),
        ActionType.recolte => const Color(0xFFD97706),
        ActionType.taille => const Color(0xFF7C3AED),
        ActionType.irrigation => const Color(0xFF0891B2),
      };
}

/// Une action programmée pour une culture donnée à un mois donné.
/// `months` : liste des mois (1-12) où cette action s'applique.
class CulturalAction {
  final String culture;
  final ActionType type;
  final List<int> months;
  final String description;
  const CulturalAction({
    required this.culture,
    required this.type,
    required this.months,
    required this.description,
  });
}

/// Saison agricole en Côte d'Ivoire.
enum Saison { grandeSaisonSeche, grandeSaisonPluies, petiteSaisonSeche, petiteSaisonPluies }

extension SaisonUI on Saison {
  String get label => switch (this) {
        Saison.grandeSaisonSeche => 'Grande saison sèche',
        Saison.grandeSaisonPluies => 'Grande saison des pluies',
        Saison.petiteSaisonSeche => 'Petite saison sèche',
        Saison.petiteSaisonPluies => 'Petite saison des pluies',
      };

  String get periode => switch (this) {
        Saison.grandeSaisonSeche => 'Décembre — Mars',
        Saison.grandeSaisonPluies => 'Avril — Juillet',
        Saison.petiteSaisonSeche => 'Août — Septembre',
        Saison.petiteSaisonPluies => 'Octobre — Novembre',
      };

  IconData get icon => switch (this) {
        Saison.grandeSaisonSeche => Icons.wb_sunny_rounded,
        Saison.grandeSaisonPluies => Icons.cloudy_snowing,
        Saison.petiteSaisonSeche => Icons.wb_sunny_outlined,
        Saison.petiteSaisonPluies => Icons.water_drop_outlined,
      };

  Color get color => switch (this) {
        Saison.grandeSaisonSeche => const Color(0xFFD97706),
        Saison.grandeSaisonPluies => const Color(0xFF0891B2),
        Saison.petiteSaisonSeche => const Color(0xFFCA8A04),
        Saison.petiteSaisonPluies => const Color(0xFF2563EB),
      };
}

class CalendrierCulturalService {
  /// Saison correspondant à un mois donné en CI (climat tropical sud).
  static Saison saisonDuMois(int month) {
    if (month >= 12 || month <= 3) return Saison.grandeSaisonSeche;
    if (month >= 4 && month <= 7) return Saison.grandeSaisonPluies;
    if (month >= 8 && month <= 9) return Saison.petiteSaisonSeche;
    return Saison.petiteSaisonPluies; // 10, 11
  }

  static const String moisFr = 'janvier|février|mars|avril|mai|juin|juillet|août|septembre|octobre|novembre|décembre';
  static List<String> get noms => moisFr.split('|');

  /// Liste exhaustive des cultures gérées (pour les filtres / la recherche).
  static const List<String> cultures = [
    'Cacao', 'Café', 'Hévéa', 'Palmier à huile', 'Anacarde',
    'Manioc', 'Igname', 'Riz', 'Maïs', 'Banane plantain',
    'Tomate', 'Gombo', 'Piment',
  ];

  /// Calendrier des actions par culture.
  /// Sources : ANADER, FAO, CIRAD — pratiques agronomiques courantes en CI.
  static const List<CulturalAction> _actions = [
    // ---- CACAO ----
    CulturalAction(
      culture: 'Cacao', type: ActionType.recolte, months: [10, 11, 12, 1, 2],
      description: 'Récolte principale (octobre — février). Cueillez les cabosses mûres tous les 15 jours.',
    ),
    CulturalAction(
      culture: 'Cacao', type: ActionType.taille, months: [3, 4],
      description: 'Taille post-récolte : éliminez gourmands et branches mortes pour aérer la canopée.',
    ),
    CulturalAction(
      culture: 'Cacao', type: ActionType.traitement, months: [6, 7, 8, 9],
      description: 'Traitement contre les mirides et la pourriture brune des cabosses (humidité élevée).',
    ),
    CulturalAction(
      culture: 'Cacao', type: ActionType.entretien, months: [4, 5, 6],
      description: 'Désherbage et apport de matière organique en début de saison des pluies.',
    ),

    // ---- CAFÉ (Robusta) ----
    CulturalAction(
      culture: 'Café', type: ActionType.recolte, months: [11, 12, 1],
      description: 'Récolte des cerises rouges. Triez sur place pour optimiser la qualité.',
    ),
    CulturalAction(
      culture: 'Café', type: ActionType.taille, months: [2, 3],
      description: 'Taille de formation et d\'entretien après la récolte.',
    ),
    CulturalAction(
      culture: 'Café', type: ActionType.traitement, months: [5, 6, 7],
      description: 'Surveillance scolytes du grain et anthracnose pendant les pluies.',
    ),

    // ---- HÉVÉA ----
    CulturalAction(
      culture: 'Hévéa', type: ActionType.recolte, months: [3, 4, 5, 6, 7, 8, 9, 10, 11],
      description: 'Saignée tous les 2-3 jours. Évitez la saignée pendant les pluies battantes.',
    ),
    CulturalAction(
      culture: 'Hévéa', type: ActionType.entretien, months: [12, 1, 2],
      description: 'Repos végétatif en saison sèche. Fertilisation NPK avant les pluies.',
    ),

    // ---- PALMIER À HUILE ----
    CulturalAction(
      culture: 'Palmier à huile', type: ActionType.recolte, months: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      description: 'Récolte continue toute l\'année (rotation 10-15 jours).',
    ),
    CulturalAction(
      culture: 'Palmier à huile', type: ActionType.taille, months: [3, 4],
      description: 'Élagage des palmes sèches et anciennes inflorescences.',
    ),

    // ---- ANACARDE ----
    CulturalAction(
      culture: 'Anacarde', type: ActionType.recolte, months: [2, 3, 4],
      description: 'Récolte des noix tombées au sol. Séchez 2-3 jours avant stockage.',
    ),
    CulturalAction(
      culture: 'Anacarde', type: ActionType.entretien, months: [5, 6],
      description: 'Désherbage post-récolte et inspection sanitaire.',
    ),
    CulturalAction(
      culture: 'Anacarde', type: ActionType.traitement, months: [10, 11, 12],
      description: 'Traitement contre Helopeltis (insecte suceur) à la floraison.',
    ),

    // ---- MANIOC ----
    CulturalAction(
      culture: 'Manioc', type: ActionType.semis, months: [4, 5, 10, 11],
      description: 'Plantation des boutures (25 cm) en début de saison des pluies.',
    ),
    CulturalAction(
      culture: 'Manioc', type: ActionType.entretien, months: [6, 7, 8],
      description: 'Sarclage manuel 2 fois durant les 3 premiers mois.',
    ),
    CulturalAction(
      culture: 'Manioc', type: ActionType.recolte, months: [9, 10, 11, 12, 1, 2, 3],
      description: 'Récolte 8-12 mois après plantation. Vérifiez la maturité des tubercules.',
    ),

    // ---- IGNAME ----
    CulturalAction(
      culture: 'Igname', type: ActionType.semis, months: [11, 12, 1, 2],
      description: 'Plantation des semenceaux en buttes en saison sèche.',
    ),
    CulturalAction(
      culture: 'Igname', type: ActionType.entretien, months: [4, 5, 6],
      description: 'Tuteurage et sarclage. Buttage si besoin.',
    ),
    CulturalAction(
      culture: 'Igname', type: ActionType.recolte, months: [8, 9, 10, 11],
      description: 'Récolte progressive 7-9 mois après plantation. Manipulez sans abîmer les tubercules.',
    ),

    // ---- RIZ ----
    CulturalAction(
      culture: 'Riz', type: ActionType.semis, months: [4, 5, 6],
      description: 'Semis grande saison (riz pluvial) au début des pluies. Densité 60-80 kg/ha.',
    ),
    CulturalAction(
      culture: 'Riz', type: ActionType.entretien, months: [6, 7],
      description: 'Désherbage chimique ou manuel 20-30 jours après semis.',
    ),
    CulturalAction(
      culture: 'Riz', type: ActionType.recolte, months: [9, 10, 11],
      description: 'Récolte quand 80% des grains sont jaunes. Battez et séchez à 14% d\'humidité.',
    ),

    // ---- MAÏS ----
    CulturalAction(
      culture: 'Maïs', type: ActionType.semis, months: [4, 5, 9],
      description: 'Semis en début de chaque saison des pluies. 25 000 plants/ha.',
    ),
    CulturalAction(
      culture: 'Maïs', type: ActionType.traitement, months: [6, 7],
      description: 'Surveillance chenille légionnaire. Pulvérisation si nécessaire.',
    ),
    CulturalAction(
      culture: 'Maïs', type: ActionType.recolte, months: [7, 8, 11, 12],
      description: 'Récolte 90-120 jours après semis selon la variété.',
    ),

    // ---- BANANE PLANTAIN ----
    CulturalAction(
      culture: 'Banane plantain', type: ActionType.semis, months: [4, 5, 10],
      description: 'Plantation des rejets en début de saison des pluies.',
    ),
    CulturalAction(
      culture: 'Banane plantain', type: ActionType.entretien, months: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      description: 'Œilletonnage régulier (1 rejet conservé par pied).',
    ),
    CulturalAction(
      culture: 'Banane plantain', type: ActionType.recolte, months: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      description: 'Récolte étalée toute l\'année. Cueillez à maturité physiologique (régime arrondi).',
    ),

    // ---- TOMATE ----
    CulturalAction(
      culture: 'Tomate', type: ActionType.semis, months: [9, 10, 11, 1, 2],
      description: 'Pépinière en saison sèche (mieux). Repiquer à 30 jours.',
    ),
    CulturalAction(
      culture: 'Tomate', type: ActionType.traitement, months: [6, 7, 8],
      description: 'Surveillance mildiou en saison des pluies. Tuteurage et taille.',
    ),
    CulturalAction(
      culture: 'Tomate', type: ActionType.recolte, months: [12, 1, 2, 3, 4, 5],
      description: 'Récolte 60-90 jours après repiquage. Cueillez à mi-maturité pour le transport.',
    ),

    // ---- GOMBO ----
    CulturalAction(
      culture: 'Gombo', type: ActionType.semis, months: [3, 4, 5, 8, 9],
      description: 'Semis direct en poquets (40 cm × 40 cm).',
    ),
    CulturalAction(
      culture: 'Gombo', type: ActionType.recolte, months: [6, 7, 8, 9, 10, 11, 12],
      description: 'Récolte tous les 2-3 jours dès que les capsules atteignent 8-10 cm.',
    ),

    // ---- PIMENT ----
    CulturalAction(
      culture: 'Piment', type: ActionType.semis, months: [10, 11, 12, 1],
      description: 'Pépinière puis repiquage à 6 semaines en saison sèche.',
    ),
    CulturalAction(
      culture: 'Piment', type: ActionType.entretien, months: [3, 4],
      description: 'Tuteurage et taille des gourmands.',
    ),
    CulturalAction(
      culture: 'Piment', type: ActionType.recolte, months: [3, 4, 5, 6, 7, 8],
      description: 'Récolte par cueillettes successives sur 3-4 mois.',
    ),
  ];

  /// Actions filtrées par mois (1-12) et optionnellement par culture.
  static List<CulturalAction> actionsForMonth(int month, {String? culture}) {
    return _actions.where((a) {
      if (!a.months.contains(month)) return false;
      if (culture != null && culture.isNotEmpty && a.culture != culture) return false;
      return true;
    }).toList();
  }

  /// Toutes les actions d'une culture donnée (pour vue calendrier annuel).
  static List<CulturalAction> actionsForCulture(String culture) {
    return _actions.where((a) => a.culture == culture).toList();
  }
}
