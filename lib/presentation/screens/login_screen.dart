import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/utilisateur.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController(text: 'admin@fso.ma');
  final _passCtrl = TextEditingController(text: 'admin123');
  final _formKey = GlobalKey<FormState>();
  bool _obscure = true;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    final data = context.read<DataProvider>();
    await data.loadAll();
    if (!mounted) return;
    await context.read<AuthProvider>().tryRestoreSession(data.utilisateurs);
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    if (auth.isLoggedIn) {
      _goHome();
    } else {
      setState(() => _ready = true);
    }
  }

  void _goHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await context.read<AuthProvider>().login(_emailCtrl.text, _passCtrl.text);
    if (!mounted) return;
    if (ok) _goHome();
  }

  void _fillDemo(Utilisateur u) {
    _emailCtrl.text = u.email;
    _passCtrl.text = u.motDePasse;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final data = context.watch<DataProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 24),
                  Image.asset('assets/images/ump_logo.png', height: 110),
                  const SizedBox(height: 12),
                  Text(
                    'Gestion des emplois du temps',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${AppConstants.universite} • ${AppConstants.faculte}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${AppConstants.filiere} • S1 / S3 / S5',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 28),
                  if (!_ready || data.loading)
                    const Center(child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ))
                  else ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Connexion', style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _emailCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: Icon(Icons.email_outlined),
                                ),
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) => (v == null || v.trim().isEmpty) ? 'Email obligatoire' : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _passCtrl,
                                obscureText: _obscure,
                                decoration: InputDecoration(
                                  labelText: 'Mot de passe',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                                    onPressed: () => setState(() => _obscure = !_obscure),
                                  ),
                                ),
                                validator: (v) => (v == null || v.isEmpty) ? 'Mot de passe obligatoire' : null,
                              ),
                              if (auth.error != null) ...[
                                const SizedBox(height: 10),
                                Text(auth.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                              ],
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: auth.loading ? null : _submit,
                                child: auth.loading
                                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                    : const Text('Se connecter'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Comptes de démonstration', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    ..._demoAccounts(data.utilisateurs).map((u) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 16,
                            child: Text(u.prenom.isNotEmpty ? u.prenom[0] : '?'),
                          ),
                          title: Text(u.nomComplet),
                          subtitle: Text(_roleLabel(u.role)),
                          trailing: TextButton(
                            onPressed: () => _fillDemo(u),
                            child: const Text('Utiliser'),
                          ),
                        )),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Utilisateur> _demoAccounts(List<Utilisateur> users) {
    const ids = ['u_admin', 'u_ens1', 'u_et1', 'u_et4', 'u_et5'];
    return [for (final id in ids) ...users.where((u) => u.id == id)];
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

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }
}
