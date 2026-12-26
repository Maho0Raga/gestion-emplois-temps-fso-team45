import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/salle.dart';
import '../../providers/data_provider.dart';

class ManageSallesScreen extends StatelessWidget {
  const ManageSallesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Salles')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: data.salles.length,
        itemBuilder: (context, i) {
          final s = data.salles[i];
          return Card(
            child: ListTile(
              title: Text(s.nom),
              subtitle: Text('${s.type} • ${s.capacite} places'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _openForm(context, salle: s)),
                  IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _confirmDelete(context, s)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, Salle s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer'),
        content: Text('Supprimer la salle "${s.nom}" ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<DataProvider>().deleteSalle(s.id);
    }
  }

  void _openForm(BuildContext context, {Salle? salle}) {
    final nom = TextEditingController(text: salle?.nom ?? '');
    final type = TextEditingController(text: salle?.type ?? 'Cours');
    final capacite = TextEditingController(text: salle?.capacite.toString() ?? '30');
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(salle == null ? 'Ajouter une salle' : 'Modifier la salle'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(controller: nom, decoration: const InputDecoration(labelText: 'Nom'), validator: _req),
              const SizedBox(height: 10),
              TextFormField(controller: type, decoration: const InputDecoration(labelText: 'Type (Cours/TD/TP)')),
              const SizedBox(height: 10),
              TextFormField(controller: capacite, decoration: const InputDecoration(labelText: 'Capacité'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final data = context.read<DataProvider>();
              final s = Salle(
                id: salle?.id ?? data.newId(),
                nom: nom.text.trim(),
                type: type.text.trim().isEmpty ? 'Cours' : type.text.trim(),
                capacite: int.tryParse(capacite.text.trim()) ?? 30,
              );
              await data.saveSalle(s);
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
