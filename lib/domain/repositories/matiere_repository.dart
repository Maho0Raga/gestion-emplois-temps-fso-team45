import '../entities/matiere.dart';

abstract class MatiereRepository {
  Future<List<Matiere>> getMatieres();
  Future<void> save(Matiere matiere);
  Future<void> delete(String id);
}
