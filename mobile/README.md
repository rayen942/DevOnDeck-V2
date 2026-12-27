# DevOnDeck – Application mobile (Flutter)

Application Android (Flutter) **indépendante de la partie web** : elle vit dans son propre dossier `mobile/` et ne dépend pas de `frontend/`. Elle utilise la même API Spring Boot (`backend/`) que le site web, **sans aucune modification du backend**.

## Fonctionnalités

| User story | Écran / code |
|---|---|
| **US 1** – Inscription développeur | `lib/screens/signup_developer_screen.dart` → `POST /api/developers/register` |
| **US 2** – Inscription organisation | `lib/screens/signup_organisation_screen.dart` → `POST /api/organisations/register` |
| **US 3** – Connexion JWT (développeur / organisation) | `lib/screens/login_screen.dart`, `lib/auth/` → `POST /api/developers/login` ou `/api/organisations/login` |
| **US 4** – Déconnexion | bouton dans `lib/screens/home_screens.dart`, `lib/auth/auth_controller.dart` → `POST /api/auth/logout` |
| **US-30** – Création et modification du profil développeur | `lib/screens/developer_profile_screen.dart`, `lib/profile/developer_profile_service.dart` → `/api/profiles` |
| **US-31** – Langages, compétences et biographie | écrans de profil dans `lib/screens/developer_profile_screen.dart`, `lib/profile/developer_profile_service.dart` → `/api/profiles/{id}/languages`, `/skills` et `/bio` |
| **US-32** – Publication d'une offre d'emploi | `OffreFormScreen` dans `lib/screens/offres_screen.dart`, `lib/offres/offre_service.dart` → `POST /api/organisation/offres` |
| **US-33** – Consultation et gestion des offres | `OffresOrganisationScreen` dans `lib/screens/offres_screen.dart`, `lib/offres/offre_service.dart` → `GET`, `PUT` et `DELETE /api/organisation/offres/{id}` |

Le profil développeur permet de modifier le titre et la ville, choisir jusqu'à cinq langages sans doublons, gérer les compétences sous forme de puces et enregistrer une biographie limitée à 500 caractères. Les formulaires d'offres valident les champs obligatoires et permettent de publier, modifier et supprimer une offre avec confirmation. Les erreurs API et les états de chargement et de liste vide sont affichés dans l'application.

L'espace développeur comprend également le tableau de bord, les offres, le suivi des candidatures, la messagerie et les notifications. L'espace organisation permet de gérer les offres et candidatures, rechercher des développeurs et consulter son tableau de bord.

## Organisation du code

- `lib/core/` : client HTTP (`api_client.dart`, jeton Bearer, gestion des erreurs et méthodes GET/POST/PUT/DELETE), validation (`validators.dart`), lecture du JWT (`jwt.dart`), URL de l'API (`config.dart`).
- `lib/auth/` : service d'authentification (`auth_service.dart`), stockage sécurisé du jeton avec `flutter_secure_storage` (`token_storage.dart`), état de la session (`auth_controller.dart`).
- `lib/profile/` et `lib/offres/` : services API et modèles pour le profil développeur et les offres d'emploi.
- `lib/screens/` : connexion, inscriptions, profils développeur, gestion des offres et espaces développeur et organisation.
- `lib/app.dart` : navigation protégée et redirection selon le rôle.
- `test/` : tests automatisés (validation, service API, session JWT, écrans).
- `TESTS_EMULATEUR.md` : scénarios de test manuels sur émulateur Android.

## Lancer l'application

Prérequis : [Flutter](https://docs.flutter.dev/get-started/install) (avec Android Studio, le SDK Android et un émulateur), et le backend démarré (voir le `README.md` à la racine).

**Méthode rapide (Windows)** : dans un terminal ouvert dans le dossier `mobile` (jamais par double-clic), lancez le script qui fait les étapes 1 à 3 ci-dessous automatiquement :

    powershell -ExecutionPolicy Bypass -File .\setup_android.ps1 -Flutter "C:\chemin\vers\flutter\bin\flutter.bat"

(si la commande `flutter` est dans le PATH, l'option `-Flutter` est inutile). Sinon, suivez les étapes manuelles :

1. **Générer les fichiers Android** (une seule fois, depuis le dossier `mobile`) :

       cd mobile
       flutter create --platforms=android --org com.devondeck --project-name devondeck_mobile .

   Cette commande ajoute le dossier `android/` sans écraser `lib/` ni `pubspec.yaml`. Si elle crée `test/widget_test.dart`, supprimez ce fichier (il appartient à l'exemple « compteur » de Flutter).

2. **Autoriser le réseau** dans `android/app/src/main/AndroidManifest.xml` :
   - ajouter, juste avant la balise `<application` :

         <uses-permission android:name="android.permission.INTERNET"/>

   - ajouter dans la balise `<application` l'attribut (HTTP non chiffré, réservé au développement) :

         android:usesCleartextTraffic="true"

3. **Installer les dépendances et vérifier le code** :

       flutter pub get
       flutter analyze
       flutter test

4. **Démarrer le backend** (`cd backend` puis `mvn spring-boot:run`), puis **lancer l'application** sur l'émulateur :

       flutter run

Dans un navigateur, l'application utilise `http://localhost:8080`. L'émulateur Android voit le `localhost` de l'ordinateur à l'adresse `10.0.2.2` : c'est l'URL utilisée par défaut (`http://10.0.2.2:8080`). Pour un téléphone réel (même réseau Wi-Fi que l'ordinateur) ou une autre URL :

    flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080

## Sécurité

- Le jeton JWT est stocké dans le stockage chiffré de l'appareil (`flutter_secure_storage`), jamais en clair.
- Chaque requête protégée envoie `Authorization: Bearer <jeton>`.
- Au démarrage, un jeton expiré est supprimé et l'utilisateur revient à la page d'accueil. Si le serveur répond 401 (jeton expiré ou révoqué), la session est fermée automatiquement.
- À la déconnexion, le jeton est révoqué côté serveur (`POST /api/auth/logout`) puis supprimé de l'appareil ; si le serveur est injoignable, la déconnexion locale a quand même lieu.
- `usesCleartextTraffic` n'est destiné qu'au développement : en production, utilisez une API en HTTPS et retirez cet attribut.
