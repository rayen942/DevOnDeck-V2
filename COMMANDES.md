# Commandes d'exécution - DevOnDeck

## Lancement le plus simple

Une seule commande pour préparer puis lancer l'API, le frontend et l'application mobile :

```powershell
.\start.ps1 -Setup
```

Aux lancements suivants :

```powershell
.\start.ps1
```

Pour démarrer un seul composant :

```powershell
.\start.ps1 -Target Backend
.\start.ps1 -Target Web
.\start.ps1 -Target Mobile
```

Ce guide rassemble les commandes nécessaires pour démarrer, tester, compiler et arrêter DevOnDeck sous Windows.

Toutes les commandes sont exécutées depuis **PowerShell** ouvert à la racine du projet, sauf indication contraire :

```powershell
Set-Location "C:\Users\ghazi\Desktop\devondeck-platforme-Finale"
```

## Prérequis

- Java 17 ou supérieur
- Maven
- PostgreSQL
- Node.js et npm
- Flutter SDK
- Android Studio avec SDK Android et émulateur

Vérifier les outils installés :

```powershell
java -version
mvn -version
psql --version
node --version
npm --version
flutter --version
flutter doctor
```

## 1. Installation initiale

### Backend

```powershell
cd .\backend
mvn clean
```

### Frontend

```powershell
cd ..\frontend
npm install
```

Revenir ensuite à la racine :

```powershell
cd ..
```

### Application mobile

```powershell
cd .\mobile
flutter pub get
flutter doctor
```

Préparer une fois Android :

```powershell
powershell -ExecutionPolicy Bypass -File .\setup_android.ps1
```

Si Flutter n'est pas dans le `PATH`, indiquer son exécutable :

```powershell
powershell -ExecutionPolicy Bypass -File .\setup_android.ps1 -Flutter "C:\chemin\vers\flutter\bin\flutter.bat"
```

Revenir à la racine :

```powershell
cd ..
```

## 2. Base de données PostgreSQL

Démarrer PostgreSQL avec le gestionnaire Windows ou le service PostgreSQL. Vérifier la connexion :

```powershell
psql -U postgres -c "SELECT 1;"
```

Créer la base si elle n'existe pas :

```powershell
psql -U postgres -c 'CREATE DATABASE "DevonDeck";'
```

Par défaut, l'application utilise :

- URL : `jdbc:postgresql://localhost:5432/DevonDeck`
- Utilisateur : `postgres`
- Mot de passe : valeur de `DB_PASSWORD`

Définir le mot de passe dans le terminal du backend :

```powershell
$env:DB_PASSWORD = "votre-mot-de-passe-local"
```

Supprimer la base pour repartir d'une installation propre :

```powershell
psql -U postgres -c 'DROP DATABASE IF EXISTS "DevonDeck";'
psql -U postgres -c 'CREATE DATABASE "DevonDeck";'
```

Les migrations Flyway sont appliquées automatiquement au démarrage du backend.

## 3. Variables d'environnement

Variables disponibles pour le backend :

```powershell
$env:DB_URL = "jdbc:postgresql://localhost:5432/DevonDeck"
$env:DB_USERNAME = "postgres"
$env:DB_PASSWORD = "votre-mot-de-passe-local"
$env:JWT_SECRET = "MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWY="
$env:JWT_EXPIRATION_SECONDS = "3600"
$env:FRONTEND_ORIGIN = "http://localhost:5173"
```

Ne commitez jamais les mots de passe ni les clés de production.

Pour le frontend, utiliser `frontend/.env.example` comme modèle :

```powershell
Copy-Item .\frontend\.env.example .\frontend\.env
```

L'URL de l'API est configurée par `VITE_API_BASE_URL`.

Pour activer les notifications Firebase côté backend, définir le chemin du compte de service Firebase Admin dans le même terminal que le backend :

```powershell
$env:FIREBASE_CREDENTIALS_PATH = (Resolve-Path ".\mobile\Firebase\firebase-adminsdk.json").Path
```

Le fichier `mobile/android/app/google-services.json` concerne uniquement le client Android. Il ne remplace pas le compte de service Firebase Admin.

## 4. Démarrage complet

Ouvrir trois terminaux PowerShell à la racine du projet.

### Terminal 1 : API Spring Boot

```powershell
cd .\backend
$env:DB_PASSWORD = "votre-mot-de-passe-local"
mvn spring-boot:run
```

L'API démarre sur `http://localhost:8080`.

Alternative avec Maven Wrapper si disponible :

```powershell
cd .\backend
.\mvnw.cmd spring-boot:run
```

Alternative en exécutant le JAR construit :

```powershell
cd .\backend
mvn package
java -jar .\target\devondeck-api-0.1.0.jar
```

### Terminal 2 : interface web

```powershell
cd .\frontend
npm install
npm run dev
```

Le site démarre sur `http://localhost:5173`.

Pour le réseau local :

```powershell
npm run dev -- --host
```

### Terminal 3 : application mobile

Démarrer l'émulateur Android depuis Android Studio, puis :

```powershell
cd .\mobile
flutter devices
flutter run
```

Dans l'émulateur Android, `localhost` désigne l'émulateur. L'application utilise donc par défaut `http://10.0.2.2:8080`.

Téléphone physique connecté au même réseau Wi-Fi :

```powershell
cd .\mobile
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080
```

Remplacer `192.168.1.20` par l'adresse IPv4 de l'ordinateur :

```powershell
ipconfig
```

Choisir un appareil précis :

```powershell
flutter devices
flutter run -d <ID_APPAREIL>
```

## 5. Tests

### Tests backend

```powershell
cd .\backend
mvn test
```

Nettoyer puis relancer tous les tests :

```powershell
cd .\backend
mvn clean test
```

Compiler et empaqueter sans lancer les tests :

```powershell
cd .\backend
mvn package -DskipTests
```

### Tests frontend

Le projet frontend ne fournit actuellement aucun script npm de test.

### Vérifications frontend

```powershell
cd .\frontend
npm run build
npm run preview
```

La prévisualisation est généralement disponible sur `http://localhost:4173`.

### Tests mobile

```powershell
cd .\mobile
flutter pub get
flutter analyze
flutter test
```

Exécuter un fichier de test précis :

```powershell
flutter test test\profile_offres_screens_test.dart
```

Compiler l'application mobile :

```powershell
cd .\mobile
flutter build apk
```

L'APK est généré dans `mobile\build\app\outputs\flutter-apk\app-debug.apk`.

Compiler une APK de release :

```powershell
flutter build apk --release
```

## 6. Arrêter les applications

Dans chaque terminal utilisé par l'API, Vite ou Flutter, appuyer sur :

```text
Ctrl+C
```

Arrêter PostgreSQL avec le gestionnaire de services Windows ou le terminal d'administration PostgreSQL.

## 7. Dépannage rapide

### Port déjà utilisé

API Spring Boot sur un autre port :

```powershell
cd .\backend
mvn spring-boot:run "-Dspring-boot.run.arguments=--server.port=8081"
```

Lancer ensuite Flutter avec :

```powershell
cd .\mobile
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8081
```

### Erreur de connexion PostgreSQL

Vérifier que PostgreSQL est démarré :

```powershell
Get-Service -Name *postgres*
psql -U postgres -h localhost -d DevonDeck -c "SELECT 1;"
```

Puis vérifier que `DB_PASSWORD`, `DB_USERNAME` et `DB_URL` sont définis dans le terminal du backend.

### Aucune commande Flutter reconnue

Ajouter temporairement Flutter au `PATH` :

```powershell
$env:Path += ";C:\chemin\vers\flutter\bin"
flutter doctor
```

### Android affichant une erreur réseau

Vérifier :

- que le backend est démarré ;
- que `android/app/src/main/AndroidManifest.xml` contient `android.permission.INTERNET` ;
- que `android:usesCleartextTraffic="true"` est présent en développement ;
- que l'émulateur utilise `10.0.2.2:8080` ;
- qu'un téléphone réel utilise l'adresse IPv4 de l'ordinateur.
