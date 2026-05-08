import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum Severity { sain, leger, modere, severe }

class DiseaseInfo {
  final String nom;
  final Severity severite;
  final String type;
  final String description;
  final List<String> symptomes;
  final List<String> traitement;
  final List<String> prevention;

  const DiseaseInfo({
    required this.nom,
    required this.severite,
    required this.type,
    required this.description,
    required this.symptomes,
    required this.traitement,
    required this.prevention,
  });

  Color get severiteColor => switch (severite) {
        Severity.sain => AppColors.primary,
        Severity.leger => AppColors.primary,
        Severity.modere => AppColors.accentOrange,
        Severity.severe => AppColors.error,
      };

  String get severiteLabel => switch (severite) {
        Severity.sain => 'Sain',
        Severity.leger => 'Léger',
        Severity.modere => 'Modéré',
        Severity.severe => 'Sévère',
      };
}

class DiseaseCatalog {
  static const unknown = _fallback;

  static const _fallback = DiseaseInfo(
    nom: 'Résultat non reconnu',
    severite: Severity.leger,
    type: 'Inconnu',
    description:
        "Le modèle n'a pas pu identifier cette pathologie avec certitude. "
        "Nous recommandons de consulter un expert agricole pour confirmation.",
    symptomes: [],
    traitement: ['Consulter un expert pour un diagnostic précis.'],
    prevention: ['Reprendre la photo avec un meilleur éclairage et cadrage rapproché.'],
  );

  static const Map<String, DiseaseInfo> _byKey = {
    'sain': DiseaseInfo(
      nom: 'Plante saine',
      severite: Severity.sain,
      type: 'Aucun pathogène',
      description: 'La feuille analysée ne présente aucun signe de maladie.',
      symptomes: [],
      traitement: [],
      prevention: [
        'Maintenir un sol bien drainé.',
        'Surveiller hebdomadairement les nouvelles pousses.',
      ],
    ),
    'mosaique_manioc': DiseaseInfo(
      nom: 'Mosaïque du manioc',
      severite: Severity.severe,
      type: 'Virale (CMV)',
      description:
          "Maladie virale transmise par la mouche blanche. Principale cause de perte "
          "de rendement du manioc en Côte d'Ivoire (jusqu'à 90 %).",
      symptomes: [
        'Feuilles déformées, rabougries, en mosaïque jaune/vert.',
        'Ralentissement de la croissance.',
        'Racines tuberisées peu développées.',
      ],
      traitement: [
        'Arracher et brûler les pieds infectés.',
        'Ne pas replanter avec des boutures du même champ.',
        'Utiliser des boutures certifiées saines (variétés TMS).',
      ],
      prevention: [
        'Lutte contre la mouche blanche (pièges jaunes, extraits de neem).',
        'Rotation avec maïs ou niébé.',
      ],
    ),
    'anthracnose_igname': DiseaseInfo(
      nom: 'Anthracnose de l\'igname',
      severite: Severity.severe,
      type: 'Fongique (Colletotrichum)',
      description:
          "Principale maladie foliaire de l'igname. Provoque des pertes de 30 à 100 % "
          "en saison humide.",
      symptomes: [
        'Taches noires circulaires sur feuilles.',
        'Dessèchement des tiges volubiles.',
        'Nécrose progressive du feuillage.',
      ],
      traitement: [
        'Fongicides à base de mancozèbe ou chlorothalonil.',
        'Retirer les feuilles atteintes et les brûler hors du champ.',
      ],
      prevention: [
        'Semences saines de variétés tolérantes (TDr 89-02).',
        'Éviter la densité excessive. Tuteurage élevé pour aération.',
      ],
    ),
    'cercosporiose_banane': DiseaseInfo(
      nom: 'Cercosporiose de la banane',
      severite: Severity.modere,
      type: 'Fongique (Mycosphaerella)',
      description:
          'Maladie foliaire majeure de la banane plantain. Réduit la photosynthèse '
          'et le calibre des régimes.',
      symptomes: [
        'Stries jaunes puis brunes sur les feuilles.',
        'Dessèchement des feuilles matures.',
      ],
      traitement: [
        'Effeuillage sanitaire régulier.',
        'Fongicide systémique (propiconazole) en pulvérisation.',
      ],
      prevention: [
        'Drainage efficace des parcelles.',
        'Espacement de 2,5 m × 2,5 m entre pieds.',
      ],
    ),
    'pyriculariose_riz': DiseaseInfo(
      nom: 'Pyriculariose du riz',
      severite: Severity.severe,
      type: 'Fongique (Magnaporthe oryzae)',
      description:
          'Principale maladie du riz en Afrique de l\'Ouest. Peut anéantir une parcelle '
          'en quelques semaines.',
      symptomes: [
        'Lésions en forme de losange grisâtre bordées de brun.',
        'Cou de panicule cassé, grains vides.',
      ],
      traitement: [
        'Fongicide (tricyclazole) au tallage et à l\'initiation paniculaire.',
        'Ajuster l\'azote : ne pas dépasser 90 kg N/ha.',
      ],
      prevention: [
        'Variétés tolérantes (WITA, NERICA).',
        'Semis à densité recommandée, lame d\'eau stable.',
      ],
    ),
    'rouille_mais': DiseaseInfo(
      nom: 'Rouille du maïs',
      severite: Severity.modere,
      type: 'Fongique (Puccinia polysora)',
      description:
          'Fréquente en saison humide. Affaiblit la plante et réduit le remplissage '
          'des épis.',
      symptomes: [
        'Pustules orangées à brunes sur les deux faces de la feuille.',
        'Jaunissement progressif du feuillage.',
      ],
      traitement: [
        'Fongicide triazole en cas d\'attaque précoce.',
      ],
      prevention: [
        'Variétés hybrides tolérantes.',
        'Rotation maïs / niébé ou arachide.',
      ],
    ),
    'helminthosporiose_mais': DiseaseInfo(
      nom: 'Helminthosporiose du maïs',
      severite: Severity.modere,
      type: 'Fongique (Exserohilum turcicum)',
      description: 'Provoque des lésions foliaires allongées réduisant le rendement.',
      symptomes: [
        'Taches grises fusiformes de plusieurs centimètres.',
        'Dessèchement des feuilles basses.',
      ],
      traitement: ['Fongicide à base de mancozèbe.'],
      prevention: [
        'Rotation, résidus enfouis en fin de cycle.',
        'Semences traitées.',
      ],
    ),
    'mildiou_cacao': DiseaseInfo(
      nom: 'Mildiou du cacao',
      severite: Severity.severe,
      type: 'Fongique (Phytophthora)',
      description:
          'Maladie fongique attaquant les cabosses. Peut réduire la récolte de 40 % '
          'si non traitée rapidement.',
      symptomes: [
        'Taches brunes huileuses sur les cabosses.',
        'Pourrissement interne des fèves.',
      ],
      traitement: [
        'Récolte sanitaire des cabosses atteintes (les retirer du champ).',
        'Bouillie bordelaise toutes les 3 semaines en saison pluvieuse.',
      ],
      prevention: [
        'Taille d\'aération.',
        'Éviter excès d\'humidité au sol.',
      ],
    ),
  };

  static DiseaseInfo lookup(String rawLabel) {
    final key = _normalize(rawLabel);
    if (_byKey.containsKey(key)) return _byKey[key]!;
    for (final entry in _byKey.entries) {
      if (key.contains(entry.key) || entry.key.contains(key)) return entry.value;
    }
    if (key.contains('sain') || key.contains('healthy')) return _byKey['sain']!;
    return _fallback.copyWith(nom: rawLabel.isEmpty ? _fallback.nom : rawLabel);
  }

  static String _normalize(String s) {
    return s
        .toLowerCase()
        .replaceAll(RegExp(r'[àâä]'), 'a')
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[îï]'), 'i')
        .replaceAll(RegExp(r'[ôö]'), 'o')
        .replaceAll(RegExp(r'[ùûü]'), 'u')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }
}

extension on DiseaseInfo {
  DiseaseInfo copyWith({String? nom}) => DiseaseInfo(
        nom: nom ?? this.nom,
        severite: severite,
        type: type,
        description: description,
        symptomes: symptomes,
        traitement: traitement,
        prevention: prevention,
      );
}
