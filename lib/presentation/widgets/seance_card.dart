import 'package:flutter/material.dart';
import '../../domain/entities/matiere.dart';
import '../../domain/entities/salle.dart';
import '../../domain/entities/seance.dart';
import '../../domain/entities/utilisateur.dart';

class SeanceCard extends StatelessWidget {
  final Seance seance;
  final Matiere? matiere;
  final Salle? salle;
  final Utilisateur? enseignant;
  final String? sousTitre;
  final VoidCallback? onTap;

  const SeanceCard({
    super.key,
    required this.seance,
    this.matiere,
    this.salle,
    this.enseignant,
    this.sousTitre,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(matiere?.couleur);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 64,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      matiere?.nom ?? 'Matière',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${seance.heureDebut} - ${seance.heureFin}  •  ${seance.type}',
                      style: TextStyle(color: Colors.grey[700], fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sousTitre ?? _defaultSubtitle(),
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  String _defaultSubtitle() {
    final parts = <String>[];
    if (salle != null) parts.add(salle!.nom);
    if (enseignant != null) parts.add(enseignant!.nomComplet);
    return parts.join(' • ');
  }

  Color _parseColor(String? hex) {
    if (hex == null) return Colors.blueGrey;
    try {
      return Color(int.parse(hex));
    } catch (_) {
      return Colors.blueGrey;
    }
  }
}
