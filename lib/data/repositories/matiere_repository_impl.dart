import '../../domain/entities/matiere.dart';
import '../../domain/repositories/matiere_repository.dart';
import '../datasources/app_local_datasource.dart';
import '../models/matiere_model.dart';

class MatiereRepositoryImpl implements MatiereRepository {
  final AppLocalDataSource ds;
  MatiereRepositoryImpl(this.ds);

  @override
  Future<List<Matiere>> getMatieres() => ds.getMatieres();

  @override
  Future<void> save(Matiere m) async {
    final model = MatiereModel(id: m.id, nom: m.nom, code: m.code, couleur: m.couleur);
    final list = await ds.getMatieres();
    final exists = list.any((x) => x.id == m.id);
    if (exists) {
      await ds.updateMatiere(model);
    } else {
      await ds.insertMatiere(model);
    }
  }

  @override
  Future<void> delete(String id) => ds.deleteMatiere(id);
}
