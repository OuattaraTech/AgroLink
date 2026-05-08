# Configuration Supabase pour AgroLink

## 1. Créer un projet Supabase

1. Aller sur https://supabase.com/dashboard
2. **New Project** → choisir un nom (`agrolink`), un mot de passe DB, une région (Frankfurt ou London pour la CI)
3. Attendre ~2 min que le projet soit provisionné

## 2. Créer les tables

Dans ton projet Supabase :

1. Onglet **SQL Editor** → **New query**
2. Copier/coller le contenu de [schema.sql](schema.sql)
3. Cliquer **Run**

Ça crée :
- `profiles` — infos utilisateur liées à `auth.users` (rôles : `producteur`, `acheteur`)
- `annonces` — produits du marché
- `diagnostics` — historique IA
- Trigger automatique : création du profil à l'inscription
- Row Level Security (RLS) activé partout

> **Note sur les rôles** : seuls les **producteurs** s'authentifient (pour publier des annonces).
> Les **acheteurs** consultent le marché en mode invité, sans compte.

## 3. Récupérer les clés

Dans ton projet → **Settings** → **API** :
- **Project URL** (ex : `https://xxxxx.supabase.co`)
- **anon / public key** (longue chaîne JWT)

## 4. Lancer l'app avec les clés

### Option A : ligne de commande

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://xxxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOi...
```

### Option B : VS Code (recommandé)

Créer `.vscode/launch.json` :

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "AgroLink (dev)",
      "request": "launch",
      "type": "dart",
      "toolArgs": [
        "--dart-define=SUPABASE_URL=https://xxxxx.supabase.co",
        "--dart-define=SUPABASE_ANON_KEY=eyJhbGciOi..."
      ]
    }
  ]
}
```

Puis **F5** pour lancer.

### Option C : Android Studio

Run → Edit Configurations → Additional run args :
```
--dart-define=SUPABASE_URL=https://xxxxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...
```

## 5. Paramètres d'authentification

Dans **Authentication** → **Providers** → **Email** :
- **Confirm email** : `OFF` pour le dev (sinon l'utilisateur doit valider son mail avant de pouvoir se connecter)
- En prod : remettre à `ON`

## 6. Tester

1. Lancer l'app avec les clés
2. **S'inscrire** → un profil est créé automatiquement
3. **Se connecter**
4. **Publier une annonce** → apparaît dans le marché
5. Vérifier dans Supabase → **Table Editor** → `annonces`

## Sans Supabase configuré

L'app **fonctionne quand même** sans les clés, mais :
- La connexion / inscription saute directement vers l'accueil sans valider
- Le marché affiche un état vide
- Le profil est vide
- Publier une annonce renvoie "Supabase non configuré"

C'est conçu pour permettre de travailler l'UI sans avoir à brancher le backend.
