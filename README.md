# MyStockApp — Application Flutter

Application mobile de gestion rapide du catalogue PrestaShop (recherche, stock, prix, promotions).

---

## 🚀 Obtenir l'APK installable (depuis votre téléphone, sans rien installer)

Ce projet contient un workflow **GitHub Actions** déjà configuré (`.github/workflows/build-apk.yml`) qui compile automatiquement l'APK dans le cloud. Vous n'avez besoin que d'un compte GitHub gratuit.

### Étape 1 — Créer un compte GitHub (si vous n'en avez pas)

1. Sur votre téléphone, ouvrez votre navigateur et allez sur **github.com**.
2. Appuyez sur **Sign up** et créez un compte gratuit (email + mot de passe).

### Étape 2 — Créer un nouveau dépôt (repository)

1. Une fois connecté, appuyez sur le **+** en haut à droite, puis **New repository**.
2. Donnez-lui un nom, par exemple `mystockapp`.
3. Laissez-le en **Public** ou **Private** (les deux fonctionnent).
4. Ne cochez **aucune** case (pas de README, pas de .gitignore — notre projet les a déjà).
5. Appuyez sur **Create repository**.

### Étape 3 — Uploader le projet

1. Sur la page du dépôt vide qui s'affiche, cherchez le lien **"uploading an existing file"** (ou **"upload files"**).
2. Sur votre téléphone : décompressez d'abord l'archive `mystockapp_flutter_app.zip` que vous avez reçue (utilisez une app comme "Files" / "Mes Fichiers" qui a une fonction "Extraire" / "Decompress").
3. Toujours dans l'app de fichiers, sélectionnez **tout le contenu** du dossier décompressé (tous les fichiers et dossiers : `lib`, `pubspec.yaml`, `.github`, etc.) et appuyez sur **Partager** ou **Upload**.
4. Revenez sur GitHub, et utilisez "uploading an existing file" pour sélectionner tous ces fichiers/dossiers en une fois.

   > ⚠️ **Important** : le dossier `.github` (avec le point au début) doit être inclus — c'est lui qui contient la configuration de build automatique. Certaines apps de fichiers cachent les dossiers commençant par un point : si besoin, activez l'affichage des "fichiers cachés" dans les paramètres de votre application de gestion de fichiers.

5. En bas de la page, ajoutez un message (ex : "Premier envoi") et appuyez sur **Commit changes** (ou **Upload files**).

### Étape 4 — Lancer la compilation

La compilation se lance **automatiquement** dès que l'upload est terminé (le fichier `.github/workflows/build-apk.yml` contient `on: push`).

1. En haut de la page de votre dépôt, appuyez sur l'onglet **Actions**.
2. Vous verrez une ligne avec un cercle jaune/orange (⏳ en cours) — appuyez dessus.
3. Attendez environ **5 à 10 minutes**. Le cercle devient ✅ vert quand c'est terminé (ou ❌ rouge en cas d'erreur).

### Étape 5 — Télécharger l'APK

1. Une fois le cercle ✅ vert, restez sur cette page de résultat de build.
2. Faites défiler vers le bas jusqu'à la section **Artifacts**.
3. Appuyez sur **app-release-apk** pour le télécharger : cela télécharge un fichier `.zip`.
4. Décompressez ce `.zip` avec votre app de fichiers : vous obtenez le fichier **`app-release.apk`**.

### Étape 6 — Installer l'APK sur votre téléphone

1. Ouvrez `app-release.apk` depuis votre app de fichiers.
2. Android vous demandera d'autoriser l'installation d'applications provenant de cette source (Paramètres > Sécurité > "Installer des applications inconnues" pour l'app de fichiers utilisée) — acceptez.
3. Appuyez sur **Installer**.
4. L'application **MyStockApp** apparaît sur votre écran d'accueil.

---

## 📦 Fichier APK généré

- **Nom exact** : `app-release.apk`
- **Emplacement après build** : onglet **Actions** > build réussi (✅) > section **Artifacts** > `app-release-apk.zip` (à décompresser pour obtenir le `.apk`)

---

## 🔄 Mettre à jour l'application plus tard

Si vous (ou quelqu'un pour vous) modifiez le code à l'avenir :
1. Uploadez les fichiers modifiés sur le même dépôt GitHub (via "Add file" > "Upload files").
2. Le build se relance automatiquement.
3. Téléchargez le nouvel `app-release.apk` et réinstallez-le (il remplacera l'ancienne version).

---

## ❓ En cas d'échec du build (cercle ❌ rouge)

1. Appuyez sur le build en échec dans l'onglet **Actions**.
2. Appuyez sur l'étape qui a un ❌ pour voir le message d'erreur.
3. Les causes les plus fréquentes :
   - Le dossier `.github` n'a pas été uploadé (vérifiez l'étape 3).
   - Un fichier a été uploadé à un mauvais endroit (vérifiez que `pubspec.yaml` est bien à la racine du dépôt, pas dans un sous-dossier).
4. Vous pouvez relancer un build manuellement : onglet **Actions** > **Build Android APK** (menu de gauche) > **Run workflow**.

---

## Pour configurer l'application une fois installée

Voir `UTILISATION.md` (connexion à votre boutique : URL + clé API depuis le module PrestaShop).

Pour personnaliser les couleurs ou le code, voir `INSTALLATION.md` (section personnalisation) — mais cela nécessite alors d'éditer les fichiers avant un nouvel upload.
