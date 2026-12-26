import '../../core/db/app_database.dart';
import '../models/groupe_model.dart';
import '../models/matiere_model.dart';
import '../models/salle_model.dart';
import '../models/seance_model.dart';
import '../models/utilisateur_model.dart';

class AppLocalDataSource {
  final AppDatabase db;
  AppLocalDataSource(this.db);

  // Utilisateurs
  Future<UtilisateurModel?> login(String email, String motDePasse) async {
    final database = await db.database;
    final rows = await database.query(
      'utilisateurs',
      where: 'email = ? AND mot_de_passe = ?',
      whereArgs: [email.trim(), motDePasse],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UtilisateurModel.fromMap(rows.first);
  }

  Future<List<UtilisateurModel>> getUtilisateurs() async {
    final database = await db.database;
    final rows = await database.query('utilisateurs', orderBy: 'nom ASC');
    return rows.map(UtilisateurModel.fromMap).toList();
  }

  Future<List<UtilisateurModel>> getEnseignants() async {
    final database = await db.database;
    final rows = await database.query(
      'utilisateurs',
      where: 'role = ?',
      whereArgs: ['enseignant'],
      orderBy: 'nom ASC',
    );
    return rows.map(UtilisateurModel.fromMap).toList();
  }

  Future<List<UtilisateurModel>> getEtudiants() async {
    final database = await db.database;
    final rows = await database.query(
      'utilisateurs',
      where: 'role = ?',
      whereArgs: ['etudiant'],
      orderBy: 'nom ASC',
    );
    return rows.map(UtilisateurModel.fromMap).toList();
  }

  Future<void> insertUtilisateur(UtilisateurModel u) async {
    final database = await db.database;
    await database.insert('utilisateurs', u.toMap());
  }

  Future<void> updateUtilisateur(UtilisateurModel u) async {
    final database = await db.database;
    await database.update('utilisateurs', u.toMap(), where: 'id = ?', whereArgs: [u.id]);
  }

  Future<void> deleteUtilisateur(String id) async {
    final database = await db.database;
    await database.delete('utilisateurs', where: 'id = ?', whereArgs: [id]);
  }

  // Groupes
  Future<List<GroupeModel>> getGroupes() async {
    final database = await db.database;
    final rows = await database.query('groupes', orderBy: 'nom ASC');
    return rows.map(GroupeModel.fromMap).toList();
  }

  Future<void> insertGroupe(GroupeModel g) async {
    final database = await db.database;
    await database.insert('groupes', g.toMap());
  }

  Future<void> updateGroupe(GroupeModel g) async {
    final database = await db.database;
    await database.update('groupes', g.toMap(), where: 'id = ?', whereArgs: [g.id]);
  }

  Future<void> deleteGroupe(String id) async {
    final database = await db.database;
    await database.delete('groupes', where: 'id = ?', whereArgs: [id]);
  }

  // Matieres
  Future<List<MatiereModel>> getMatieres() async {
    final database = await db.database;
    final rows = await database.query('matieres', orderBy: 'nom ASC');
    return rows.map(MatiereModel.fromMap).toList();
  }

  Future<void> insertMatiere(MatiereModel m) async {
    final database = await db.database;
    await database.insert('matieres', m.toMap());
  }

  Future<void> updateMatiere(MatiereModel m) async {
    final database = await db.database;
    await database.update('matieres', m.toMap(), where: 'id = ?', whereArgs: [m.id]);
  }

  Future<void> deleteMatiere(String id) async {
    final database = await db.database;
    await database.delete('matieres', where: 'id = ?', whereArgs: [id]);
  }

  // Salles
  Future<List<SalleModel>> getSalles() async {
    final database = await db.database;
    final rows = await database.query('salles', orderBy: 'nom ASC');
    return rows.map(SalleModel.fromMap).toList();
  }

  Future<void> insertSalle(SalleModel s) async {
    final database = await db.database;
    await database.insert('salles', s.toMap());
  }

  Future<void> updateSalle(SalleModel s) async {
    final database = await db.database;
    await database.update('salles', s.toMap(), where: 'id = ?', whereArgs: [s.id]);
  }

  Future<void> deleteSalle(String id) async {
    final database = await db.database;
    await database.delete('salles', where: 'id = ?', whereArgs: [id]);
  }

  // Seances
  Future<List<SeanceModel>> getSeances() async {
    final database = await db.database;
    final rows = await database.query('seances');
    return rows.map(SeanceModel.fromMap).toList();
  }

  Future<List<SeanceModel>> getSeancesByGroupe(String groupeId) async {
    final database = await db.database;
    final rows = await database.query('seances', where: 'groupe_id = ?', whereArgs: [groupeId]);
    return rows.map(SeanceModel.fromMap).toList();
  }

  Future<List<SeanceModel>> getSeancesByEnseignant(String enseignantId) async {
    final database = await db.database;
    final rows = await database.query('seances', where: 'enseignant_id = ?', whereArgs: [enseignantId]);
    return rows.map(SeanceModel.fromMap).toList();
  }

  Future<void> insertSeance(SeanceModel s) async {
    final database = await db.database;
    await database.insert('seances', s.toMap());
  }

  Future<void> updateSeance(SeanceModel s) async {
    final database = await db.database;
    await database.update('seances', s.toMap(), where: 'id = ?', whereArgs: [s.id]);
  }

  Future<void> deleteSeance(String id) async {
    final database = await db.database;
    await database.delete('seances', where: 'id = ?', whereArgs: [id]);
  }
}
