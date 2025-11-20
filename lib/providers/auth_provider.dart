import 'package:flutter/material.dart';

// Este es el estado que manejará el Login (Requerimiento 1)
class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false; // Estado inicial: no logueado
  
  bool get isAuthenticated => _isAuthenticated;

  // Función temporal para probar que el provider funciona
  void login() {
    _isAuthenticated = true;
    notifyListeners(); // Notifica a las vistas que algo cambió
  }
}