class Seance {
  final String id;
  final String matiereId;
  final String enseignantId;
  final String groupeId;
  final String salleId;
  final String jour;
  final String heureDebut; // HH:mm
  final String heureFin; // HH:mm
  final String type; // Cours, TD, TP

  const Seance({
    required this.id,
    required this.matiereId,
    required this.enseignantId,
    required this.groupeId,
    required this.salleId,
    required this.jour,
    required this.heureDebut,
    required this.heureFin,
    required this.type,
  });
}
