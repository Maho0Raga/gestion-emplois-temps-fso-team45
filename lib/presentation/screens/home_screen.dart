import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/utilisateur.dart';
import '../providers/auth_provider.dart';
import 'admin/admin_dashboard.dart';
import 'enseignant/enseignant_home.dart';
import 'etudiant/etudiant_home.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) {
      return const LoginScreen();
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: Row(
          children: [
            Image.asset('assets/images/ump_logo.png', height: 34),
            const SizedBox(width: 8),
            Expanded(child: Text(_title(user.role), overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Profil',
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ProfileScreen(user: user)),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(child: Text(user.prenom, style: const TextStyle(fontSize: 14))),
          ),
          IconButton(
            tooltip: 'Déconnexion',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: _body(user),
    );
  }

  String _title(RoleUtilisateur role) {
    switch (role) {
      case RoleUtilisateur.admin:
        return 'Espace Administrateur';
      case RoleUtilisateur.enseignant:
        return 'Espace Enseignant';
      case RoleUtilisateur.etudiant:
        return 'Espace Étudiant';
    }
  }

  Widget _body(Utilisateur user) {
    switch (user.role) {
      case RoleUtilisateur.admin:
        return const AdminDashboard();
      case RoleUtilisateur.enseignant:
        return EnseignantHome(user: user);
      case RoleUtilisateur.etudiant:
        return EtudiantHome(user: user);
    }
  }
}
