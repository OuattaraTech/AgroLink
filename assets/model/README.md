# Modèle AgroScanV3 — Instructions d'import

Place ici les deux fichiers exportés depuis Colab :

```
assets/model/
├── model.tflite     ← Le modèle TFLite entraîné (AgroScanV3)
└── labels.txt       ← Une classe par ligne, dans l'ordre des sorties du modèle
```

## Spécifications attendues

- **Input** : image RGB `224 × 224`, normalisée sur `[0, 1]` (division par 255)
- **Output** : vecteur de probabilités softmax, une case par classe
- **labels.txt** : texte UTF-8, une classe par ligne (ex. `Healthy`, `Cassava Mosaic`, ...)

## Exemple `labels.txt`

```
Healthy
Cassava Mosaic
Cassava Brown Streak
Cassava Bacterial Blight
Cassava Green Mottle
```

## Vérification

Après avoir déposé les fichiers, lance :

```bash
flutter clean
flutter pub get
flutter run
```

L'écran **Diagnostic** chargera automatiquement le modèle et affichera les vraies prédictions à la place de la démo.

## Si le format diffère

Si ton modèle attend une taille différente (ex. 256×256) ou une normalisation différente (ex. `[-1, 1]`), ajuste les constantes dans :

- `lib/features/diagnostic/services/diagnostic_service.dart`
  - `_inputSize` (ligne ~15)
  - La normalisation dans `predict()`
