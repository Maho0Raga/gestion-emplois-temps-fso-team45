# Rapport de mini-projet
## Gestion des emplois du temps

**Module :** Développement Mobile (Dart / Flutter)  
**Université :** Université Mohammed Premier — Faculté des Sciences, Oujda  
**Filière :** Informatique Appliquée (IA) — S5  
**Année universitaire :** 2026–2027  
**Responsable du module :** Pr. Aissa KERKOUR EL MIAD  

**Équipe (Team 45) :**
- Mahassin Aissi
- Mustapha Kasmi

**Sujet :** Gestion des emplois du temps

**Dépôt GitHub :** https://github.com/Maho0Raga/gestion-emplois-temps-fso-team45  
**APK Android (téléchargement direct) :** https://github.com/Maho0Raga/gestion-emplois-temps-fso-team45/releases/download/v1.0.0/app-debug.apk

---

## 1. Introduction

La gestion des emplois du temps est une tâche importante dans une faculté. Les étudiants ont besoin de consulter leurs séances facilement, les enseignants doivent connaître leurs cours, et l’administration doit organiser les groupes, les salles, les matières et les horaires.

Dans ce projet, nous avons réalisé une application mobile Android avec Flutter pour gérer et consulter les emplois du temps. L’application permet à l’administrateur de saisir les informations nécessaires (groupes, matières, salles, enseignants, séances) et aux utilisateurs de consulter le planning selon leur rôle.

L’objectif principal est de proposer une application simple, claire et utilisable, avec une base locale pour stocker les données.

## 2. Problématique et objectif

### 2.1 Problématique
Dans beaucoup de cas, les emplois du temps sont partagés sous forme d’images ou de fichiers, ce qui rend la consultation moins pratique. La modification des séances peut aussi créer des conflits (salle occupée, enseignant déjà pris, groupe déjà en cours).

### 2.2 Objectif
L’objectif de ce mini-projet est de développer une application mobile qui permet de :
- gérer les ressources de l’emploi du temps (groupes, matières, salles, enseignants) ;
- créer et modifier les séances ;
- consulter l’emploi du temps selon le rôle (admin, enseignant, étudiant) ;
- éviter les conflits d’horaire lors de l’ajout d’une séance.

## 3. Périmètre du projet

Le sujet de l’équipe porte sur la gestion des emplois du temps / gestion de présence. Pour ce mini-projet, nous avons choisi de traiter **le module Gestion des emplois du temps**.

Ce choix permet de couvrir un besoin complet : création des données, planification des séances, consultation du planning, et contrôle des conflits.

La gestion de présence n’a pas été développée dans la même version afin de garder un périmètre clair et fonctionnel.

## 4. Besoins fonctionnels

### 4.1 Administrateur
- Se connecter à l’application.
- Ajouter, modifier et supprimer un groupe.
- Ajouter, modifier et supprimer une matière.
- Ajouter, modifier et supprimer une salle.
- Ajouter, modifier et supprimer un enseignant.
- Ajouter, modifier et supprimer une séance.
- Vérifier les conflits avant l’enregistrement d’une séance.
- Consulter la liste des séances.

### 4.2 Enseignant
- Se connecter à l’application.
- Consulter les séances qui lui sont affectées.
- Voir les détails d’une séance.

### 4.3 Étudiant
- Se connecter à l’application.
- Consulter l’emploi du temps de son groupe.
- Afficher le planning par jour ou par semaine.
- Voir les détails d’une séance.

### 4.4 Fonction supplémentaire
- Page profil avec photo (caméra ou galerie), enregistrée localement sur l’appareil.

## 5. Besoins non fonctionnels

- Application simple à utiliser.
- Interface en français, avec le logo de l’Université Mohammed Premier et sa couleur `#A45D45`.
- Données stockées localement (SQLite).
- Modules, groupes, salles et horaires issus des emplois du temps officiels de la FSO (2026/2027) ; seuls les noms des enseignants et les comptes sont fictifs.
- Code organisé en couches.
- Application Android (exécutable aussi sur Linux pour les tests et les captures).

## 6. Acteurs

| Acteur | Rôle |
|---|---|
| Administrateur | Gère les groupes, matières, salles, enseignants et séances |
| Enseignant | Consulte son emploi du temps |
| Étudiant | Consulte l’emploi du temps de son groupe |

## 7. User stories (exemples)

- En tant qu’administrateur, je veux ajouter un groupe afin d’organiser les étudiants.
- En tant qu’administrateur, je veux créer une séance afin de construire l’emploi du temps.
- En tant qu’administrateur, je veux être averti en cas de conflit pour éviter deux séances au même moment.
- En tant qu’enseignant, je veux voir mes séances du jour pour préparer mes cours.
- En tant qu’étudiant, je veux consulter mon planning de la semaine pour connaître mes horaires.

## 8. Conception

### 8.1 Modèle de données

La base de données locale contient les tables suivantes :

- **groupes** : id, nom, filiere, niveau
- **utilisateurs** : id, nom, prenom, email, mot_de_passe, role, groupe_id
- **matieres** : id, nom, code, couleur
- **salles** : id, nom, type, capacite
- **seances** : id, matiere_id, enseignant_id, groupe_id (nullable pour un cours commun au semestre), semestre, salle_id, jour, heure_debut, heure_fin, type

### 8.2 Relations

- Un groupe peut contenir plusieurs étudiants.
- Un groupe peut avoir plusieurs séances.
- Un enseignant peut avoir plusieurs séances.
- Une salle peut être utilisée dans plusieurs séances (à des horaires différents).
- Une matière peut être liée à plusieurs séances.

### 8.3 Règle de gestion (conflit)

Avant d’enregistrer une séance, l’application vérifie :
- si la salle est déjà occupée sur le même créneau ;
- si l’enseignant a déjà une séance sur le même créneau ;
- si un groupe du même semestre a déjà une séance sur le même créneau (un cours sans groupe précisé est commun à tout le semestre).

Si un conflit est trouvé, l’enregistrement est bloqué et un message s’affiche.

## 9. Architecture du projet

Le projet suit une architecture en couches :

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

### 9.1 Rôle des couches

- **core** : constantes, thème, utilitaires, base SQLite.
- **domain** : entités et interfaces (contrats des repositories).
- **data** : modèles, accès SQLite, implémentation des repositories.
- **presentation** : écrans, widgets et providers (état de l’application).

Cette séparation facilite la lecture du code et la maintenance.

## 10. Technologies utilisées

- **Flutter** (SDK stable)
- **Dart 3**
- **SQLite** avec `sqflite`
- **Provider** pour la gestion d’état
- **shared_preferences** pour la session locale
- **image_picker** et **path_provider** pour la photo de profil
- **intl** pour le formatage des dates/heures

## 11. Réalisation

### 11.1 Écran de connexion
L’écran d’accueil affiche le logo de l’Université Mohammed Premier, le nom de la faculté et la filière Informatique Appliquée. L’utilisateur saisit son email et son mot de passe ; des comptes de démonstration sont proposés pour faciliter le test.

Comptes de démo :
- Admin : `admin@fso.ma` / `admin123`
- Enseignant : `omar.benali@fso.ma` / `ens123`
- Étudiant : `mahassin@etu.fso.ma` / `etu123`
- Étudiant : `mustapha@etu.fso.ma` / `etu123`

### 11.2 Espace administrateur
L’administrateur accède à un tableau de bord avec des statistiques (nombre de groupes, matières, salles, séances) et des menus de gestion.

Il peut gérer :
- les groupes ;
- les matières ;
- les salles ;
- les enseignants ;
- les séances.

### 11.3 Espace enseignant
L’enseignant consulte ses séances par jour. Il peut ouvrir une séance pour voir les détails.

### 11.4 Espace étudiant
L’étudiant consulte l’emploi du temps de son groupe. Il peut afficher les séances par jour ou par semaine.

### 11.5 Détail d’une séance
L’écran de détail affiche : matière, type (Cours/TD/TP), jour, horaire, salle, enseignant et groupe.

### 11.6 Profil
La page profil affiche les informations de l’utilisateur connecté. Elle permet aussi de prendre une photo avec la caméra ou de choisir une image depuis la galerie. Le chemin de la photo est enregistré localement.

## 11.7 Données de la faculté

La base initiale est construite à partir des emplois du temps officiels 2026/2027 de la FSO Oujda (filière Informatique Appliquée) : semestres S1, S3 et S5 (Développement Informatique), modules réels (par exemple Algèbre 1 et Analyse 1 en S1, Modélisation Objet UML et Structure des données en C en S3, IHM en Java et Théorie des langues et compilation en S5), groupes IA-S1-G1/G2/G3, IA-S3-G1/G2/G3, IA-S5-G1/G2, et salles Amphi A/B/C/E/F/M, Bloc D et Bloc C. Les cours communs au semestre sont distingués des TD par groupe.

## 12. Captures d’écran

Les captures ci-dessous sont de vraies captures de l’application exécutée sur ordinateur Linux (`flutter build linux`), avec les données réelles de la FSO. Elles sont disponibles dans `docs/screenshots/` et dans le README du dépôt.

- Connexion
- Tableau de bord admin
- Gestion des séances
- Emploi du temps étudiant
- Emploi du temps enseignant
- Profil (caméra)

## 13. Tests

Les tests ont été faits principalement de façon manuelle sur les cas suivants :

| Test | Résultat attendu | Résultat |
|---|---|---|
| Connexion avec compte valide | Accès à l’espace selon le rôle | OK |
| Connexion avec mauvais mot de passe | Message d’erreur | OK |
| Ajout d’un groupe | Groupe affiché dans la liste | OK |
| Ajout d’une séance | Séance enregistrée | OK |
| Conflit de salle | Blocage + message de conflit | OK |
| Consultation étudiant | Affichage des séances du groupe | OK |
| Consultation enseignant | Affichage des séances de l’enseignant | OK |
| Photo de profil | Image enregistrée localement | À tester sur appareil Android |

Un test Flutter de base (`flutter test`) est aussi présent dans le projet.

## 14. Difficultés rencontrées

- Mise en place de l’architecture en couches au début du projet.
- Gestion des relations entre les tables SQLite.
- Vérification des conflits d’horaires (salle, enseignant, groupe).
- Configuration de l’environnement Android SDK pour la génération de l’APK.

## 15. Limites

- Authentification locale simple (non sécurisée pour un usage réel).
- Pas de synchronisation en ligne.
- Pas de gestion des absences/présences dans cette version.
- Les noms des enseignants et les mots de passe sont fictifs (non présents dans les PDF officiels).

## 16. Perspectives

- Ajouter un module de gestion de présence.
- Ajouter des notifications de rappel avant les séances.
- Ajouter une synchronisation avec une base distante (Firebase/Supabase).
- Ajouter un export PDF de l’emploi du temps.
- Ajouter la gestion des comptes étudiants par l’administrateur.

## 17. Conclusion

Ce projet nous a permis de réaliser une application mobile Flutter complète pour la gestion des emplois du temps. Nous avons travaillé sur la conception, la base de données locale, la gestion d’état avec Provider et l’organisation du code en couches.

L’application répond au besoin principal : organiser les séances et permettre aux étudiants et enseignants de consulter leur planning de manière simple.

## 18. Références

- Documentation Flutter : https://docs.flutter.dev/
- Documentation Dart : https://dart.dev/
- Package sqflite : https://pub.dev/packages/sqflite
- Package provider : https://pub.dev/packages/provider
- Package image_picker : https://pub.dev/packages/image_picker

## 19. Déclaration d’assistance

Une partie de la mise en place technique (structure Flutter, scripts de génération des données et rédaction de ce rapport) a été réalisée avec l’aide d’un assistant IA. Les deux membres de l’équipe ont relu, testé et expliqué le code et les choix effectués, notamment la base SQLite, la détection de conflits et l’organisation en couches.
