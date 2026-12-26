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
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Les donnees de demonstration sont recrees a chaque changement de version.
    await db.execute('DROP TABLE IF EXISTS seances');
    await db.execute('DROP TABLE IF EXISTS salles');
    await db.execute('DROP TABLE IF EXISTS matieres');
    await db.execute('DROP TABLE IF EXISTS utilisateurs');
    await db.execute('DROP TABLE IF EXISTS groupes');
    await _onCreate(db, newVersion);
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
        groupe_id TEXT,
        semestre TEXT NOT NULL,
        salle_id TEXT NOT NULL,
        jour TEXT NOT NULL,
        heure_debut TEXT NOT NULL,
        heure_fin TEXT NOT NULL,
        type TEXT NOT NULL,
        FOREIGN KEY(matiere_id) REFERENCES matieres(id) ON DELETE CASCADE,
        FOREIGN KEY(enseignant_id) REFERENCES utilisateurs(id) ON DELETE CASCADE,
        FOREIGN KEY(groupe_id) REFERENCES groupes(id) ON DELETE SET NULL,
        FOREIGN KEY(salle_id) REFERENCES salles(id) ON DELETE CASCADE
      )
    ''');

    await _seed(db);
  }

  Future<void> _seed(Database db) async {
    // Donnees basees sur les emplois du temps officiels de la FSO Oujda
    // (Informatique Appliquee, annee 2026/2027, semestres S1, S3 et S5).
    // Les noms des enseignants sont fictifs (non indiques sur les PDF).
    final groupes = [
      {'id': 'g_s1_g1', 'nom': 'IA-S1-G1', 'filiere': 'Informatique Appliquée (IA)', 'niveau': 'S1'},
      {'id': 'g_s1_g2', 'nom': 'IA-S1-G2', 'filiere': 'Informatique Appliquée (IA)', 'niveau': 'S1'},
      {'id': 'g_s1_g3', 'nom': 'IA-S1-G3', 'filiere': 'Informatique Appliquée (IA)', 'niveau': 'S1'},
      {'id': 'g_s3_g1', 'nom': 'IA-S3-G1', 'filiere': 'Informatique Appliquée (IA)', 'niveau': 'S3'},
      {'id': 'g_s3_g2', 'nom': 'IA-S3-G2', 'filiere': 'Informatique Appliquée (IA)', 'niveau': 'S3'},
      {'id': 'g_s3_g3', 'nom': 'IA-S3-G3', 'filiere': 'Informatique Appliquée (IA)', 'niveau': 'S3'},
      {'id': 'g_s5_g1', 'nom': 'IA-S5-G1', 'filiere': 'Informatique Appliquée (IA)', 'niveau': 'S5'},
      {'id': 'g_s5_g2', 'nom': 'IA-S5-G2', 'filiere': 'Informatique Appliquée (IA)', 'niveau': 'S5'},
    ];

    final utilisateurs = [
      {'id': 'u_admin', 'nom': 'Kerkour', 'prenom': 'Aissa', 'email': 'admin@fso.ma', 'mot_de_passe': 'admin123', 'role': 'admin', 'groupe_id': null},
      {'id': 'u_ens1', 'nom': 'Benali', 'prenom': 'Omar', 'email': 'omar.benali@fso.ma', 'mot_de_passe': 'ens123', 'role': 'enseignant', 'groupe_id': null},
      {'id': 'u_ens2', 'nom': 'El Amrani', 'prenom': 'Sara', 'email': 'sara.elamrani@fso.ma', 'mot_de_passe': 'ens123', 'role': 'enseignant', 'groupe_id': null},
      {'id': 'u_ens3', 'nom': 'Idrissi', 'prenom': 'Youssef', 'email': 'youssef.idrissi@fso.ma', 'mot_de_passe': 'ens123', 'role': 'enseignant', 'groupe_id': null},
      {'id': 'u_ens4', 'nom': 'Tazi', 'prenom': 'Nadia', 'email': 'nadia.tazi@fso.ma', 'mot_de_passe': 'ens123', 'role': 'enseignant', 'groupe_id': null},
      {'id': 'u_ens5', 'nom': 'Bennani', 'prenom': 'Karim', 'email': 'karim.bennani@fso.ma', 'mot_de_passe': 'ens123', 'role': 'enseignant', 'groupe_id': null},
      {'id': 'u_ens6', 'nom': 'Alaoui', 'prenom': 'Salma', 'email': 'salma.alaoui@fso.ma', 'mot_de_passe': 'ens123', 'role': 'enseignant', 'groupe_id': null},
      {'id': 'u_ens7', 'nom': 'Fassi', 'prenom': 'Rachid', 'email': 'rachid.fassi@fso.ma', 'mot_de_passe': 'ens123', 'role': 'enseignant', 'groupe_id': null},
      {'id': 'u_ens8', 'nom': 'Chraibi', 'prenom': 'Hajar', 'email': 'hajar.chraibi@fso.ma', 'mot_de_passe': 'ens123', 'role': 'enseignant', 'groupe_id': null},
      {'id': 'u_et1', 'nom': 'Aissi', 'prenom': 'Mahassin', 'email': 'mahassin@etu.fso.ma', 'mot_de_passe': 'etu123', 'role': 'etudiant', 'groupe_id': 'g_s5_g1'},
      {'id': 'u_et2', 'nom': 'Kasmi', 'prenom': 'Mustapha', 'email': 'mustapha@etu.fso.ma', 'mot_de_passe': 'etu123', 'role': 'etudiant', 'groupe_id': 'g_s5_g1'},
      {'id': 'u_et3', 'nom': 'Ziani', 'prenom': 'Nadia', 'email': 'nadia@etu.fso.ma', 'mot_de_passe': 'etu123', 'role': 'etudiant', 'groupe_id': 'g_s5_g2'},
      {'id': 'u_et4', 'nom': 'Berrada', 'prenom': 'Yasmine', 'email': 'yasmine@etu.fso.ma', 'mot_de_passe': 'etu123', 'role': 'etudiant', 'groupe_id': 'g_s1_g1'},
      {'id': 'u_et5', 'nom': 'Toumi', 'prenom': 'Amine', 'email': 'amine@etu.fso.ma', 'mot_de_passe': 'etu123', 'role': 'etudiant', 'groupe_id': 'g_s3_g1'},
    ];

    final matieres = [
      {'id': 'm_s1_alg1', 'nom': 'Algèbre 1', 'code': 'ALG1', 'couleur': '0xFF2E7D5B'},
      {'id': 'm_s1_ana1', 'nom': 'Analyse 1', 'code': 'ANA1', 'couleur': '0xFF3A6EA5'},
      {'id': 'm_s1_algo1', 'nom': 'Algorithmique et programmation 1', 'code': 'ALGO1', 'couleur': '0xFFC07A2C'},
      {'id': 'm_s1_py', 'nom': 'Programmation Python', 'code': 'PY', 'couleur': '0xFF7A4FA3'},
      {'id': 'm_s1_arch', 'nom': 'Architecture et fonctionnement des ordinateurs', 'code': 'ARCH', 'couleur': '0xFFB24C4C'},
      {'id': 'm_s1_elec', 'nom': 'Électronique numérique', 'code': 'ELEC', 'couleur': '0xFF2B7A8C'},
      {'id': 'm_s1_soft', 'nom': 'MTU SoftSkills', 'code': 'MTU', 'couleur': '0xFF8C5B2B'},
      {'id': 'm_s3_uml', 'nom': 'Modélisation Objet UML', 'code': 'UML', 'couleur': '0xFF2E7D5B'},
      {'id': 'm_s3_c', 'nom': 'Structure des données en C', 'code': 'SDC', 'couleur': '0xFF3A6EA5'},
      {'id': 'm_s3_web', 'nom': 'Programmation Web 2', 'code': 'WEB2', 'couleur': '0xFFC07A2C'},
      {'id': 'm_s3_proba', 'nom': 'Probabilités & statistiques', 'code': 'PROBA', 'couleur': '0xFF7A4FA3'},
      {'id': 'm_s3_os', 'nom': 'Système d\'exploitation I', 'code': 'OS1', 'couleur': '0xFFB24C4C'},
      {'id': 'm_s3_ro', 'nom': 'Recherche opérationnelle et optimisation', 'code': 'RO', 'couleur': '0xFF2B7A8C'},
      {'id': 'm_s3_lang', 'nom': 'Langue étrangère 1', 'code': 'LE1', 'couleur': '0xFF8C5B2B'},
      {'id': 'm_s5_ihm', 'nom': 'IHM en Java', 'code': 'IHM', 'couleur': '0xFF2E7D5B'},
      {'id': 'm_s5_pyia', 'nom': 'Python pour IA', 'code': 'PYIA', 'couleur': '0xFF3A6EA5'},
      {'id': 'm_s5_tlc', 'nom': 'Théorie des langues et compilation', 'code': 'TLC', 'couleur': '0xFFC07A2C'},
      {'id': 'm_s5_ang', 'nom': 'Langue anglaise', 'code': 'ANG', 'couleur': '0xFF7A4FA3'},
      {'id': 'm_s5_mob', 'nom': 'Développement mobile', 'code': 'DEVM', 'couleur': '0xFFB24C4C'},
      {'id': 'm_s5_cloud', 'nom': 'Cloud computing et IoT', 'code': 'CLOUD', 'couleur': '0xFF2B7A8C'},
      {'id': 'm_s5_innov', 'nom': 'Innovation', 'code': 'INNOV', 'couleur': '0xFF8C5B2B'},
    ];

    final salles = [
      {'id': 's_amphia', 'nom': 'Amphi A', 'type': 'Amphi', 'capacite': 150},
      {'id': 's_amphib', 'nom': 'Amphi B', 'type': 'Amphi', 'capacite': 150},
      {'id': 's_amphic', 'nom': 'Amphi C', 'type': 'Amphi', 'capacite': 150},
      {'id': 's_amphie', 'nom': 'Amphi E', 'type': 'Amphi', 'capacite': 150},
      {'id': 's_amphif', 'nom': 'Amphi F', 'type': 'Amphi', 'capacite': 150},
      {'id': 's_amphim', 'nom': 'Amphi M', 'type': 'Amphi', 'capacite': 150},
      {'id': 's_blocdd1', 'nom': 'Bloc D : D1', 'type': 'TD', 'capacite': 30},
      {'id': 's_blocdd2', 'nom': 'Bloc D : D2', 'type': 'TD', 'capacite': 30},
      {'id': 's_blocdd3', 'nom': 'Bloc D : D3', 'type': 'TD', 'capacite': 30},
      {'id': 's_blocdd4', 'nom': 'Bloc D : D4', 'type': 'TD', 'capacite': 30},
      {'id': 's_blocdd12', 'nom': 'Bloc D : D12', 'type': 'TD', 'capacite': 30},
      {'id': 's_blocdd13', 'nom': 'Bloc D : D13', 'type': 'TD', 'capacite': 30},
      {'id': 's_blocdd14', 'nom': 'Bloc D : D14', 'type': 'TD', 'capacite': 30},
      {'id': 's_bloccc2', 'nom': 'Bloc C : C2', 'type': 'TD', 'capacite': 30},
      {'id': 's_bloccc3', 'nom': 'Bloc C : C3', 'type': 'TD', 'capacite': 30},
      {'id': 's_bloccc4', 'nom': 'Bloc C : C4', 'type': 'TD', 'capacite': 30},
    ];

    final seances = [
      {'id': 'se1', 'matiere_id': 'm_s1_alg1', 'enseignant_id': 'u_ens1', 'groupe_id': null, 'semestre': 'S1', 'salle_id': 's_amphia', 'jour': 'Lundi', 'heure_debut': '08:00', 'heure_fin': '10:00', 'type': 'Cours'},
      {'id': 'se2', 'matiere_id': 'm_s1_ana1', 'enseignant_id': 'u_ens1', 'groupe_id': null, 'semestre': 'S1', 'salle_id': 's_amphif', 'jour': 'Lundi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'Cours'},
      {'id': 'se3', 'matiere_id': 'm_s1_algo1', 'enseignant_id': 'u_ens1', 'groupe_id': null, 'semestre': 'S1', 'salle_id': 's_amphia', 'jour': 'Mardi', 'heure_debut': '08:00', 'heure_fin': '10:00', 'type': 'Cours'},
      {'id': 'se4', 'matiere_id': 'm_s1_py', 'enseignant_id': 'u_ens1', 'groupe_id': null, 'semestre': 'S1', 'salle_id': 's_amphib', 'jour': 'Mardi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'Cours'},
      {'id': 'se5', 'matiere_id': 'm_s1_arch', 'enseignant_id': 'u_ens1', 'groupe_id': null, 'semestre': 'S1', 'salle_id': 's_blocdd2', 'jour': 'Mercredi', 'heure_debut': '08:00', 'heure_fin': '10:00', 'type': 'Cours'},
      {'id': 'se6', 'matiere_id': 'm_s1_elec', 'enseignant_id': 'u_ens1', 'groupe_id': null, 'semestre': 'S1', 'salle_id': 's_blocdd2', 'jour': 'Mercredi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'Cours'},
      {'id': 'se7', 'matiere_id': 'm_s1_soft', 'enseignant_id': 'u_ens1', 'groupe_id': null, 'semestre': 'S1', 'salle_id': 's_amphia', 'jour': 'Samedi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'Cours'},
      {'id': 'se8', 'matiere_id': 'm_s1_alg1', 'enseignant_id': 'u_ens1', 'groupe_id': 'g_s1_g1', 'semestre': 'S1', 'salle_id': 's_blocdd3', 'jour': 'Lundi', 'heure_debut': '14:00', 'heure_fin': '16:00', 'type': 'TD'},
      {'id': 'se9', 'matiere_id': 'm_s1_ana1', 'enseignant_id': 'u_ens1', 'groupe_id': 'g_s1_g1', 'semestre': 'S1', 'salle_id': 's_blocdd3', 'jour': 'Lundi', 'heure_debut': '16:00', 'heure_fin': '18:00', 'type': 'TD'},
      {'id': 'se10', 'matiere_id': 'm_s1_ana1', 'enseignant_id': 'u_ens2', 'groupe_id': 'g_s1_g2', 'semestre': 'S1', 'salle_id': 's_blocdd12', 'jour': 'Lundi', 'heure_debut': '14:00', 'heure_fin': '16:00', 'type': 'TD'},
      {'id': 'se11', 'matiere_id': 'm_s1_alg1', 'enseignant_id': 'u_ens2', 'groupe_id': 'g_s1_g2', 'semestre': 'S1', 'salle_id': 's_blocdd12', 'jour': 'Lundi', 'heure_debut': '16:00', 'heure_fin': '18:00', 'type': 'TD'},
      {'id': 'se12', 'matiere_id': 'm_s1_elec', 'enseignant_id': 'u_ens1', 'groupe_id': 'g_s1_g2', 'semestre': 'S1', 'salle_id': 's_blocdd13', 'jour': 'Jeudi', 'heure_debut': '14:00', 'heure_fin': '16:00', 'type': 'TD'},
      {'id': 'se13', 'matiere_id': 'm_s1_arch', 'enseignant_id': 'u_ens1', 'groupe_id': 'g_s1_g2', 'semestre': 'S1', 'salle_id': 's_blocdd13', 'jour': 'Jeudi', 'heure_debut': '16:00', 'heure_fin': '18:00', 'type': 'TD'},
      {'id': 'se14', 'matiere_id': 'm_s1_arch', 'enseignant_id': 'u_ens2', 'groupe_id': 'g_s1_g3', 'semestre': 'S1', 'salle_id': 's_blocdd14', 'jour': 'Jeudi', 'heure_debut': '14:00', 'heure_fin': '16:00', 'type': 'TD'},
      {'id': 'se15', 'matiere_id': 'm_s1_elec', 'enseignant_id': 'u_ens2', 'groupe_id': 'g_s1_g3', 'semestre': 'S1', 'salle_id': 's_blocdd14', 'jour': 'Jeudi', 'heure_debut': '16:00', 'heure_fin': '18:00', 'type': 'TD'},
      {'id': 'se16', 'matiere_id': 'm_s1_elec', 'enseignant_id': 'u_ens1', 'groupe_id': 'g_s1_g1', 'semestre': 'S1', 'salle_id': 's_bloccc3', 'jour': 'Vendredi', 'heure_debut': '08:00', 'heure_fin': '10:00', 'type': 'TD'},
      {'id': 'se17', 'matiere_id': 'm_s1_arch', 'enseignant_id': 'u_ens1', 'groupe_id': 'g_s1_g1', 'semestre': 'S1', 'salle_id': 's_bloccc3', 'jour': 'Vendredi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'TD'},
      {'id': 'se18', 'matiere_id': 'm_s1_alg1', 'enseignant_id': 'u_ens2', 'groupe_id': 'g_s1_g3', 'semestre': 'S1', 'salle_id': 's_bloccc4', 'jour': 'Vendredi', 'heure_debut': '08:00', 'heure_fin': '10:00', 'type': 'TD'},
      {'id': 'se19', 'matiere_id': 'm_s1_ana1', 'enseignant_id': 'u_ens2', 'groupe_id': 'g_s1_g3', 'semestre': 'S1', 'salle_id': 's_bloccc4', 'jour': 'Vendredi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'TD'},
      {'id': 'se20', 'matiere_id': 'm_s3_uml', 'enseignant_id': 'u_ens2', 'groupe_id': null, 'semestre': 'S3', 'salle_id': 's_amphib', 'jour': 'Mardi', 'heure_debut': '08:00', 'heure_fin': '10:00', 'type': 'Cours'},
      {'id': 'se21', 'matiere_id': 'm_s3_c', 'enseignant_id': 'u_ens2', 'groupe_id': null, 'semestre': 'S3', 'salle_id': 's_blocdd1', 'jour': 'Mardi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'Cours'},
      {'id': 'se22', 'matiere_id': 'm_s3_web', 'enseignant_id': 'u_ens2', 'groupe_id': null, 'semestre': 'S3', 'salle_id': 's_amphie', 'jour': 'Mercredi', 'heure_debut': '08:00', 'heure_fin': '10:00', 'type': 'Cours'},
      {'id': 'se23', 'matiere_id': 'm_s3_proba', 'enseignant_id': 'u_ens1', 'groupe_id': null, 'semestre': 'S3', 'salle_id': 's_amphie', 'jour': 'Mercredi', 'heure_debut': '14:00', 'heure_fin': '16:00', 'type': 'Cours'},
      {'id': 'se24', 'matiere_id': 'm_s3_os', 'enseignant_id': 'u_ens3', 'groupe_id': null, 'semestre': 'S3', 'salle_id': 's_amphif', 'jour': 'Vendredi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'Cours'},
      {'id': 'se25', 'matiere_id': 'm_s3_ro', 'enseignant_id': 'u_ens1', 'groupe_id': null, 'semestre': 'S3', 'salle_id': 's_amphif', 'jour': 'Vendredi', 'heure_debut': '14:00', 'heure_fin': '16:00', 'type': 'Cours'},
      {'id': 'se26', 'matiere_id': 'm_s3_lang', 'enseignant_id': 'u_ens1', 'groupe_id': null, 'semestre': 'S3', 'salle_id': 's_amphic', 'jour': 'Vendredi', 'heure_debut': '16:00', 'heure_fin': '18:00', 'type': 'Cours'},
      {'id': 'se27', 'matiere_id': 'm_s3_proba', 'enseignant_id': 'u_ens2', 'groupe_id': 'g_s3_g1', 'semestre': 'S3', 'salle_id': 's_blocdd4', 'jour': 'Lundi', 'heure_debut': '08:00', 'heure_fin': '10:00', 'type': 'TD'},
      {'id': 'se28', 'matiere_id': 'm_s3_proba', 'enseignant_id': 'u_ens2', 'groupe_id': 'g_s3_g2', 'semestre': 'S3', 'salle_id': 's_blocdd4', 'jour': 'Lundi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'TD'},
      {'id': 'se29', 'matiere_id': 'm_s3_ro', 'enseignant_id': 'u_ens3', 'groupe_id': 'g_s3_g3', 'semestre': 'S3', 'salle_id': 's_blocdd2', 'jour': 'Lundi', 'heure_debut': '14:00', 'heure_fin': '16:00', 'type': 'TD'},
      {'id': 'se30', 'matiere_id': 'm_s3_uml', 'enseignant_id': 'u_ens2', 'groupe_id': 'g_s3_g3', 'semestre': 'S3', 'salle_id': 's_bloccc2', 'jour': 'Mercredi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'TD'},
      {'id': 'se31', 'matiere_id': 'm_s3_proba', 'enseignant_id': 'u_ens1', 'groupe_id': 'g_s3_g3', 'semestre': 'S3', 'salle_id': 's_blocdd12', 'jour': 'Mercredi', 'heure_debut': '16:00', 'heure_fin': '18:00', 'type': 'TD'},
      {'id': 'se32', 'matiere_id': 'm_s3_ro', 'enseignant_id': 'u_ens1', 'groupe_id': 'g_s3_g2', 'semestre': 'S3', 'salle_id': 's_blocdd3', 'jour': 'Jeudi', 'heure_debut': '08:00', 'heure_fin': '10:00', 'type': 'TD'},
      {'id': 'se33', 'matiere_id': 'm_s3_uml', 'enseignant_id': 'u_ens1', 'groupe_id': 'g_s3_g2', 'semestre': 'S3', 'salle_id': 's_blocdd3', 'jour': 'Jeudi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'TD'},
      {'id': 'se34', 'matiere_id': 'm_s3_uml', 'enseignant_id': 'u_ens2', 'groupe_id': 'g_s3_g1', 'semestre': 'S3', 'salle_id': 's_blocdd13', 'jour': 'Jeudi', 'heure_debut': '08:00', 'heure_fin': '10:00', 'type': 'TD'},
      {'id': 'se35', 'matiere_id': 'm_s3_ro', 'enseignant_id': 'u_ens2', 'groupe_id': 'g_s3_g1', 'semestre': 'S3', 'salle_id': 's_blocdd13', 'jour': 'Jeudi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'TD'},
      {'id': 'se36', 'matiere_id': 'm_s5_ihm', 'enseignant_id': 'u_ens4', 'groupe_id': null, 'semestre': 'S5', 'salle_id': 's_amphim', 'jour': 'Lundi', 'heure_debut': '14:00', 'heure_fin': '16:00', 'type': 'Cours'},
      {'id': 'se37', 'matiere_id': 'm_s5_pyia', 'enseignant_id': 'u_ens3', 'groupe_id': null, 'semestre': 'S5', 'salle_id': 's_amphim', 'jour': 'Lundi', 'heure_debut': '16:00', 'heure_fin': '18:00', 'type': 'Cours'},
      {'id': 'se38', 'matiere_id': 'm_s5_tlc', 'enseignant_id': 'u_ens1', 'groupe_id': null, 'semestre': 'S5', 'salle_id': 's_amphif', 'jour': 'Mardi', 'heure_debut': '16:00', 'heure_fin': '18:00', 'type': 'Cours'},
      {'id': 'se39', 'matiere_id': 'm_s5_ang', 'enseignant_id': 'u_ens3', 'groupe_id': null, 'semestre': 'S5', 'salle_id': 's_amphie', 'jour': 'Jeudi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'Cours'},
      {'id': 'se40', 'matiere_id': 'm_s5_mob', 'enseignant_id': 'u_ens3', 'groupe_id': null, 'semestre': 'S5', 'salle_id': 's_amphif', 'jour': 'Jeudi', 'heure_debut': '14:00', 'heure_fin': '16:00', 'type': 'Cours'},
      {'id': 'se41', 'matiere_id': 'm_s5_cloud', 'enseignant_id': 'u_ens3', 'groupe_id': null, 'semestre': 'S5', 'salle_id': 's_amphif', 'jour': 'Jeudi', 'heure_debut': '16:00', 'heure_fin': '18:00', 'type': 'Cours'},
      {'id': 'se42', 'matiere_id': 'm_s5_innov', 'enseignant_id': 'u_ens1', 'groupe_id': null, 'semestre': 'S5', 'salle_id': 's_amphic', 'jour': 'Samedi', 'heure_debut': '14:00', 'heure_fin': '16:00', 'type': 'Cours'},
      {'id': 'se43', 'matiere_id': 'm_s5_tlc', 'enseignant_id': 'u_ens3', 'groupe_id': 'g_s5_g1', 'semestre': 'S5', 'salle_id': 's_blocdd4', 'jour': 'Mercredi', 'heure_debut': '08:00', 'heure_fin': '10:00', 'type': 'TD'},
      {'id': 'se44', 'matiere_id': 'm_s5_tlc', 'enseignant_id': 'u_ens3', 'groupe_id': 'g_s5_g2', 'semestre': 'S5', 'salle_id': 's_blocdd4', 'jour': 'Mercredi', 'heure_debut': '10:00', 'heure_fin': '12:00', 'type': 'TD'},
    ];
    for (final g in groupes) { await db.insert('groupes', g); }
    for (final u in utilisateurs) { await db.insert('utilisateurs', u); }
    for (final m in matieres) { await db.insert('matieres', m); }
    for (final s in salles) { await db.insert('salles', s); }
    for (final s in seances) { await db.insert('seances', s); }
  }
}
