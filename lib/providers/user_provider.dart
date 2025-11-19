import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../models/user_model.dart';

class UserProvider extends ChangeNotifier {
  User? _currentUser;
  final Box<User> _userBox = Hive.box<User>('users');
  final Box _settingsBox = Hive.box('settings');

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  UserProvider() {
    _loadCurrentUser();
  }

  void _loadCurrentUser() {
    final userId = _settingsBox.get('currentUserId');
    if (userId != null) {
      _currentUser = _userBox.get(userId);
      notifyListeners();
    }
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  // RF-01: Registro de Usuario
  Future<bool> register(String name, String email, String password) async {
    try {
      // Verificar si el correo ya existe
      final existingUser = _userBox.values.firstWhere(
            (user) => user.email.toLowerCase() == email.toLowerCase(),
        orElse: () => User(
          id: '',
          name: '',
          email: '',
          passwordHash: '',
          createdAt: DateTime.now(),
        ),
      );

      if (existingUser.id.isNotEmpty) {
        return false; // Usuario ya existe
      }

      final userId = DateTime.now().millisecondsSinceEpoch.toString();
      final newUser = User(
        id: userId,
        name: name,
        email: email,
        passwordHash: _hashPassword(password),
        createdAt: DateTime.now(),
      );

      await _userBox.put(userId, newUser);
      _currentUser = newUser;
      await _settingsBox.put('currentUserId', userId);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error en registro: $e');
      return false;
    }
  }

  // RF-02: Inicio de Sesión
  Future<bool> login(String email, String password) async {
    try {
      final passwordHash = _hashPassword(password);
      final user = _userBox.values.firstWhere(
            (user) =>
        user.email.toLowerCase() == email.toLowerCase() &&
            user.passwordHash == passwordHash,
        orElse: () => User(
          id: '',
          name: '',
          email: '',
          passwordHash: '',
          createdAt: DateTime.now(),
        ),
      );

      if (user.id.isEmpty) {
        return false;
      }

      user.lastLogin = DateTime.now();
      await user.save();

      _currentUser = user;
      await _settingsBox.put('currentUserId', user.id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error en login: $e');
      return false;
    }
  }

  // RF-14: Gestión de Perfil
  Future<bool> updateProfile({
    String? name,
    String? photoUrl,
    String? newPassword,
  }) async {
    if (_currentUser == null) return false;

    try {
      if (name != null) _currentUser!.name = name;
      if (photoUrl != null) _currentUser!.photoUrl = photoUrl;
      if (newPassword != null) {
        _currentUser!.passwordHash = _hashPassword(newPassword);
      }

      await _currentUser!.save();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error actualizando perfil: $e');
      return false;
    }
  }

  // RF-15: Cerrar Sesión
  Future<void> logout() async {
    _currentUser = null;
    await _settingsBox.delete('currentUserId');
    notifyListeners();
  }
}