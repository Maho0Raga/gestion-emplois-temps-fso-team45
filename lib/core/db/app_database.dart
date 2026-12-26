import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../constants/app_constants.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);
    return openDatabase(
      path,
      version: AppConstants.dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE groupes(
        id TEXT PRIMARY KEY,
        nom TEXT NOT NULL,
        filiere TEXT NOT NULL,
        niveau TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE utilisateurs(
        id TEXT PRIMARY KEY,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        mot_de_passe TEXT NOT NULL,
        role TEXT NOT NULL,
        groupe_id TEXT,
        FOREIGN KEY(groupe_id) REFERENCES groupes(id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE matieres(
        id TEXT PRIMARY KEY,
        nom TEXT NOT NULL,
        code TEXT NOT NULL,
        couleur TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE salles(
        id TEXT PRIMARY KEY,
        nom TEXT NOT NULL,
        type TEXT NOT NULL,
        capacite INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE seances(
        id TEXT PRIMARY KEY,
        matiere_id TEXT NOT NULL,
        enseignant_id TEXT NOT NULL,
        groupe_id TEXT NOT NULL,
        salle_id TEXT NOT NULL,
        jour TEXT NOT NULL,
        heure_debut TEXT NOT NULL,
        heure_fin TEXT NOT NULL,
        type TEXT NOT NULL,
        FOREIGN KEY(matiere_id) REFERENCES matieres(id) ON DELETE CASCADE,
        FOREIGN KEY(enseignant_id) REFERENCES utilisateurs(id) ON DELETE CASCADE,
        FOREIGN KEY(groupe_id) REFERENCES groupes(id) ON DELETE CASCADE,
        FOREIGN KEY(salle_id) REFERENCES salles(id) ON DELETE CASCADE
      )
    ''');

    await _seed(db);
  }

  Future<void> _seed(Database db) async {
    // Groupes
    final groupes = [
      {'id': 'g1', 'nom': 'IA-S5-G1', 'filiere': 'Informatique Appliquée', 'niveau': 'S5'},
      {'id': 'g2', 'nom': 'IA-S5-G2', 'filiere': 'Informatique Appliquée', 'niveau': 'S5'},
    ];
    for (final g in groupes) {
      await db.insert('groupes', g);
    }

    // Utilisateurs (admin, enseignants, étudiants)
    final utilisateurs = [
      {
        'id': 'u_admin',
        'nom': 'Kerkour',
        'prenom': 'Aissa',
        'email': 'admin@fso.ma',
        'mot_de_passe': 'admin123',
        'role': 'admin',
        'groupe_id': null,
      },
      {
        'id': 'u_ens1',
        'nom': 'Benali',
        'prenom': 'Omar',
        'email': 'omar.benali@fso.ma',
        'mot_de_passe': 'ens123',
        'role': 'enseignant',
        'groupe_id': null,
      },
      {
        'id': 'u_ens2',
        'nom': 'El Amrani',
        'prenom': 'Sara',
        'email': 'sara.elamrani@fso.ma',
        'mot_de_passe': 'ens123',
        'role': 'enseignant',
        'groupe_id': null,
      },
      {
        'id': 'u_et1',
        'nom': 'Aissi',
        'prenom': 'Mahassin',
        'email': 'mahassin@etu.fso.ma',
        'mot_de_passe': 'etu123',
        'role': 'etudiant',
        'groupe_id': 'g1',
      },
      {
        'id': 'u_et2',
        'nom': 'Kasmi',
        'prenom': 'Mustapha',
        'email': 'mustapha@etu.fso.ma',
        'mot_de_passe': 'etu123',
        'role': 'etudiant',
        'groupe_id': 'g1',
      },
      {
        'id': 'u_et3',
        'nom': 'Ziani',
        'prenom': 'Nadia',
        'email': 'nadia@etu.fso.ma',
        'mot_de_passe': 'etu123',
        'role': 'etudiant',
        'groupe_id': 'g2',
      },
    ];
    for (final u in utilisateurs) {
      await db.insert('utilisateurs', u);
    }

    final matieres = [
      {'id': 'm1', 'nom': 'Développement Mobile', 'code': 'DEV-MOB', 'couleur': '0xFF2E7D5B'},
      {'id': 'm2', 'nom': 'Programmation Dart/Flutter', 'code': 'DF', 'couleur': '0xFF3A6EA5'},
      {'id': 'm3', 'nom': 'Bases de Données', 'code': 'BD', 'couleur': '0xFFC07A2C'},
      {'id': 'm4', 'nom': 'Réseaux Informatiques', 'code': 'RES', 'couleur': '0xFF7A4FA3'},
      {'id': 'm5', 'nom': 'Gestion de Projet', 'code': 'GP', 'couleur': '0xFFB24C4C'},
    ];
    for (final m in matieres) {
      await db.insert('matieres', m);
    }

    final salles = [
      {'id': 's1', 'nom': 'Salle A1', 'type': 'Cours', 'capacite': 40},
      {'id': 's2', 'nom': 'Salle B2', 'type': 'TD', 'capacite': 25},
      {'id': 's3', 'nom': 'Labo Info 1', 'type': 'TP', 'capacite': 20},
      {'id': 's4', 'nom': 'Salle C3', 'type': 'Cours', 'capacite': 60},
    ];
    for (final s in salles) {
      await db.insert('salles', s);
    }

    final seances = [
      {
        'id': 'se1',
        'matiere_id': 'm1',
        'enseignant_id': 'u_ens1',
        'groupe_id': 'g1',
        'salle_id': 's1',
        'jour': 'Lundi',
        'heure_debut': '08:30',
        'heure_fin': '10:30',
        'type': 'Cours',
      },
      {
        'id': 'se2',
        'matiere_id': 'm2',
        'enseignant_id': 'u_ens2',
        'groupe_id': 'g1',
        'salle_id': 's4',
        'jour': 'Lundi',
        'heure_debut': '10:45',
        'heure_fin': '12:45',
        'type': 'Cours',
      },
      {
        'id': 'se3',
        'matiere_id': 'm1',
        'enseignant_id': 'u_ens1',
        'groupe_id': 'g1',
        'salle_id': 's3',
        'jour': 'Mardi',
        'heure_debut': '14:00',
        'heure_fin': '16:00',
        'type': 'TP',
      },
      {
        'id': 'se4',
        'matiere_id': 'm3',
        'enseignant_id': 'u_ens2',
        'groupe_id': 'g1',
        'salle_id': 's2',
        'jour': 'Mercredi',
        'heure_debut': '09:00',
        'heure_fin': '11:00',
        'type': 'TD',
      },
      {
        'id': 'se5',
        'matiere_id': 'm4',
        'enseignant_id': 'u_ens1',
        'groupe_id': 'g2',
        'salle_id': 's1',
        'jour': 'Lundi',
        'heure_debut': '08:30',
        'heure_fin': '10:30',
        'type': 'Cours',
      },
      {
        'id': 'se6',
        'matiere_id': 'm5',
        'enseignant_id': 'u_ens2',
        'groupe_id': 'g2',
        'salle_id': 's2',
        'jour': 'Jeudi',
        'heure_debut': '10:45',
        'heure_fin': '12:45',
        'type': 'TD',
      },
    ];
    for (final s in seances) {
      await db.insert('seances', s);
    }
  }
}
