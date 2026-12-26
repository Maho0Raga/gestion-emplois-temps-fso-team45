import '../../domain/entities/salle.dart';
import '../../domain/repositories/salle_repository.dart';
import '../datasources/app_local_datasource.dart';
import '../models/salle_model.dart';

class SalleRepositoryImpl implements SalleRepository {
  final AppLocalDataSource ds;
  SalleRepositoryImpl(this.ds);

  @override
  Future<List<Salle>> getSalles() => ds.getSalles();

  @override
  Future<void> save(Salle s) async {
    final model = SalleModel(id: s.id, nom: s.nom, type: s.type, capacite: s.capacite);
    final list = await ds.getSalles();
    final exists = list.any((x) => x.id == s.id);
    if (exists) {
      await ds.updateSalle(model);
    } else {
      await ds.insertSalle(model);
    }
  }

  @override
  Future<void> delete(String id) => ds.deleteSalle(id);
}
