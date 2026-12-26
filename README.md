# Gestion des emplois du temps (Team 45)

Application mobile Flutter pour la gestion et la consultation des emplois du temps (FSO - Oujda).

## Équipe (Team 45)
- Mahassin Aissi
- Mustapha Kasmi

Sujet: **Gestion des emplois du temps**

Filière : **Informatique Appliquée - Développement Mobile**

## Fonctionnalités
- Connexion locale (comptes de démonstration)
- Rôles: Administrateur, Enseignant, Étudiant
- Administrateur:
  - gestion des groupes
  - gestion des matières
  - gestion des salles
  - gestion des enseignants
  - gestion des séances (emploi du temps)
  - détection de conflits (salle / enseignant / groupe)
- Enseignant:
  - consultation de son emploi du temps par jour
- Étudiant:
  - consultation de l'emploi du temps de son groupe (vue jour / semaine)
- Détails d'une séance (matière, enseignant, salle, groupe, horaire)

## Technologies
- Flutter (stable) / Dart 3
- SQLite local (`sqflite`)
- Gestion d'état: `Provider`
- Packages: provider, sqflite, path, intl, uuid, shared_preferences, flutter_dotenv

## Architecture
```text
lib/
  core/
    constants/
    db/
    theme/
    utils/
  data/
    datasources/
    models/
    repositories/
  domain/
    entities/
    repositories/
  presentation/
    providers/
    screens/
    widgets/
```

## Installation
1. Installer Flutter (stable) et Dart 3.
2. Cloner le dépôt:
   ```bash
   git clone <url-du-repo>
   cd emploi_du_temps
   ```
3. Installer les dépendances:
   ```bash
   flutter pub get
   ```
4. Lancer l'application:
   ```bash
   flutter run
   ```

## Comptes de démonstration
- Admin: `admin@fso.ma` / `admin123`
- Enseignant: `omar.benali@fso.ma` / `ens123`
- Enseignant: `sara.elamrani@fso.ma` / `ens123`
- Étudiant: `mahassin@etu.fso.ma` / `etu123`
- Étudiant: `mustapha@etu.fso.ma` / `etu123`

## Générer un APK
```bash
flutter build apk --release
```
Le fichier APK sera généré dans `build/app/outputs/flutter-apk/app-release.apk`.

## Captures d'écran

| Connexion | Tableau de bord (Admin) | Gestion des séances |
|---|---|---|
| ![Connexion](docs/screenshots/01-login.png) | ![Admin](docs/screenshots/02-admin-dashboard.png) | ![Séances](docs/screenshots/03-admin-seances.png) |

| Emploi du temps (Étudiant) | Emploi du temps (Enseignant) | Profil (caméra) |
|---|---|---|
| ![Étudiant](docs/screenshots/04-etudiant-emploi.png) | ![Enseignant](docs/screenshots/05-enseignant-emploi.png) | ![Profil](docs/screenshots/06-profil-camera.png) |

## Remarques
- Les données sont locales (SQLite) et fictives.
- Le fichier `.env` est ignoré par Git (voir `.env.example`).
- La page Profil permet d'ajouter une photo (caméra ou galerie) enregistrée localement sur l'appareil.

## APK (test)
- APK debug généré par GitHub Actions (artifact du workflow Build APK): https://github.com/Maho0Raga/gestion-emplois-temps-fso-team45/actions/workflows/build-apk.yml
- Le fichier APK local (si téléchargé) peut être placé dans `docs/app-debug.apk`.

## Dépôt GitHub
- https://github.com/Maho0Raga/gestion-emplois-temps-fso-team45

