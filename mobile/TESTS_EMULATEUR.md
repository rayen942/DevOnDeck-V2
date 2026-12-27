# Tests sur émulateur Android

Prérequis : backend démarré, application lancée avec `flutter run` sur l'émulateur (voir `README.md`).
Utilisez des adresses e-mail neuves à chaque essai (ou une base vierge) : un e-mail ne peut être inscrit qu'une fois par type de compte.

## US 1 – Inscription développeur

| # | Scénario | Étapes | Résultat attendu |
|---|---|---|---|
| 1.1 | Inscription valide | Page d'accueil → « Je suis développeur » → remplir tous les champs (e-mail neuf, mot de passe de 8 caractères ou plus identique dans les deux champs), cocher les conditions → « Créer mon compte » | Écran « Inscription réussie » ; le bouton « Se connecter » ramène à la connexion |
| 1.2 | E-mail déjà utilisé | Refaire l'inscription avec le même e-mail | Bandeau rouge « Un compte existe déjà avec cet e-mail. » ; aucun écran de succès |
| 1.3 | Champs obligatoires | Appuyer sur « Créer mon compte » formulaire vide | Messages d'erreur sous chaque champ obligatoire |
| 1.4 | Mot de passe invalide | Mot de passe de 5 caractères, ou deux mots de passe différents | « Le mot de passe doit contenir au moins 8 caractères. » / « Les mots de passe ne correspondent pas. » |
| 1.5 | API arrêtée | Arrêter le backend puis valider un formulaire correct | Bandeau « Impossible de contacter le serveur… » |

## US 2 – Inscription organisation

| # | Scénario | Étapes | Résultat attendu |
|---|---|---|---|
| 2.1 | Inscription valide | Page d'accueil → « Je suis une organisation » → remplir (raison sociale, secteur, e-mail neuf, mot de passe) et cocher les conditions | Écran « Inscription réussie » |
| 2.2 | E-mail déjà utilisé | Refaire l'inscription avec le même e-mail | Bandeau rouge « Un compte existe déjà avec cet e-mail. » |
| 2.3 | Champs obligatoires | Valider le formulaire vide | Erreurs sur raison sociale, secteur, e-mail, mot de passe, conditions |
| 2.4 | Site web invalide | Saisir `www.exemple.com` (sans `https://`) | « Saisissez une adresse valide commençant par http:// ou https://. » |

## US 3 – Connexion

| # | Scénario | Étapes | Résultat attendu |
|---|---|---|---|
| 3.1 | Développeur valide | Accueil → « Se connecter », onglet « Développeur », saisir un compte développeur existant | Redirection vers « Espace développeur » avec l'e-mail affiché |
| 3.2 | Organisation valide | Choisir « Organisation », saisir un compte organisation existant | Redirection vers « Espace organisation » |
| 3.3 | Identifiants invalides | Mauvais mot de passe | Bandeau « E-mail ou mot de passe incorrect. » ; on reste sur la connexion |
| 3.4 | Mauvais type de compte | Compte développeur avec « Organisation » sélectionné | Bandeau « E-mail ou mot de passe incorrect. » |
| 3.5 | Session conservée | Se connecter, fermer complètement l'application, la relancer | Retour direct dans l'espace (sans reconnexion) |
| 3.6 | Jeton expiré | Se connecter, attendre l'expiration du jeton (1 h par défaut ; pour tester plus vite, démarrer le backend avec `JWT_EXPIRATION_SECONDS=60`), puis relancer l'application | Écran de connexion |
| 3.7 | Jeton révoqué | Se connecter sur l'émulateur, déconnecter la session depuis un autre client avec le même jeton, puis relancer l'espace | Retour automatique à la connexion (401) |

## US 4 – Déconnexion

| # | Scénario | Étapes | Résultat attendu |
|---|---|---|---|
| 4.1 | Déconnexion | Se connecter, appuyer sur « Déconnexion » (en haut à droite) | Retour à la page d'accueil |
| 4.2 | Bouton retour | Après la déconnexion, appuyer sur « Retour » d'Android | Pas de retour vers l'espace réservé (l'application se ferme) |
| 4.3 | Session supprimée | Après la déconnexion, relancer l'application | Écran de connexion |
| 4.4 | Serveur arrêté | Arrêter le backend, puis se déconnecter | Retour à la connexion quand même (déconnexion locale) |

## US-30 – Profil développeur

| # | Scénario | Étapes | Résultat attendu |
|---|---|---|---|
| 30.1 | Consultation et modification | Se connecter comme développeur → « Mon profil » → « Modifier mon profil » | Le titre et la ville existants sont préremplis ; les modifications sont enregistrées et affichées |
| 30.2 | Champs invalides | Effacer le titre ou saisir plus de 100 caractères, puis enregistrer | Le titre est obligatoire et limité à 100 caractères ; aucune requête invalide n'est envoyée |
| 30.3 | Création sans profil | Ouvrir l'écran de profil pour un compte sans profil, saisir un titre et une ville | Le profil est créé et affiché |

## US-31 – Langages, compétences et biographie

| # | Scénario | Étapes | Résultat attendu |
|---|---|---|---|
| 31.1 | Langages | Profil → « Langages principaux » ; sélectionner et enregistrer jusqu'à cinq langages | Le compteur affiche le nombre sélectionné sur 5 ; la sélection est conservée après rechargement |
| 31.2 | Sixième langage | Sélectionner cinq langages, puis essayer d'en sélectionner un sixième | Le sixième langage est refusé et un message explicatif s'affiche |
| 31.3 | Compétence en doublon | Ajouter une compétence, puis ajouter le même nom une seconde fois | L'API refuse le doublon et l'erreur est affichée |
| 31.4 | Ajouter et supprimer une puce | Ajouter une compétence, un framework ou une bibliothèque, puis supprimer une puce | L'élément apparaît dans la liste puis en est retiré |
| 31.5 | Biographie | Saisir et enregistrer 500 caractères, puis essayer de dépasser la limite | Jusqu'à 500 caractères sont acceptés ; le compteur est visible et la saisie est limitée |

## US-32 – Publication d'une offre

| # | Scénario | Étapes | Résultat attendu |
|---|---|---|---|
| 32.1 | Publication valide | Se connecter comme organisation → « Publier une offre » → saisir titre, description et au moins une compétence | L'offre est publiée et un message de succès s'affiche |
| 32.2 | Champs requis | Essayer de publier sans titre, description ou compétence | Des erreurs explicites s'affichent et l'offre n'est pas envoyée |
| 32.3 | API indisponible | Arrêter le backend puis publier un formulaire valide | Une erreur réseau est affichée, sans message de succès |

## US-33 – Gestion des offres

| # | Scénario | Étapes | Résultat attendu |
|---|---|---|---|
| 33.1 | Consultation | Organisation → « Mes offres » | Les offres de l'organisation sont listées ; un message dédié apparaît si la liste est vide |
| 33.2 | Modification | Choisir « Modifier » sur une offre | Le formulaire est prérempli ; les changements sont enregistrés et visibles dans la liste |
| 33.3 | Suppression annulée | Choisir « Supprimer », puis « Annuler » dans la confirmation | L'offre reste dans la liste |
| 33.4 | Suppression confirmée | Choisir « Supprimer », puis confirmer | L'offre est supprimée et un message de succès s'affiche |
| 33.5 | Erreur de chargement | Arrêter le backend puis ouvrir « Mes offres » | Un message d'erreur et une action « Réessayer » sont affichés |

Les tests automatisés (`flutter test`) couvrent les validations, les appels API et les principaux parcours des tâches US-30 à US-33, ainsi que l'authentification et la navigation protégée.
