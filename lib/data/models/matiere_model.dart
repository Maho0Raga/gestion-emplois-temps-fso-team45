import '../../domain/entities/matiere.dart';

class MatiereModel extends Matiere {
  const MatiereModel({
    required super.id,
    required super.nom,
    required super.code,
    required super.couleur,
  });

  factory MatiereModel.fromMap(Map<String, dynamic> map) {
    return MatiereModel(
      id: map['id'] as String,
      nom: map['nom'] as String,
      code: map['code'] as String,
      couleur: map['couleur'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'code': code,
      'couleur': couleur,
    };
  }
}
