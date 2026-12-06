# DevOnDeck – Accueil et authentification développeur / organisation

Frontend React + Vite + Tailwind CSS, avec API Spring Boot et PostgreSQL pour les inscriptions et connexions développeur / organisation.

## Lancer le projet
Depuis le dossier `frontend` :

    cd frontend
    npm install
    npm run dev

## Lancer l'API
Prérequis : Java 17+, Maven et PostgreSQL installé et démarré.

Créer la base de données `DevonDeck` avec `psql` (les guillemets préservent les majuscules) :

    psql -U postgres -c 'CREATE DATABASE "DevonDeck";'

Les paramètres PostgreSQL et la clé JWT de développement ont des valeurs locales par défaut. Démarrer l'API :
"D:\devondeck-platforme"
    cd backend
    mvn spring-boot:run

L'API se connecte par défaut à `jdbc:postgresql://localhost:5432/DevonDeck`. Flyway crée les tables nécessaires au premier démarrage. Pour une autre configuration, les variables `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `JWT_SECRET` (Base64, au moins 32 octets décodés) et `JWT_EXPIRATION_SECONDS` peuvent remplacer les valeurs locales par défaut. La clé JWT fournie par défaut est réservée au développement local : la remplacer hors développement. L'origine frontend autorisée par défaut est `http://localhost:5173` et peut être modifiée avec `FRONTEND_ORIGIN`.

L'URL de l'API côté Vite peut être remplacée avec `VITE_API_BASE_URL` (par défaut `http://localhost:8080`). Définir cette variable dans le dossier `frontend` avant de lancer Vite.

### Endpoints d'authentification
- `POST /api/developers/register` : inscription développeur (`prenom`, `nom`, `title`, `city`, `email`, `password`, `terms`); crée aussi son profil développeur.
- `GET /api/developers/me` : informations du compte développeur connecté, dont l'identifiant de son profil (`profileId`).
- `POST /api/developers/login` : connexion développeur.
- `POST /api/organisations/register` : inscription organisation (`raisonSociale`, `secteur`, `ville`, `siteWeb`, `email`, `password`, `confirmation`, `terms`).
- `POST /api/organisations/login` : connexion organisation.
- `GET /api/organisation/session` : informations du profil organisation, avec l'en-tête `Authorization: Bearer <token>`.
- `PUT /api/organisation/session` : modification de la raison sociale, du secteur, de la ville et du site web de l'organisation connectée; l'e-mail reste inchangé.
- `POST /api/auth/logout` : déconnexion et révocation du jeton courant, avec l'en-tête `Authorization: Bearer <token>`.
- `GET /api/auth/me` : vérification du jeton, avec l'en-tête `Authorization: Bearer <token>`.

### Endpoints Profil Développeur
- `GET /api/developers/me` et `PUT /api/developers/me` : consultation et modification des informations du compte développeur (`prenom`, `nom`, e-mail en lecture seule).
- `POST /api/profiles` : création du profil du développeur authentifié (`userId`, `title`, `city`).
- `GET /api/profiles/{id}` : consultation du profil (`title`, `city`, liens GitHub/LinkedIn, années d'expérience et indicateur de CV).
- `PUT /api/profiles/{id}` : modification du profil par son propriétaire (`title`, `city`, `githubUrl`, `linkedinUrl`, `experienceYears`).
- `PUT /api/profiles/{id}/cv` et `DELETE /api/profiles/{id}/cv` : ajout/remplacement et suppression du CV PDF (propriétaire uniquement, 5 Mo maximum).
- `GET /api/profiles/{id}/cv` : téléchargement du CV par son propriétaire ou une organisation connectée.
- `GET /api/profiles/{id}/bio` : consultation de la biographie.
- `PUT /api/profiles/{id}/bio` : mise à jour de la biographie (`bio` jusqu'à 500 caractères), JWT développeur propriétaire requis.
- `GET /api/profiles/{id}/languages` : liste des langages de programmation.
- `PUT /api/profiles/{id}/languages` : mise à jour des langages (`languages`, max 5, sans doublon), JWT développeur propriétaire requis.
- `GET /api/profiles/{id}/skills` : liste des compétences (`[{ id, name, type }]`).
- `PUT /api/profiles/{id}/skills` : ajout d'une compétence (`name`, `type` parmi `FRAMEWORK`, `BIBLIOTHEQUE`, `COMPETENCE`), JWT développeur propriétaire requis.
- `DELETE /api/profiles/{id}/skills/{skillId}` : suppression d'une compétence, JWT développeur propriétaire requis.

### Endpoints Offres de postes (organisation connectée, rôle `ORGANISATION`)
- `POST /api/organisation/offres` : publie une offre (`title`, `description`, `ville`, `skills`); `secteur` reste facultatif pour compatibilité avec les offres existantes — US-12.
- `GET /api/organisation/offres` : liste les offres de l'organisation connectée, les plus récentes d'abord — US-13.
- `PUT /api/organisation/offres/{id}` : modifie une offre de l'organisation connectée.
- `DELETE /api/organisation/offres/{id}` : supprime une offre (404 si elle n'existe pas ou appartient à une autre organisation) — US-14.

Code : `backend/src/main/java/com/devondeck/api/joboffer/`, migrations `V7__create_job_offer.sql` et `V9__add_job_offer_sector_and_city.sql`, tests `JobOfferApiTest`.
La migration `V11__remove_job_applications.sql` supprime la table et les données des anciennes candidatures.

Les e-mails sont normalisés et uniques par type de compte ; les mots de passe sont stockés avec BCrypt. Les connexions renvoient un jeton Bearer JWT valable une heure par défaut. Les écritures du profil exigent un JWT valide et vérifient le rôle et la propriété nécessaires. Les tests d'API se lancent avec `cd backend` puis `mvn test`.

## Routes
- `/` : page d'accueil
- `/developpeur/connexion` : `frontend/src/features/auth/pages/LoginDeveloppeur.jsx`
- `/developpeur/inscription` : `frontend/src/features/auth/pages/SignupDeveloppeur.jsx`
- `/developpeur/profil` : `frontend/src/pages/profil/ProfilDeveloppeur.jsx`
- `/developpeur/profil/creation` : `frontend/src/pages/profil/ProfilCreation.jsx`
- `/organisation/connexion` : `frontend/src/features/auth/pages/LoginOrganisation.jsx`
- `/organisation/inscription` : `frontend/src/features/auth/pages/SignupOrganisation.jsx`
- `/organisation/offres` : `frontend/src/features/offres/pages/OffresOrganisation.jsx` (réservée aux organisations connectées)

## Organisation du code
- `frontend/src/features/` : fonctionnalités `auth` et `home`, chacune regroupant ses pages et ses appels API
- `frontend/src/shared/` : composants réutilisables, validateurs et styles partagés
- `frontend/src/routes/` et `frontend/src/main.jsx` : routes et point d'entrée de l'application
- `backend/src/main/java/com/devondeck/api/auth/` : cas d'usage et endpoints d'authentification
- `backend/src/main/java/com/devondeck/api/security/` : filtres, JWT, contrôle d'accès et révocation des jetons
- `backend/src/main/java/com/devondeck/api/developer/` et `organisation/` : domaines, services, dépôts et endpoints métier
- `backend/src/main/java/com/devondeck/api/config/` : configuration transversale Spring
- `backend/src/main/resources/db/migration/` : migrations PostgreSQL Flyway
- `backend/src/test/` : tests de l'API
