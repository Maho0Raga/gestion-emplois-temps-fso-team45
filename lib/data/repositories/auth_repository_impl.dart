import '../../domain/entities/utilisateur.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/app_local_datasource.dart';
import '../models/utilisateur_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AppLocalDataSource ds;
  AuthRepositoryImpl(this.ds);

  @override
  Future<Utilisateur?> login(String email, String motDePasse) => ds.login(email, motDePasse);

  @override
  Future<List<Utilisateur>> getEnseignants() => ds.getEnseignants();

  @override
  Future<List<Utilisateur>> getEtudiants() => ds.getEtudiants();

  @override
  Future<List<Utilisateur>> getAllUtilisateurs() => ds.getUtilisateurs();

  @override
  Future<void> saveUtilisateur(Utilisateur u) async {
    final model = UtilisateurModel(
      id: u.id,
      nom: u.nom,
      prenom: u.prenom,
      email: u.email,
      motDePasse: u.motDePasse,
      role: u.role,
      groupeId: u.groupeId,
    );
    final all = await ds.getUtilisateurs();
    final exists = all.any((x) => x.id == u.id);
    if (exists) {
      await ds.updateUtilisateur(model);
    } else {
      await ds.insertUtilisateur(model);
    }
  }

  @override
  Future<void> deleteUtilisateur(String id) => ds.deleteUtilisateur(id);
}
