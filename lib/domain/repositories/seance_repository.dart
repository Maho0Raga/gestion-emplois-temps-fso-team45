import '../entities/seance.dart';

abstract class SeanceRepository {
  Future<List<Seance>> getSeances();
  Future<List<Seance>> getByGroupe(String groupeId);
  Future<List<Seance>> getByEnseignant(String enseignantId);
  Future<void> save(Seance seance);
  Future<void> delete(String id);
}
