import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/matiere.dart';
import '../../providers/data_provider.dart';

class ManageMatieresScreen extends StatelessWidget {
  const ManageMatieresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Matières')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: data.matieres.length,
        itemBuilder: (context, i) {
          final m = data.matieres[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(backgroundColor: _parseColor(m.couleur), radius: 10),
              title: Text(m.nom),
              subtitle: Text(m.code),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _openForm(context, matiere: m)),
                  IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _confirmDelete(context, m)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, Matiere m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer'),
        content: Text('Supprimer la matière "${m.nom}" ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<DataProvider>().deleteMatiere(m.id);
    }
  }

  void _openForm(BuildContext context, {Matiere? matiere}) {
    final nom = TextEditingController(text: matiere?.nom ?? '');
    final code = TextEditingController(text: matiere?.code ?? '');
    final couleur = TextEditingController(text: matiere?.couleur ?? '0xFF2E7D5B');
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(matiere == null ? 'Ajouter une matière' : 'Modifier la matière'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(controller: nom, decoration: const InputDecoration(labelText: 'Nom'), validator: _req),
              const SizedBox(height: 10),
              TextFormField(controller: code, decoration: const InputDecoration(labelText: 'Code'), validator: _req),
              const SizedBox(height: 10),
              TextFormField(controller: couleur, decoration: const InputDecoration(labelText: 'Couleur (hex ex: 0xFF2E7D5B)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final data = context.read<DataProvider>();
              final m = Matiere(
                id: matiere?.id ?? data.newId(),
                nom: nom.text.trim(),
                code: code.text.trim(),
                couleur: couleur.text.trim().isEmpty ? '0xFF2E7D5B' : couleur.text.trim(),
              );
              await data.saveMatiere(m);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  static String? _req(String? v) => (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null;
  static Color _parseColor(String hex) {
    try { return Color(int.parse(hex)); } catch (_) { return Colors.blueGrey; }
  }
}
