import '../../domain/entities/groupe.dart';

class GroupeModel extends Groupe {
  const GroupeModel({
    required super.id,
    required super.nom,
    required super.filiere,
    required super.niveau,
  });

  factory GroupeModel.fromMap(Map<String, dynamic> map) {
    return GroupeModel(
      id: map['id'] as String,
      nom: map['nom'] as String,
      filiere: map['filiere'] as String,
      niveau: map['niveau'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'filiere': filiere,
      'niveau': niveau,
    };
  }
}
