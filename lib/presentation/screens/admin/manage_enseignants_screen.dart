import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/utilisateur.dart';
import '../../providers/data_provider.dart';

class ManageEnseignantsScreen extends StatelessWidget {
  const ManageEnseignantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Enseignants')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: data.enseignants.length,
        itemBuilder: (context, i) {
          final e = data.enseignants[i];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(e.nomComplet),
              subtitle: Text(e.email),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _openForm(context, enseignant: e)),
                  IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _confirmDelete(context, e)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, Utilisateur e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer'),
        content: Text('Supprimer l\'enseignant "${e.nomComplet}" ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<DataProvider>().deleteUtilisateur(e.id);
    }
  }

  void _openForm(BuildContext context, {Utilisateur? enseignant}) {
    final nom = TextEditingController(text: enseignant?.nom ?? '');
    final prenom = TextEditingController(text: enseignant?.prenom ?? '');
    final email = TextEditingController(text: enseignant?.email ?? '');
    final mdp = TextEditingController(text: enseignant?.motDePasse ?? '');
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(enseignant == null ? 'Ajouter un enseignant' : 'Modifier l\'enseignant'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(controller: nom, decoration: const InputDecoration(labelText: 'Nom'), validator: _req),
                const SizedBox(height: 10),
                TextFormField(controller: prenom, decoration: const InputDecoration(labelText: 'Prénom'), validator: _req),
                const SizedBox(height: 10),
                TextFormField(controller: email, decoration: const InputDecoration(labelText: 'Email'), validator: _req),
                const SizedBox(height: 10),
                TextFormField(controller: mdp, decoration: const InputDecoration(labelText: 'Mot de passe'), validator: _req),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final data = context.read<DataProvider>();
              final u = Utilisateur(
                id: enseignant?.id ?? data.newId(),
                nom: nom.text.trim(),
                prenom: prenom.text.trim(),
                email: email.text.trim(),
                motDePasse: mdp.text.trim(),
                role: RoleUtilisateur.enseignant,
              );
              await data.saveUtilisateur(u);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  static String? _req(String? v) => (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null;
}
