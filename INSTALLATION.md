# MyStockApp — Documentation d'installation

> 💡 **Méthode recommandée pour obtenir l'APK sans rien installer** : voir le fichier `README.md` à la racine du projet, qui explique comment utiliser GitHub Actions (compilation automatique dans le cloud, étapes faisables depuis un téléphone). La présente documentation décrit l'installation **locale** de Flutter, utile si vous comptez modifier le code régulièrement.

Cette documentation explique comment installer les deux composants du projet :

1. Le **module PrestaShop** (API privée)
2. L'**application Flutter** (génération de l'APK Android)

---

## 1. Installation du module PrestaShop

### 1.1 Prérequis

- PrestaShop 8.x
- Accès FTP/SFTP ou gestionnaire de fichiers à votre hébergement
- Accès au Back Office en tant qu'administrateur

### 1.2 Procédure

1. Récupérez le dossier `mystockapp/` fourni avec ce projet.
2. Compressez ce dossier en `mystockapp.zip` (le zip doit contenir directement le dossier `mystockapp`, pas son contenu à la racine).
3. Dans le Back Office PrestaShop, allez dans **Modules > Catalogue de modules**.
4. Cliquez sur **Importer un module** (en haut à droite) et sélectionnez `mystockapp.zip`.
5. Une fois installé, le module apparaît dans la liste. Cliquez sur **Configurer**.
6. Notez précieusement les deux informations affichées :
   - **URL de l'API** (ex : `https://www.maboutique.com/module/mystockapp/api`)
   - **Clé API** (longue chaîne hexadécimale générée automatiquement)

Ces deux informations seront à saisir dans l'application mobile lors de la première connexion (l'app reconstruit elle-même l'URL de l'API à partir de l'URL de la boutique, donc seule l'URL de la boutique et la clé sont nécessaires).

### 1.3 Vérification

Vous pouvez tester rapidement que l'API répond en visitant dans un navigateur :

```
https://www.maboutique.com/module/mystockapp/api?action=search&q=test
```

Sans la clé API dans les headers, vous devez obtenir une réponse `401 Unauthorized` — c'est normal et signe que la sécurité fonctionne.

### 1.4 Sécurité — points importants

- **HTTPS obligatoire** : la clé API circule dans les headers HTTP. N'utilisez jamais ce module sur une boutique en HTTP simple.
- **Régénération de la clé** : en cas de doute (téléphone perdu, etc.), retournez dans la configuration du module et cliquez sur **Régénérer la clé API**. L'ancienne clé sera immédiatement invalidée ; il faudra reconfigurer l'application mobile avec la nouvelle clé.
- **Usage privé** : ce module n'est pas destiné à être publié sur un marketplace de modules. Il est conçu pour un usage personnel sur votre boutique.
- **Désinstallation** : la désinstallation du module supprime la clé API stockée en base.

---

## 2. Génération de l'application Android (APK)

Vous n'avez pas besoin d'être développeur pour suivre cette procédure, mais elle nécessite d'installer quelques outils sur votre ordinateur (Windows, Mac ou Linux). Comptez environ 30 à 60 minutes pour la première installation.

### 2.1 Installer Flutter

1. Rendez-vous sur https://docs.flutter.dev/get-started/install et choisissez votre système d'exploitation.
2. Téléchargez le SDK Flutter et suivez les instructions d'installation (décompression dans un dossier, ajout au PATH).
3. Installez également **Android Studio** (https://developer.android.com/studio) : il fournit le SDK Android et un émulateur, nécessaires pour compiler l'APK.
4. Une fois Flutter et Android Studio installés, ouvrez un terminal et lancez :

```bash
flutter doctor
```

Corrigez les éventuels problèmes signalés (licences Android à accepter via `flutter doctor --android-licenses`, etc.) jusqu'à ce que les lignes concernant Android affichent une coche verte.

### 2.2 Préparer le projet

1. Récupérez le dossier `flutter_app/` fourni avec ce projet et placez-le où vous le souhaitez sur votre ordinateur (ex : `Documents/MyStockApp`).
2. Ouvrez un terminal dans ce dossier (`cd chemin/vers/flutter_app`).
3. Exécutez la commande suivante pour générer les fichiers de plateforme manquants (dossier `android/` complet) :

```bash
flutter create . --platforms=android --org com.maboutique
```

   - Remplacez `com.maboutique` par un identifiant unique de votre choix (format inversé d'un nom de domaine, sans accents ni espaces). Cela définit l'identifiant de votre application sur le téléphone (ex : `com.maboutique.mystockapp`).
   - Cette commande ne modifie pas vos fichiers `lib/` existants ; elle complète uniquement les dossiers de plateforme.

4. **Ajoutez la permission Internet** :
   - Ouvrez le fichier généré `android/app/src/main/AndroidManifest.xml`.
   - Ajoutez la ligne suivante juste avant la balise `<application ...>` :
     ```xml
     <uses-permission android:name="android.permission.INTERNET" />
     ```
   - Un exemple complet de fichier est disponible dans `docs/AndroidManifest.xml.template` si besoin de comparaison.

5. Installez les dépendances du projet :

```bash
flutter pub get
```

### 2.3 Compiler l'APK

Dans le dossier `flutter_app/`, exécutez :

```bash
flutter build apk --release
```

La compilation peut prendre plusieurs minutes la première fois. Une fois terminée, l'APK se trouve à :

```
build/app/outputs/flutter-apk/app-release.apk
```

### 2.4 Installer l'APK sur votre téléphone

**Option A — Câble USB**
1. Activez le **mode développeur** sur votre téléphone Android (Paramètres > À propos du téléphone > appuyez 7 fois sur "Numéro de build").
2. Activez le **débogage USB** (Paramètres > Options pour les développeurs).
3. Branchez le téléphone à l'ordinateur, puis exécutez :
```bash
flutter install
```

**Option B — Transfert manuel**
1. Copiez le fichier `app-release.apk` sur votre téléphone (par e-mail, clé USB, cloud, etc.).
2. Sur le téléphone, ouvrez le fichier APK avec un gestionnaire de fichiers.
3. Autorisez l'installation depuis cette source si Android le demande (Paramètres > Sécurité > "Installer des applications inconnues").
4. Suivez les instructions d'installation.

### 2.5 Mises à jour futures

Si vous modifiez le code source plus tard (couleurs, fonctionnalités, etc.), il suffit de relancer :

```bash
flutter build apk --release
```

puis de réinstaller le nouvel APK (l'installation écrasera l'ancienne version si l'identifiant d'application — `applicationId` — n'a pas changé).

---

## 3. Personnalisation rapide (optionnel)

### Couleurs de l'application

Ouvrez `lib/theme/app_theme.dart` et modifiez les valeurs de `AppColors` :

```dart
static const Color primary = Color(0xFF1E3A5F); // couleur principale
static const Color accent = Color(0xFFF2A900);   // couleur d'accent
```

Les couleurs sont au format hexadécimal `0xFFRRGGBB` (FF = opacité 100%, puis Rouge/Vert/Bleu).

### Nom de l'application

- **Nom affiché sur le téléphone** : dans `android/app/src/main/AndroidManifest.xml`, modifiez l'attribut `android:label="MyStockApp"`.
- **Icône de l'application** : remplacez les fichiers dans `android/app/src/main/res/mipmap-*/ic_launcher.png` par vos propres icônes (ou utilisez le package `flutter_launcher_icons` pour automatiser cette tâche).

---

## 4. En cas de problème

- **"Clé API invalide" à la connexion** : vérifiez que vous avez bien copié la clé complète depuis le Back Office (sans espace avant/après), et que le module est bien installé et activé.
- **"Connexion impossible"** : vérifiez que l'URL de la boutique est correcte, commence par `https://`, et que la boutique est accessible depuis Internet (pas seulement en local).
- **Erreur 404 sur l'API** : vérifiez que le module est bien activé dans le Back Office (Modules > rechercher "MyStockApp" > doit être activé, pas seulement installé).
- **`flutter doctor` signale des erreurs Android** : suivez les instructions affichées, notamment `flutter doctor --android-licenses`.
