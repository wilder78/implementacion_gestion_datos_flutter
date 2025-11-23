import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  String _userName = "";  // ← Agregado

  bool get isAuthenticated => _isAuthenticated;
  String get userName => _userName; // ← Agregado

  // Login simulado
  Future<bool> login(String email, String password) async {
    // Aquí puedes agregar validaciones reales si quieres
    _isAuthenticated = true;

    // Simulamos guardar nombre basado en el email
    _userName = email.split('@')[0]; 

    notifyListeners();
    return true;
  }

  void logout() {
    _isAuthenticated = false;
    _userName = "";
    notifyListeners();
  }
}

