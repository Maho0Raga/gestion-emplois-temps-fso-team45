import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/groupe.dart';
import '../../providers/data_provider.dart';

class ManageGroupesScreen extends StatelessWidget {
  const ManageGroupesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Groupes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: data.groupes.length,
        itemBuilder: (context, i) {
          final g = data.groupes[i];
          return Card(
            child: ListTile(
              title: Text(g.nom),
              subtitle: Text('${g.filiere} • ${g.niveau}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _openForm(context, groupe: g)),
                  IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _confirmDelete(context, g)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, Groupe g) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer'),
        content: Text('Supprimer le groupe "${g.nom}" ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<DataProvider>().deleteGroupe(g.id);
    }
  }

  void _openForm(BuildContext context, {Groupe? groupe}) {
    final nom = TextEditingController(text: groupe?.nom ?? '');
    final filiere = TextEditingController(text: groupe?.filiere ?? 'IA/DI');
    final niveau = TextEditingController(text: groupe?.niveau ?? 'S5');
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(groupe == null ? 'Ajouter un groupe' : 'Modifier le groupe'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(controller: nom, decoration: const InputDecoration(labelText: 'Nom du groupe'), validator: _req),
              const SizedBox(height: 10),
              TextFormField(controller: filiere, decoration: const InputDecoration(labelText: 'Filière'), validator: _req),
              const SizedBox(height: 10),
              TextFormField(controller: niveau, decoration: const InputDecoration(labelText: 'Niveau / Semestre'), validator: _req),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final data = context.read<DataProvider>();
              final g = Groupe(
                id: groupe?.id ?? data.newId(),
                nom: nom.text.trim(),
                filiere: filiere.text.trim(),
                niveau: niveau.text.trim(),
              );
              await data.saveGroupe(g);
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
