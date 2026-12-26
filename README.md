# Gestion des emplois du temps (Team 45)

[![Télécharger l'APK](https://img.shields.io/badge/T%C3%A9l%C3%A9charger-APK%20Android-A45D45?style=for-the-badge)](https://github.com/Maho0Raga/gestion-emplois-temps-fso-team45/releases/download/v1.0.0/app-debug.apk)

Application mobile Flutter pour la gestion et la consultation des emplois du temps (FSO - Oujda).

## Équipe (Team 45)
- Mahassin Aissi
- Mustapha Kasmi

Sujet: **Gestion des emplois du temps**

Université : **Université Mohammed Premier (Oujda)** — Faculté des Sciences  
Filière : **Informatique Appliquée (IA)** — Semestres **S1, S3 et S5**, année 2026/2027  
Couleur principale : `#A45D45` avec le logo de l'université intégré à l'interface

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
  - consultation de ses séances de la semaine (cours communs au semestre et TD par groupe)
- Étudiant:
  - consultation de l'emploi du temps de son groupe, cours communs du semestre inclus (vue jour / semaine)
- Détails d'une séance (filière, semestre, matière, type Cours/TD/TP, enseignant, salle, groupe, horaire)

## Technologies
- Flutter (stable) / Dart 3
- SQLite local (`sqflite`)
- Gestion d'état: `Provider`
- Packages: provider, sqflite, sqflite_common_ffi (exécution Linux), path, intl, uuid, shared_preferences, flutter_dotenv, image_picker, path_provider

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
- Étudiant S5 (IA-S5-G1): `mahassin@etu.fso.ma` / `etu123`
- Étudiant S1 (IA-S1-G1): `yasmine@etu.fso.ma` / `etu123`
- Étudiant S3 (IA-S3-G1): `amine@etu.fso.ma` / `etu123`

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

## Données intégrées (FSO Oujda)
Les filières, semestres, modules, groupes, salles et horaires sont issus des emplois du temps officiels 2026/2027 de la Faculté des Sciences d'Oujda (filière Informatique Appliquée) :
- **S1** : Algèbre 1, Analyse 1, Algorithmique et programmation 1, Programmation Python, Architecture et fonctionnement des ordinateurs, Électronique numérique, MTU SoftSkills ; groupes IA-S1-G1/G2/G3.
- **S3** : Modélisation Objet UML, Structure des données en C, Programmation Web 2, Probabilités & statistiques, Système d'exploitation I, Recherche opérationnelle et optimisation, Langue étrangère 1 ; groupes IA-S3-G1/G2/G3.
- **S5 (Développement Informatique)** : IHM en Java, Python pour IA, Théorie des langues et compilation, Langue anglaise, Développement mobile, Cloud computing et IoT, Innovation ; groupes IA-S5-G1/G2.
- Salles : Amphi A/B/C/E/F/M, Bloc D (D1, D2, D3, D4, D12, D13, D14), Bloc C (C2, C3, C4).

Les noms des enseignants et des comptes de démonstration restent **fictifs** (les PDF ne les indiquent pas).

## Remarques
- Les données sont locales (SQLite).
- Le fichier `.env` est ignoré par Git (voir `.env.example`).
- La page Profil permet d'ajouter une photo (caméra ou galerie) enregistrée localement sur l'appareil.
- Les captures d'écran ont été prises en exécutant l'application sur Linux (`flutter build linux`).

## Télécharger l'application (APK Android)
- **Lien direct :** [Télécharger app-debug.apk](https://github.com/Maho0Raga/gestion-emplois-temps-fso-team45/releases/download/v1.0.0/app-debug.apk)
- **Page de la version :** https://github.com/Maho0Raga/gestion-emplois-temps-fso-team45/releases/tag/v1.0.0
- L'APK est aussi disponible comme artifact du workflow [Build APK](https://github.com/Maho0Raga/gestion-emplois-temps-fso-team45/actions/workflows/build-apk.yml).

## Dépôt GitHub
- https://github.com/Maho0Raga/gestion-emplois-temps-fso-team45

