import '../entities/salle.dart';

abstract class SalleRepository {
  Future<List<Salle>> getSalles();
  Future<void> save(Salle salle);
  Future<void> delete(String id);
}
