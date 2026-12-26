import '../../domain/entities/groupe.dart';
import '../../domain/repositories/groupe_repository.dart';
import '../datasources/app_local_datasource.dart';
import '../models/groupe_model.dart';

class GroupeRepositoryImpl implements GroupeRepository {
  final AppLocalDataSource ds;
  GroupeRepositoryImpl(this.ds);

  @override
  Future<List<Groupe>> getGroupes() => ds.getGroupes();

  @override
  Future<void> save(Groupe g) async {
    final model = GroupeModel(id: g.id, nom: g.nom, filiere: g.filiere, niveau: g.niveau);
    final list = await ds.getGroupes();
    final exists = list.any((x) => x.id == g.id);
    if (exists) {
      await ds.updateGroupe(model);
    } else {
      await ds.insertGroupe(model);
    }
  }

  @override
  Future<void> delete(String id) => ds.deleteGroupe(id);
}
