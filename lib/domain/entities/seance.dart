class Seance {
  final String id;
  final String matiereId;
  final String enseignantId;
  final String? groupeId; // null = cours commun au semestre
  final String semestre;
  final String salleId;
  final String jour;
  final String heureDebut; // HH:mm
  final String heureFin; // HH:mm
  final String type; // Cours, TD, TP

  const Seance({
    required this.id,
    required this.matiereId,
    required this.enseignantId,
    this.groupeId,
    required this.semestre,
    required this.salleId,
    required this.jour,
    required this.heureDebut,
    required this.heureFin,
    required this.type,
  });
}
