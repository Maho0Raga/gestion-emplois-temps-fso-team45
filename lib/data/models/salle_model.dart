import '../../domain/entities/salle.dart';

class SalleModel extends Salle {
  const SalleModel({
    required super.id,
    required super.nom,
    required super.type,
    required super.capacite,
  });

  factory SalleModel.fromMap(Map<String, dynamic> map) {
    return SalleModel(
      id: map['id'] as String,
      nom: map['nom'] as String,
      type: map['type'] as String,
      capacite: map['capacite'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'type': type,
      'capacite': capacite,
    };
  }
}
