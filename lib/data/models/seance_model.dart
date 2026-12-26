import '../../domain/entities/seance.dart';

class SeanceModel extends Seance {
  const SeanceModel({
    required super.id,
    required super.matiereId,
    required super.enseignantId,
    super.groupeId,
    required super.semestre,
    required super.salleId,
    required super.jour,
    required super.heureDebut,
    required super.heureFin,
    required super.type,
  });

  factory SeanceModel.fromMap(Map<String, dynamic> map) {
    return SeanceModel(
      id: map['id'] as String,
      matiereId: map['matiere_id'] as String,
      enseignantId: map['enseignant_id'] as String,
      groupeId: map['groupe_id'] as String?,
      semestre: map['semestre'] as String? ?? 'S5',
      salleId: map['salle_id'] as String,
      jour: map['jour'] as String,
      heureDebut: map['heure_debut'] as String,
      heureFin: map['heure_fin'] as String,
      type: map['type'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'matiere_id': matiereId,
      'enseignant_id': enseignantId,
      'groupe_id': groupeId,
      'semestre': semestre,
      'salle_id': salleId,
      'jour': jour,
      'heure_debut': heureDebut,
      'heure_fin': heureFin,
      'type': type,
    };
  }
}
