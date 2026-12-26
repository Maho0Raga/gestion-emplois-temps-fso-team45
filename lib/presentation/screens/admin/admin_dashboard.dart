import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/data_provider.dart';
import 'manage_groupes_screen.dart';
import 'manage_matieres_screen.dart';
import 'manage_salles_screen.dart';
import 'manage_seances_screen.dart';
import 'manage_enseignants_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    return RefreshIndicator(
      onRefresh: () => context.read<DataProvider>().loadAll(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Tableau de bord', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            '${AppConstants.universite} • ${AppConstants.faculte}',
            style: TextStyle(color: Colors.grey[700]),
          ),
          Text(
            '${AppConstants.filiere} • Semestres S1, S3 et S5 • 2026/2027',
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _StatCard(label: 'Groupes', value: '${data.groupes.length}', icon: Icons.groups_outlined),
              _StatCard(label: 'Matières', value: '${data.matieres.length}', icon: Icons.menu_book_outlined),
              _StatCard(label: 'Salles', value: '${data.salles.length}', icon: Icons.meeting_room_outlined),
              _StatCard(label: 'Séances', value: '${data.seances.length}', icon: Icons.calendar_month_outlined),
            ],
          ),
          const SizedBox(height: 20),
          Text('Gestion', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _MenuTile(
            icon: Icons.calendar_month,
            title: 'Emplois du temps (séances)',
            subtitle: 'Créer, modifier, supprimer des séances',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageSeancesScreen())),
          ),
          _MenuTile(
            icon: Icons.groups,
            title: 'Groupes',
            subtitle: 'Filières et groupes',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageGroupesScreen())),
          ),
          _MenuTile(
            icon: Icons.menu_book,
            title: 'Matières',
            subtitle: 'Modules et matières',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageMatieresScreen())),
          ),
          _MenuTile(
            icon: Icons.meeting_room,
            title: 'Salles',
            subtitle: 'Salles de cours, TD, TP',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageSallesScreen())),
          ),
          _MenuTile(
            icon: Icons.person,
            title: 'Enseignants',
            subtitle: 'Comptes enseignants',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageEnseignantsScreen())),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(label, style: TextStyle(color: Colors.grey[700], fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _MenuTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
