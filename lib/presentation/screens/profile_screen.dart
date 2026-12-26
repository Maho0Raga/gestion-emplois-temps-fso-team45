import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/utilisateur.dart';

class ProfileScreen extends StatefulWidget {
  final Utilisateur user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _photoPath;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadPhoto();
  }

  Future<void> _loadPhoto() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _photoPath = prefs.getString('photo_${widget.user.id}');
    });
  }

  Future<void> _pick(ImageSource source) async {
    final file = await _picker.pickImage(source: source, imageQuality: 75, maxWidth: 900);
    if (file == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final saved = await File(file.path).copy('${dir.path}/profile_${widget.user.id}.jpg');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('photo_${widget.user.id}', saved.path);
    if (!mounted) return;
    setState(() => _photoPath = saved.path);
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundImage: _photoPath != null ? FileImage(File(_photoPath!)) : null,
                  child: _photoPath == null ? const Icon(Icons.person, size: 40) : null,
                ),
                const SizedBox(height: 12),
                Text(user.nomComplet, style: Theme.of(context).textTheme.titleMedium),
                Text(_roleLabel(user.role), style: TextStyle(color: Colors.grey[700])),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Caméra'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galerie'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(leading: const Icon(Icons.badge_outlined), title: const Text('Nom'), subtitle: Text(user.nomComplet)),
                ListTile(leading: const Icon(Icons.email_outlined), title: const Text('Email'), subtitle: Text(user.email)),
                ListTile(leading: const Icon(Icons.school_outlined), title: const Text('Rôle'), subtitle: Text(_roleLabel(user.role))),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'La photo de profil est enregistrée localement sur l\'appareil.',
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _roleLabel(RoleUtilisateur role) {
    switch (role) {
      case RoleUtilisateur.admin:
        return 'Administrateur';
      case RoleUtilisateur.enseignant:
        return 'Enseignant';
      case RoleUtilisateur.etudiant:
        return 'Étudiant';
    }
  }
}
