# DevOnDeck

DevOnDeck met en relation des développeurs et des organisations autour de profils professionnels, d'offres d'emploi et de candidatures. Le projet comprend un site React, une API Spring Boot, une base PostgreSQL et une application Flutter. Le Web et le Mobile utilisent la même API et les mêmes règles métier.

## Fonctionnalités

### Développeur

- Créer un compte et se connecter avec une session JWT.
- Créer et modifier son profil : titre, ville, langages, compétences, biographie, liens professionnels et CV PDF.
- Consulter les offres publiées et suivre ses candidatures et leurs statuts.
- Consulter les messages et notifications reçus.
- Voir la progression de complétion de son profil et ses messages non lus dans le tableau de bord.

### Organisation

- Créer un compte, se connecter et gérer les informations de l'organisation.
- Publier, modifier et supprimer des offres.
- Rechercher et filtrer les développeurs par texte, langages et frameworks; comparer les profils aux compétences d'une offre.
- Consulter les candidatures reçues et mettre à jour leur statut.
- Contacter des développeurs par message et consulter les indicateurs du tableau de bord.

### Applications

- **Web** : interface React avec navigation protégée selon le rôle.
- **Mobile** : application Flutter indépendante du site, avec des espaces dédiés aux développeurs et aux organisations.
- **Backend** : API REST Spring Boot, authentification JWT, autorisations par rôle et notifications Firebase facultatives.
- **Données** : PostgreSQL, schéma versionné par migrations Flyway.

## Prérequis

- Node.js et npm.
- Java 17 ou version supérieure et Maven.
- PostgreSQL.
- Flutter 3.47 ou version supérieure et Android Studio (uniquement pour l'application mobile).

## Commandes d'exécution

Toutes les commandes d'installation, de démarrage, de test, de compilation et d'arrêt sont réunies dans [COMMANDES.md](./COMMANDES.md).

### Lancement rapide sous Windows

Préparer les dépendances et la plateforme Android :

```powershell
.\setup.ps1
```

Puis démarrer les trois applications dans des terminaux séparés :

```powershell
.\start.ps1
```

Le démarrage combiné peut aussi lancer la préparation au préalable :

```powershell
.\start.ps1 -Setup
```

Pour démarrer un seul composant :

```powershell
.\start.ps1 -Target Backend
.\start.ps1 -Target Web
.\start.ps1 -Target Mobile
```

## Démarrage

### Base de données

Démarrer PostgreSQL. La base par défaut est `DevonDeck`, à l'adresse `localhost:5432`. Si elle n'existe pas, `start.ps1` essaie de la créer; sinon, l'application réutilise la base existante. Pour la créer manuellement lors d'une première installation :

```sh
psql -U postgres -c 'CREATE DATABASE "DevonDeck";'
```

Définir `DB_PASSWORD` dans l'environnement avant de démarrer l'API si PostgreSQL exige un mot de passe; `start.ps1` peut aussi demander le mot de passe de façon interactive.

Dans PowerShell, définissez-la dans le même terminal que celui utilisé pour démarrer l'API :

```powershell
$env:DB_PASSWORD = "votre-mot-de-passe-local"
```

Flyway applique les migrations au démarrage de l'API et Hibernate valide le schéma. Les données résident dans PostgreSQL, indépendamment des dossiers de build du projet. Ne supprimez pas la base ou le répertoire de données PostgreSQL pour nettoyer les fichiers du projet. Avant de mettre à niveau une base existante, effectuez une sauvegarde et vérifiez l'historique Flyway : la migration `V11__remove_job_applications.sql` supprime la table historique `job_application`, recréée par la migration V15. Pour créer une sauvegarde :

```powershell
pg_dump -U postgres -h localhost -d DevonDeck -F c -f DevonDeck-backup.dump
```

### Démarrer les composants manuellement

Dans un terminal, démarrer l'API :

```sh
cd backend
mvn spring-boot:run
```

L'API utilise par défaut `jdbc:postgresql://localhost:5432/DevonDeck`.

Dans un autre terminal, depuis la racine du projet, démarrer le site Web :

```sh
cd frontend
npm install
npm run dev
```

Vite démarre par défaut sur `http://localhost:5173`; l'API est disponible sur `http://localhost:8080`.

Dans un autre terminal, depuis la racine du projet, démarrer l'application Flutter :

```powershell
cd mobile
flutter pub get
flutter devices
flutter run
```

`flutter devices` permet de vérifier les appareils disponibles. L'émulateur Android utilise `http://10.0.2.2:8080` pour accéder à l'API du backend.

Dans Chrome, l'application utilise automatiquement `http://localhost:8080`. Le script `.\start.ps1 -Target Mobile` choisit l'adresse selon la plateforme Flutter et transmet le port sélectionné avec `-ApiPort` (8080 par défaut).

Pour lancer Flutter sur un appareil précis :

```powershell
flutter run -d <ID_APPAREIL>
```

Pour un téléphone physique ou une autre URL de l'API, remplacez l'adresse IPv4 ci-dessous :

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080
```

Sous Windows, l'application mobile peut aussi être démarrée avec le script du projet :

```powershell
.\start.ps1 -Target Mobile
```

## Configuration

Le backend accepte les variables d'environnement suivantes :

| Variable | Utilisation |
| --- | --- |
| `DB_URL` | URL JDBC PostgreSQL. |
| `DB_USERNAME` | Nom d'utilisateur PostgreSQL. |
| `DB_PASSWORD` | Mot de passe PostgreSQL. |
| `JWT_SECRET` | Clé JWT encodée en Base64; au moins 32 octets une fois décodée. |
| `JWT_EXPIRATION_SECONDS` | Durée de validité du jeton en secondes (3600 par défaut). |
| `FRONTEND_ORIGIN` | Origine autorisée par CORS (`http://localhost:5173` par défaut). |
| `LOCAL_DEV_CORS_ORIGIN_PATTERNS` | Origines locales autorisées par CORS pour le développement (`http://localhost:*` et `http://127.0.0.1:*` par défaut). |
| `FIREBASE_CREDENTIALS_PATH` | Chemin vers le fichier JSON du compte de service Firebase Admin. Facultatif; sans lui, l'envoi des notifications push par le backend est désactivé. |

Ne placez pas de mots de passe ni de clés de production dans le dépôt. Remplacez la clé JWT de développement avant tout déploiement.

Pour Android, le fichier de configuration Firebase de l'application doit se trouver dans `mobile/android/app/google-services.json` et correspondre à l'identifiant `com.example.devondeck_mobile`. Ce fichier configure le client mobile; ce n'est pas le compte de service requis par le backend. Pour activer l'envoi push, définissez `FIREBASE_CREDENTIALS_PATH` vers le JSON du compte de service Firebase Admin et ne commitez pas ce dernier.

Depuis la racine du projet, configurez le chemin et démarrez l'API dans le même terminal PowerShell :

```powershell
$serviceAccount = @(Get-ChildItem .\mobile\Firebase -Filter '*firebase-adminsdk*.json' -File)
if ($serviceAccount.Count -ne 1) { throw "Un seul compte de service Firebase Admin est attendu." }
$env:FIREBASE_CREDENTIALS_PATH = $serviceAccount[0].FullName
Set-Location .\backend
mvn spring-boot:run
```

Pour le frontend, `VITE_API_BASE_URL` permet de configurer l'URL de l'API (par défaut `http://localhost:8080`). Un exemple de configuration est disponible dans `frontend/.env.example`.

## Navigation Web

| Route | Fonction |
| --- | --- |
| `/` | Accueil |
| `/developpeur/connexion` | Connexion développeur |
| `/developpeur/inscription` | Inscription développeur |
| `/developpeur/profil` | Profil du développeur connecté |
| `/developpeur/profil/creation` | Création du profil |
| `/developpeur/offres` | Consultation des offres |
| `/developpeur/candidatures` | Suivi des candidatures |
| `/developpeur/messages` | Messages et notifications |
| `/developpeur/dashboard` | Tableau de bord développeur |
| `/organisation/connexion` | Connexion organisation |
| `/organisation/inscription` | Inscription organisation |
| `/organisation/offres` | Gestion des offres |
| `/organisation/candidatures` | Gestion des candidatures reçues |
| `/organisation/developpeurs` | Recherche, filtres et matching de développeurs |
| `/organisation/dashboard` | Tableau de bord organisation |

Les routes de profil, d'offres, de candidatures, de messages et de tableaux de bord sont protégées selon le rôle connecté. Toute route Web inconnue redirige vers l'accueil.

## Principaux endpoints de l'API

Toutes les routes protégées nécessitent un jeton Bearer dans l'en-tête `Authorization`.

### Authentification et comptes

- `POST /api/developers/register` et `POST /api/developers/login`
- `GET /api/developers/me` et `PUT /api/developers/me`
- `POST /api/organisations/register` et `POST /api/organisations/login`
- `GET /api/organisation/session` et `PUT /api/organisation/session`
- `GET /api/auth/me`, `POST /api/auth/refresh` et `POST /api/auth/logout`

### Recherche et matching

- `GET /api/developers` : liste paginée filtrable avec `q`, `languages`, `frameworks`, `offerId`, `sort`, `page` et `size`.
- `GET /api/organisation/offres/{id}/matching` : développeurs correspondants à une offre, avec pagination. Réservé à l'organisation propriétaire.

### Profils développeur

- `/api/profiles` : création et consultation/modification du profil.
- `/api/profiles/{id}/bio` : consultation et mise à jour de la biographie.
- `/api/profiles/{id}/languages` : consultation et mise à jour des langages.
- `/api/profiles/{id}/skills` : consultation, ajout et suppression des compétences.
- `/api/profiles/{id}/cv` : ajout, téléchargement et suppression du CV PDF.

### Offres d'emploi

Les routes `/api/organisation/offres` sont réservées à l'organisation connectée :

- `GET` : lister ses offres.
- `POST` : publier une offre. Le titre, la description et les compétences sont requis; la ville et le secteur sont facultatifs.
- `PUT /api/organisation/offres/{id}` : modifier une offre.
- `DELETE /api/organisation/offres/{id}` : supprimer une offre.
- La page de gestion des offres est accessible sur `/organisation/offres`.

Les développeurs authentifiés peuvent consulter toutes les offres publiées :

- `GET /api/developer/offers` : lister les offres de toutes les organisations, de la plus récente à la plus ancienne.
- La page développeur est accessible sur `/developpeur/offres`.

### Candidatures

- `GET /api/developer/applications` : consulter les candidatures du développeur authentifié, les plus récentes d'abord.
- `GET /api/organisation/applications` : consulter les candidatures reçues sur les offres de l'organisation authentifiée, avec les coordonnées du développeur.
- `POST /api/developer/applications` : postuler à une offre avec `{"jobOfferId": 1}`. Une candidature commence au statut `PENDING`; une seconde candidature à la même offre renvoie `409`.
- `PUT /api/organisation/applications/{id}/status` : mettre à jour le statut d'une candidature liée à une offre de l'organisation connectée. Body : `{"status":"ACCEPTED"}`; valeurs possibles : `PENDING`, `ACCEPTED`, `REJECTED`.
- Le bouton de candidature est disponible dans la liste des offres; le suivi développeur est accessible sur `/developpeur/candidatures` et la gestion organisation sur `/organisation/candidatures`.

### Tableaux de bord

- `GET /api/organization/dashboard` : statistiques de l'organisation connectée (`publishedOffers`, `messagesSent`, `candidatesContacted`).
- `GET /api/developer/dashboard` : complétion du profil (`profileCompletionPercentage`, sur 10 critères) et nombre de messages non lus (`unreadMessages`).
- Les pages protégées sont accessibles sur `/organisation/dashboard` et `/developpeur/dashboard`.

### Messages aux candidats

- `POST /api/messages` : envoyer un message à un développeur. Cette route est réservée aux organisations authentifiées et reçoit `recipientDeveloperId` et `content`.
- `GET /api/messages/received` : consulter les messages reçus par le développeur authentifié.

### Notifications

- `GET /api/notifications` : consulter les notifications du développeur authentifié, les plus récentes d'abord.
- `PUT /api/notifications/{id}/read` : marquer comme lue une notification appartenant au développeur authentifié.
- L'envoi d'un message crée automatiquement une notification de type `MESSAGE` pour le candidat.
- `POST /api/devices` : enregistrer un jeton d'appareil pour les notifications push Firebase.

## Tests et build

Les commandes sont lancées depuis le dossier de chaque application.

| Application | Tests / analyse | Build |
| --- | --- | --- |
| Backend | `mvn test` | `mvn package` |
| Frontend | `node --test .\tests\developerDirectory.test.mjs` | `npm run build` |
| Mobile | `flutter analyze` et `flutter test` | `flutter build apk --debug` |

Le guide [COMMANDES.md](./COMMANDES.md) regroupe les commandes d'installation, de démarrage, de test et de build sous Windows.

## Application mobile

L'application Flutter (`mobile/`) utilise les mêmes comptes, API et base de données que le Web. Sa barre de navigation expose :

- **Développeur** : espace d'accueil, offres, candidatures, messages/notifications et profil.
- **Organisation** : espace d'accueil, tableau de bord, offres, candidatures et recherche de développeurs.

L'application permet également la gestion du profil développeur, la publication et la gestion des offres, le matching, les candidatures et les notifications push. Les notifications push sont facultatives et nécessitent une configuration Firebase. Les détails de lancement Android, les URL réseau et les scénarios manuels sont dans [mobile/README.md](./mobile/README.md) et [mobile/TESTS_EMULATEUR.md](./mobile/TESTS_EMULATEUR.md).

## Structure du projet

- `backend/src/main/java/com/devondeck/api/` : code Spring organisé par domaine (`auth`, `developer`, `organisation`, `joboffer`, `application`, `message`, `notification`, `dashboard`, `security`).
- `backend/src/main/resources/db/migration/` : migrations SQL versionnées par Flyway.
- `backend/src/test/` : tests d'API et de services.
- `frontend/src/features/` : pages et services Web groupés par fonctionnalité.
- `frontend/src/pages/` : pages de profil et de recherche de développeurs.
- `frontend/src/services/` et `frontend/src/shared/` : accès API, composants, hooks, options et utilitaires partagés.
- `mobile/lib/` : application Flutter; services rangés par domaine et interfaces dans `screens/` et `widgets/`.
- `mobile/test/` : tests automatisés Flutter.
- `setup.ps1` et `start.ps1` : préparation et démarrage local sous Windows.
