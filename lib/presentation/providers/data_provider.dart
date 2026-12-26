import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/groupe.dart';
import '../../domain/entities/matiere.dart';
import '../../domain/entities/salle.dart';
import '../../domain/entities/seance.dart';
import '../../domain/entities/utilisateur.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/groupe_repository.dart';
import '../../domain/repositories/matiere_repository.dart';
import '../../domain/repositories/salle_repository.dart';
import '../../domain/repositories/seance_repository.dart';

class DataProvider extends ChangeNotifier {
  final GroupeRepository groupeRepo;
  final MatiereRepository matiereRepo;
  final SalleRepository salleRepo;
  final SeanceRepository seanceRepo;
  final AuthRepository authRepo;

  DataProvider({
    required this.groupeRepo,
    required this.matiereRepo,
    required this.salleRepo,
    required this.seanceRepo,
    required this.authRepo,
  });

  final _uuid = const Uuid();

  List<Groupe> groupes = [];
  List<Matiere> matieres = [];
  List<Salle> salles = [];
  List<Seance> seances = [];
  List<Utilisateur> enseignants = [];
  List<Utilisateur> etudiants = [];
  List<Utilisateur> utilisateurs = [];

  bool loading = false;

  Future<void> loadAll() async {
    loading = true;
    notifyListeners();
    groupes = await groupeRepo.getGroupes();
    matieres = await matiereRepo.getMatieres();
    salles = await salleRepo.getSalles();
    seances = await seanceRepo.getSeances();
    enseignants = await authRepo.getEnseignants();
    etudiants = await authRepo.getEtudiants();
    utilisateurs = await authRepo.getAllUtilisateurs();
    loading = false;
    notifyListeners();
  }

  // Helpers
  Groupe? getGroupeById(String? id) => id == null ? null : groupes.where((g) => g.id == id).cast<Groupe?>().firstWhere((e) => true, orElse: () => null);
  Matiere? getMatiereById(String id) => matieres.where((m) => m.id == id).cast<Matiere?>().firstWhere((e) => true, orElse: () => null);
  Salle? getSalleById(String id) => salles.where((s) => s.id == id).cast<Salle?>().firstWhere((e) => true, orElse: () => null);
  Utilisateur? getUserById(String id) => utilisateurs.where((u) => u.id == id).cast<Utilisateur?>().firstWhere((e) => true, orElse: () => null);

  List<Seance> seancesPourGroupe(String groupeId) {
    final groupe = getGroupeById(groupeId);
    final list = seances.where((s) {
      if (s.groupeId == groupeId) return true;
      return s.groupeId == null && groupe != null && s.semestre == groupe.niveau;
    }).toList();
    list.sort(_sortSeance);
    return list;
  }

  List<Seance> seancesPourEnseignant(String enseignantId) {
    final list = seances.where((s) => s.enseignantId == enseignantId).toList();
    list.sort(_sortSeance);
    return list;
  }

  int _sortSeance(Seance a, Seance b) {
    const jours = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi'];
    final ja = jours.indexOf(a.jour);
    final jb = jours.indexOf(b.jour);
    if (ja != jb) return ja.compareTo(jb);
    return a.heureDebut.compareTo(b.heureDebut);
  }

  String newId() => _uuid.v4().substring(0, 8);

  // Groupes
  Future<void> saveGroupe(Groupe g) async { await groupeRepo.save(g); await loadAll(); }
  Future<void> deleteGroupe(String id) async { await groupeRepo.delete(id); await loadAll(); }

  // Matieres
  Future<void> saveMatiere(Matiere m) async { await matiereRepo.save(m); await loadAll(); }
  Future<void> deleteMatiere(String id) async { await matiereRepo.delete(id); await loadAll(); }

  // Salles
  Future<void> saveSalle(Salle s) async { await salleRepo.save(s); await loadAll(); }
  Future<void> deleteSalle(String id) async { await salleRepo.delete(id); await loadAll(); }

  // Utilisateurs
  Future<void> saveUtilisateur(Utilisateur u) async { await authRepo.saveUtilisateur(u); await loadAll(); }
  Future<void> deleteUtilisateur(String id) async { await authRepo.deleteUtilisateur(id); await loadAll(); }

  // Seances + conflit
  String? verifierConflit(Seance s, {String? ignoreId}) {
    int toMin(String h) {
      final p = h.split(':');
      return int.parse(p[0]) * 60 + int.parse(p[1]);
    }
    final debut = toMin(s.heureDebut);
    final fin = toMin(s.heureFin);
    if (fin <= debut) return "L'heure de fin doit être après l'heure de début.";

    for (final autre in seances) {
      if (ignoreId != null && autre.id == ignoreId) continue;
      if (autre.jour != s.jour) continue;
      final aDebut = toMin(autre.heureDebut);
      final aFin = toMin(autre.heureFin);
      final chevauche = debut < aFin && fin > aDebut;
      if (!chevauche) continue;
      if (autre.salleId == s.salleId) return 'Conflit: la salle est déjà occupée sur ce créneau.';
      if (autre.enseignantId == s.enseignantId) return "Conflit: l'enseignant a déjà une séance sur ce créneau.";
      final publicA = _publicCible(autre);
      final publicB = _publicCible(s);
      if (publicA.any(publicB.contains)) return 'Conflit: un groupe a déjà une séance sur ce créneau.';
    }
    return null;
  }

  Future<String?> saveSeance(Seance s, {String? ignoreId}) async {
    final conflit = verifierConflit(s, ignoreId: ignoreId);
    if (conflit != null) return conflit;
    await seanceRepo.save(s);
    await loadAll();
    return null;
  }

  Future<void> deleteSeance(String id) async { await seanceRepo.delete(id); await loadAll(); }

  /// Groupes concernés par une séance : un cours sans groupe est commun au semestre.
  Set<String> _publicCible(Seance s) {
    if (s.groupeId != null) return {s.groupeId!};
    return groupes.where((g) => g.niveau == s.semestre).map((g) => g.id).toSet();
  }
}
