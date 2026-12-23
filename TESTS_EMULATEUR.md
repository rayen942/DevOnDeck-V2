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

Les tests automatisés (`flutter test`) couvrent les mêmes règles de validation, les appels API, la gestion du jeton et la navigation protégée, sans émulateur.
