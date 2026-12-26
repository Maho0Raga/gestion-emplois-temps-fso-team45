import '../../domain/entities/seance.dart';
import '../../domain/repositories/seance_repository.dart';
import '../datasources/app_local_datasource.dart';
import '../models/seance_model.dart';

class SeanceRepositoryImpl implements SeanceRepository {
  final AppLocalDataSource ds;
  SeanceRepositoryImpl(this.ds);

  @override
  Future<List<Seance>> getSeances() => ds.getSeances();

  @override
  Future<List<Seance>> getByGroupe(String groupeId) => ds.getSeancesByGroupe(groupeId);

  @override
  Future<List<Seance>> getByEnseignant(String enseignantId) => ds.getSeancesByEnseignant(enseignantId);

  @override
  Future<void> save(Seance s) async {
    final model = SeanceModel(
      id: s.id,
      matiereId: s.matiereId,
      enseignantId: s.enseignantId,
      groupeId: s.groupeId,
      semestre: s.semestre,
      salleId: s.salleId,
      jour: s.jour,
      heureDebut: s.heureDebut,
      heureFin: s.heureFin,
      type: s.type,
    );
    final list = await ds.getSeances();
    final exists = list.any((x) => x.id == s.id);
    if (exists) {
      await ds.updateSeance(model);
    } else {
      await ds.insertSeance(model);
    }
  }

  @override
  Future<void> delete(String id) => ds.deleteSeance(id);
}
