# DevOnDeck

DevOnDeck est une plateforme de profils développeur et de publication d'offres d'emploi. Le projet comprend une interface React et une API Spring Boot connectée à PostgreSQL.

## Fonctionnalités

- Inscription et connexion des développeurs et des organisations.
- Profils développeur avec biographie, langages, compétences, liens professionnels et CV.
- Consultation et modification du profil d'une organisation.
- Publication, modification et suppression d'offres par les organisations.
- Authentification par jeton JWT et contrôle des accès.

## Prérequis

- Node.js et npm.
- Java 17 ou version supérieure et Maven.
- PostgreSQL.

## Démarrage

### 1. Créer la base de données

Démarrer PostgreSQL, puis créer la base `DevonDeck` :

```sh
psql -U postgres -c 'CREATE DATABASE "DevonDeck";'
```

Flyway applique automatiquement les migrations au démarrage de l'API.

### 2. Démarrer l'API

Dans un terminal, depuis la racine du projet :

```sh
cd backend
mvn spring-boot:run
```

L'API utilise par défaut `jdbc:postgresql://localhost:5432/DevonDeck`.

### 3. Démarrer l'interface web

Dans un autre terminal, depuis la racine du projet :

```sh
cd frontend
npm install
npm run dev
```

Vite démarre par défaut sur `http://localhost:5173`; l'API est disponible sur `http://localhost:8080`.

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

Ne placez pas de mots de passe ni de clés de production dans le dépôt. Remplacez la clé JWT de développement avant tout déploiement.

Pour le frontend, `VITE_API_BASE_URL` permet de configurer l'URL de l'API (par défaut `http://localhost:8080`). Un exemple de configuration est disponible dans `frontend/.env.example`.

## Routes de l'application

| Route | Fonction |
| --- | --- |
| `/` | Accueil |
| `/developpeur/connexion` | Connexion développeur |
| `/developpeur/inscription` | Inscription développeur |
| `/developpeur/profil` | Profil développeur connecté |
| `/developpeur/profil/creation` | Création du profil développeur |
| `/organisation/connexion` | Connexion organisation |
| `/organisation/inscription` | Inscription organisation |
| `/organisation/offres` | Gestion des offres par l'organisation connectée |

## Principaux endpoints de l'API

Toutes les routes protégées nécessitent un jeton Bearer dans l'en-tête `Authorization`.

### Authentification et comptes

- `POST /api/developers/register` et `POST /api/developers/login`
- `GET /api/developers/me` et `PUT /api/developers/me`
- `POST /api/organisations/register` et `POST /api/organisations/login`
- `GET /api/organisation/session` et `PUT /api/organisation/session`
- `GET /api/auth/me` et `POST /api/auth/logout`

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

## Tests et build

Tests backend :

```sh
cd backend
mvn test
```

Build frontend :

```sh
cd frontend
npm run build
```

## Structure du projet

- `frontend/src/features/` : fonctionnalités d'authentification, d'accueil et d'offres.
- `frontend/src/pages/` : pages de profil développeur.
- `frontend/src/shared/` : composants, données et styles partagés.
- `backend/src/main/java/com/devondeck/api/` : contrôleurs, services et modèles de l'API.
- `backend/src/main/resources/db/migration/` : migrations de base de données Flyway.
- `backend/src/test/` : tests backend.

## Fichiers concernés par les US-01 à US-03

Le code reste organisé par domaine et par fonctionnalité. Cette correspondance permet de retrouver les fichiers de chaque user story sans dupliquer les composants partagés ni déplacer les classes métier.

### US-01 — Inscription développeur

- Frontend : [formulaire](./frontend/src/features/auth/pages/SignupDeveloppeur.jsx) et appels API d'inscription [signupDeveloppeur](./frontend/src/features/auth/api/authService.js).
- Backend : modèle [Developer](./backend/src/main/java/com/devondeck/api/developer/Developer.java), dépôt [DeveloperRepository](./backend/src/main/java/com/devondeck/api/developer/DeveloperRepository.java), contrôleur et objets de requête/réponse dans `backend/src/main/java/com/devondeck/api/developer/` ; traitement dans [DeveloperService](./backend/src/main/java/com/devondeck/api/developer/DeveloperService.java).
- PostgreSQL et tests : [migration V1](./backend/src/main/resources/db/migration/V1__create_developers.sql) et [DeveloperRegistrationApiTest](./backend/src/test/java/com/devondeck/api/developer/DeveloperRegistrationApiTest.java) (création, validation, e-mail en doublon et mot de passe haché).

### US-02 — Inscription organisation

- Frontend : [formulaire](./frontend/src/features/auth/pages/SignupOrganisation.jsx) et appels API d'inscription [signupOrganisation](./frontend/src/features/auth/api/authService.js).
- Backend : modèle [Organisation](./backend/src/main/java/com/devondeck/api/organisation/Organisation.java), dépôt [OrganisationRepository](./backend/src/main/java/com/devondeck/api/organisation/OrganisationRepository.java), contrôleur et objets de requête/réponse dans `backend/src/main/java/com/devondeck/api/organisation/` ; traitement dans [OrganisationService](./backend/src/main/java/com/devondeck/api/organisation/OrganisationService.java).
- PostgreSQL et tests : [migration V2](./backend/src/main/resources/db/migration/V2__create_organisations.sql) et [OrganisationApiTest](./backend/src/test/java/com/devondeck/api/organisation/OrganisationApiTest.java) (inscription, validation, e-mail en doublon et mot de passe haché).

### US-03 — Connexion développeur

- Frontend : [formulaire de connexion](./frontend/src/features/auth/pages/LoginDeveloppeur.jsx) et méthode `loginDeveloppeur` dans [authService](./frontend/src/features/auth/api/authService.js).
- Backend : [AuthenticationController](./backend/src/main/java/com/devondeck/api/auth/AuthenticationController.java), [AuthenticationService](./backend/src/main/java/com/devondeck/api/auth/AuthenticationService.java), `LoginRequest` et `AuthenticationResponse` dans `backend/src/main/java/com/devondeck/api/auth/`.
- Tests : [DeveloperRegistrationApiTest](./backend/src/test/java/com/devondeck/api/developer/DeveloperRegistrationApiTest.java) couvre aussi la connexion développeur, le jeton Bearer et les identifiants invalides.

### Code partagé par ces user stories

- Validation frontend des e-mails et indicateur de robustesse du mot de passe : [validators.js](./frontend/src/shared/utils/validators.js). Chaque formulaire conserve ses validations propres.
- Champs, mise en page et gestion visuelle du mot de passe : `frontend/src/shared/components/ui/` et `frontend/src/shared/components/layout/`.
- Hachage BCrypt utilisé à l'inscription et à la connexion : [PasswordConfig](./backend/src/main/java/com/devondeck/api/config/PasswordConfig.java).
- La navigation vers les pages d'inscription et de connexion est centralisée dans [AppRoutes](./frontend/src/routes/AppRoutes.jsx).
