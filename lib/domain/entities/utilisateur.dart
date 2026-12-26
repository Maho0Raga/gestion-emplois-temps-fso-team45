enum RoleUtilisateur { admin, enseignant, etudiant }

class Utilisateur {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String motDePasse;
  final RoleUtilisateur role;
  final String? groupeId;

  const Utilisateur({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.motDePasse,
    required this.role,
    this.groupeId,
  });

  String get nomComplet => '$prenom $nom';
}
