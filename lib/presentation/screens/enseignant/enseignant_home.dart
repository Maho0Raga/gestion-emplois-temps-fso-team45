import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../domain/entities/seance.dart';
import '../../../domain/entities/utilisateur.dart';
import '../../providers/data_provider.dart';
import '../../widgets/seance_card.dart';
import '../seance_detail_screen.dart';

class EnseignantHome extends StatefulWidget {
  final Utilisateur user;
  const EnseignantHome({super.key, required this.user});

  @override
  State<EnseignantHome> createState() => _EnseignantHomeState();
}

class _EnseignantHomeState extends State<EnseignantHome> {
  String _jour = AppDateUtils.jourActuel();

  @override
  void initState() {
    super.initState();
    if (!AppConstants.jours.contains(_jour)) _jour = 'Lundi';
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    final seances = data.seancesPourEnseignant(widget.user.id);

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
                Text('Vos séances de la semaine', style: TextStyle(color: Colors.grey[700])),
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
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: data.loading
              ? const Center(child: CircularProgressIndicator())
              : _buildList(context, data, seances),
        ),
      ],
    );
  }

  Widget _buildList(BuildContext context, DataProvider data, List<Seance> seances) {
    final list = seances.where((s) => s.jour == _jour).toList();
    if (list.isEmpty) {
      return Center(child: Text('Aucune séance pour $_jour.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final s = list[i];
        final matiere = data.getMatiereById(s.matiereId);
        final salle = data.getSalleById(s.salleId);
        final groupe = data.getGroupeById(s.groupeId);
        final destination = groupe?.nom ?? '${s.semestre} (cours commun)';
        return SeanceCard(
          seance: s,
          matiere: matiere,
          salle: salle,
          enseignant: widget.user,
          sousTitre: '${salle?.nom ?? ''} • $destination',
          onTap: () {
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => SeanceDetailScreen(
                seance: s, matiere: matiere, salle: salle, enseignant: widget.user, groupe: groupe,
              ),
            ));
          },
        );
      },
    );
  }
}
