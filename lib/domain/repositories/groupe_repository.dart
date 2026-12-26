import '../entities/groupe.dart';

abstract class GroupeRepository {
  Future<List<Groupe>> getGroupes();
  Future<void> save(Groupe groupe);
  Future<void> delete(String id);
}
