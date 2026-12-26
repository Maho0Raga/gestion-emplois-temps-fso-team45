import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../domain/entities/seance.dart';
import '../../../domain/entities/utilisateur.dart';
import '../../providers/data_provider.dart';
import '../../widgets/seance_card.dart';
import '../seance_detail_screen.dart';

class EtudiantHome extends StatefulWidget {
  final Utilisateur user;
  const EtudiantHome({super.key, required this.user});

  @override
  State<EtudiantHome> createState() => _EtudiantHomeState();
}

class _EtudiantHomeState extends State<EtudiantHome> {
  String _jour = AppDateUtils.jourActuel();
  String _vue = 'jour';

  @override
  void initState() {
    super.initState();
    if (!AppConstants.jours.contains(_jour)) _jour = 'Lundi';
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    final groupeId = widget.user.groupeId;
    final groupe = groupeId == null ? null : data.getGroupeById(groupeId);
    final seances = groupeId == null ? <Seance>[] : data.seancesPourGroupe(groupeId);

    return Column(
      children: [
        Material(
          color: Theme.of(context).colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bonjour, ${widget.user.prenom}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  groupe != null
                      ? '${groupe.filiere} • ${groupe.niveau} • ${groupe.nom}'
                      : 'Aucun groupe assigné',
                  style: TextStyle(color: Colors.grey[700]),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Par jour'),
                      selected: _vue == 'jour',
                      onSelected: (_) => setState(() => _vue = 'jour'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Semaine'),
                      selected: _vue == 'semaine',
                      onSelected: (_) => setState(() => _vue = 'semaine'),
                    ),
                  ],
                ),
                if (_vue == 'jour') ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: AppConstants.jours.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (context, i) {
                        final j = AppConstants.jours[i];
                        return ChoiceChip(
                          label: Text(j.substring(0, 3)),
                          selected: _jour == j,
                          onSelected: (_) => setState(() => _jour = j),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: data.loading
              ? const Center(child: CircularProgressIndicator())
              : groupeId == null
                  ? const Center(child: Text('Contactez l\'administrateur pour vous assigner un groupe.'))
                  : _vue == 'jour'
                      ? _buildJour(context, data, seances)
                      : _buildSemaine(context, data, seances),
        ),
      ],
    );
  }

  Widget _buildJour(BuildContext context, DataProvider data, List<Seance> seances) {
    final list = seances.where((s) => s.jour == _jour).toList();
    if (list.isEmpty) {
      return Center(child: Text('Aucune séance pour $_jour.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      itemCount: list.length,
      itemBuilder: (context, i) => _card(context, data, list[i]),
    );
  }

  Widget _buildSemaine(BuildContext context, DataProvider data, List<Seance> seances) {
    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      children: AppConstants.jours.map((jour) {
        final list = seances.where((s) => s.jour == jour).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Text(jour, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            ),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text('Pas de séance', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              )
            else
              ...list.map((s) => _card(context, data, s)),
          ],
        );
      }).toList(),
    );
  }

  Widget _card(BuildContext context, DataProvider data, Seance s) {
    final matiere = data.getMatiereById(s.matiereId);
    final salle = data.getSalleById(s.salleId);
    final ens = data.getUserById(s.enseignantId);
    final groupe = data.getGroupeById(s.groupeId);
    return SeanceCard(
      seance: s,
      matiere: matiere,
      salle: salle,
      enseignant: ens,
      onTap: () {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => SeanceDetailScreen(
            seance: s, matiere: matiere, salle: salle, enseignant: ens, groupe: groupe,
          ),
        ));
      },
    );
  }
}
