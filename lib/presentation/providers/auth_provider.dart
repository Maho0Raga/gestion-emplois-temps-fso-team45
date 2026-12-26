import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/utilisateur.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository repository;
  AuthProvider(this.repository);

  Utilisateur? _currentUser;
  bool _loading = false;
  String? _error;

  Utilisateur? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> tryRestoreSession(List<Utilisateur> users) async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('user_id');
    if (id == null) return;
    try {
      _currentUser = users.firstWhere((u) => u.id == id);
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> login(String email, String motDePasse) async {
    _loading = true;
    _error = null;
    notifyListeners();
    final user = await repository.login(email, motDePasse);
    _loading = false;
    if (user == null) {
      _error = 'Email ou mot de passe incorrect.';
      notifyListeners();
      return false;
    }
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', user.id);
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    notifyListeners();
  }
}
