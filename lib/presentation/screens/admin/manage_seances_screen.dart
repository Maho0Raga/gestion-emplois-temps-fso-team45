import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/seance.dart';
import '../../providers/data_provider.dart';
import '../../widgets/seance_card.dart';
import '../seance_detail_screen.dart';

class ManageSeancesScreen extends StatefulWidget {
  const ManageSeancesScreen({super.key});

  @override
  State<ManageSeancesScreen> createState() => _ManageSeancesScreenState();
}

class _ManageSeancesScreenState extends State<ManageSeancesScreen> {
  String? _groupeId;
  bool _filtreInitialise = false;
  String _jour = 'Tous';

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    final groupes = data.groupes;
    if (!_filtreInitialise && groupes.isNotEmpty) {
      _groupeId = groupes.first.id;
      _filtreInitialise = true;
    }

    final groupe = _groupeId == null ? null : data.getGroupeById(_groupeId!);
    final filtered = data.seances.where((s) {
      final okGroupe = _groupeId == null ||
          s.groupeId == _groupeId ||
          (s.groupeId == null && groupe != null && s.semestre == groupe.niveau);
      final okJour = _jour == 'Tous' || s.jour == _jour;
      return okGroupe && okJour;
    }).toList()
      ..sort((a, b) {
        const jours = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi'];
        final c = jours.indexOf(a.jour).compareTo(jours.indexOf(b.jour));
        if (c != 0) return c;
        return a.heureDebut.compareTo(b.heureDebut);
      });

    return Scaffold(
      appBar: AppBar(title: const Text('Emplois du temps')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _groupeId,
                    decoration: const InputDecoration(labelText: 'Groupe'),
                    items: [
                      const DropdownMenuItem<String>(value: null, child: Text('Tous les groupes')),
                      ...groupes.map((g) => DropdownMenuItem(value: g.id, child: Text('${g.nom} (${g.niveau})'))),
                    ],
                    onChanged: (v) => setState(() => _groupeId = v),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _jour,
                    decoration: const InputDecoration(labelText: 'Jour'),
                    items: ['Tous', ...AppConstants.jours]
                        .map((j) => DropdownMenuItem(value: j, child: Text(j)))
                        .toList(),
                    onChanged: (v) => setState(() => _jour = v ?? 'Tous'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Aucune séance trouvée.'))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final s = filtered[i];
                      final matiere = data.getMatiereById(s.matiereId);
                      final salle = data.getSalleById(s.salleId);
                      final ens = data.getUserById(s.enseignantId);
                      final groupe = data.getGroupeById(s.groupeId);
                      return Column(
                        children: [
                          SeanceCard(
                            seance: s,
                            matiere: matiere,
                            salle: salle,
                            enseignant: ens,
                            sousTitre: '${s.jour} • ${salle?.nom ?? ''} • ${groupe?.nom ?? '${s.semestre} (commun)'}',
                            onTap: () => Navigator.push(context, MaterialPageRoute(
                              builder: (_) => SeanceDetailScreen(seance: s, matiere: matiere, salle: salle, enseignant: ens, groupe: groupe),
                            )),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _openForm(context, seance: s),
                                  icon: const Icon(Icons.edit, size: 18),
                                  label: const Text('Modifier'),
                                ),
                                TextButton.icon(
                                  onPressed: () => _delete(context, s),
                                  icon: const Icon(Icons.delete_outline, size: 18),
                                  label: const Text('Supprimer'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, Seance s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer'),
        content: const Text('Supprimer cette séance ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<DataProvider>().deleteSeance(s.id);
    }
  }

  void _openForm(BuildContext context, {Seance? seance}) {
    final data = context.read<DataProvider>();
    if (data.groupes.isEmpty || data.matieres.isEmpty || data.salles.isEmpty || data.enseignants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ajoutez d\'abord groupes, matières, salles et enseignants.')),
      );
      return;
    }

    String matiereId = seance?.matiereId ?? data.matieres.first.id;
    String enseignantId = seance?.enseignantId ?? data.enseignants.first.id;
    String semestre = seance?.semestre ?? AppConstants.semestres.first;
    String? groupeId = seance?.groupeId;
    String salleId = seance?.salleId ?? data.salles.first.id;
    String jour = seance?.jour ?? 'Lundi';
    String type = seance?.type ?? 'Cours';
    final debutCtrl = TextEditingController(text: seance?.heureDebut ?? '08:30');
    final finCtrl = TextEditingController(text: seance?.heureFin ?? '10:30');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(seance == null ? 'Ajouter une séance' : 'Modifier la séance'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: matiereId,
                    decoration: const InputDecoration(labelText: 'Matière'),
                    items: data.matieres.map((m) => DropdownMenuItem(value: m.id, child: Text(m.nom))).toList(),
                    onChanged: (v) => setLocal(() => matiereId = v!),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: enseignantId,
                    decoration: const InputDecoration(labelText: 'Enseignant'),
                    items: data.enseignants.map((e) => DropdownMenuItem(value: e.id, child: Text(e.nomComplet))).toList(),
                    onChanged: (v) => setLocal(() => enseignantId = v!),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: semestre,
                    decoration: const InputDecoration(labelText: 'Semestre'),
                    items: AppConstants.semestres
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setLocal(() {
                      semestre = v!;
                      if (groupeId != null &&
                          data.getGroupeById(groupeId)?.niveau != semestre) {
                        groupeId = null;
                      }
                    }),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: groupeId,
                    decoration: const InputDecoration(labelText: 'Groupe / destinataire'),
                    items: [
                      const DropdownMenuItem<String>(value: null, child: Text('Cours commun au semestre')),
                      ...data.groupes
                          .where((g) => g.niveau == semestre)
                          .map((g) => DropdownMenuItem(value: g.id, child: Text(g.nom))),
                    ],
                    onChanged: (v) => setLocal(() => groupeId = v),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: salleId,
                    decoration: const InputDecoration(labelText: 'Salle'),
                    items: data.salles.map((s) => DropdownMenuItem(value: s.id, child: Text(s.nom))).toList(),
                    onChanged: (v) => setLocal(() => salleId = v!),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: jour,
                    decoration: const InputDecoration(labelText: 'Jour'),
                    items: AppConstants.jours.map((j) => DropdownMenuItem(value: j, child: Text(j))).toList(),
                    onChanged: (v) => setLocal(() => jour = v!),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: debutCtrl,
                          decoration: const InputDecoration(labelText: 'Début (HH:mm)'),
                          validator: _heure,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: finCtrl,
                          decoration: const InputDecoration(labelText: 'Fin (HH:mm)'),
                          validator: _heure,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: type,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: AppConstants.typesSeance.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (v) => setLocal(() => type = v!),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final s = Seance(
                  id: seance?.id ?? data.newId(),
                  matiereId: matiereId,
                  enseignantId: enseignantId,
                  groupeId: groupeId,
                  semestre: semestre,
                  salleId: salleId,
                  jour: jour,
                  heureDebut: debutCtrl.text.trim(),
                  heureFin: finCtrl.text.trim(),
                  type: type,
                );
                final err = await data.saveSeance(s, ignoreId: seance?.id);
                if (!ctx.mounted) return;
                if (err != null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                  return;
                }
                Navigator.pop(ctx);
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  static String? _heure(String? v) {
    if (v == null || v.trim().isEmpty) return 'Obligatoire';
    final r = RegExp(r'^\d{2}:\d{2}$');
    if (!r.hasMatch(v.trim())) return 'Format HH:mm';
    final p = v.trim().split(':');
    final h = int.parse(p[0]);
    final m = int.parse(p[1]);
    if (h < 0 || h > 23 || m < 0 || m > 59) return 'Heure invalide';
    return null;
  }
}
