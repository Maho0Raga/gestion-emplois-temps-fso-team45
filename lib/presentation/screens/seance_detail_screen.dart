import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/groupe.dart';
import '../../domain/entities/matiere.dart';
import '../../domain/entities/salle.dart';
import '../../domain/entities/seance.dart';
import '../../domain/entities/utilisateur.dart';

class SeanceDetailScreen extends StatelessWidget {
  final Seance seance;
  final Matiere? matiere;
  final Salle? salle;
  final Utilisateur? enseignant;
  final Groupe? groupe;

  const SeanceDetailScreen({
    super.key,
    required this.seance,
    this.matiere,
    this.salle,
    this.enseignant,
    this.groupe,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détail de la séance')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(matiere?.nom ?? 'Matière', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(matiere?.code ?? '', style: TextStyle(color: Colors.grey[700])),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _row(Icons.school_outlined, 'Semestre', '${seance.semestre} • ${AppConstants.filiere}'),
          _row(Icons.category_outlined, 'Type', seance.type),
          _row(Icons.calendar_today_outlined, 'Jour', seance.jour),
          _row(Icons.access_time, 'Horaire', '${seance.heureDebut} - ${seance.heureFin}'),
          _row(Icons.meeting_room_outlined, 'Salle', salle != null ? '${salle!.nom} (${salle!.type})' : '-'),
          _row(Icons.person_outline, 'Enseignant', enseignant?.nomComplet ?? '-'),
          _row(
            Icons.groups_outlined,
            'Groupe',
            groupe != null ? '${groupe!.nom} - ${groupe!.filiere}' : 'Cours commun (${seance.semestre})',
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}
