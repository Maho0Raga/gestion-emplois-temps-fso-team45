import '../entities/utilisateur.dart';

abstract class AuthRepository {
  Future<Utilisateur?> login(String email, String motDePasse);
  Future<List<Utilisateur>> getEnseignants();
  Future<List<Utilisateur>> getEtudiants();
  Future<List<Utilisateur>> getAllUtilisateurs();
  Future<void> saveUtilisateur(Utilisateur utilisateur);
  Future<void> deleteUtilisateur(String id);
}
