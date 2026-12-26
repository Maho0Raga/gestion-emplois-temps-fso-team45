import '../../domain/entities/utilisateur.dart';

class UtilisateurModel extends Utilisateur {
  const UtilisateurModel({
    required super.id,
    required super.nom,
    required super.prenom,
    required super.email,
    required super.motDePasse,
    required super.role,
    super.groupeId,
  });

  factory UtilisateurModel.fromMap(Map<String, dynamic> map) {
    return UtilisateurModel(
      id: map['id'] as String,
      nom: map['nom'] as String,
      prenom: map['prenom'] as String,
      email: map['email'] as String,
      motDePasse: map['mot_de_passe'] as String,
      role: RoleUtilisateur.values.firstWhere(
        (r) => r.name == map['role'],
        orElse: () => RoleUtilisateur.etudiant,
      ),
      groupeId: map['groupe_id'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'mot_de_passe': motDePasse,
      'role': role.name,
      'groupe_id': groupeId,
    };
  }
}
