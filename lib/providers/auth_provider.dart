import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  String _userName = "";

  bool get isAuthenticated => _isAuthenticated;
  String get userName => _userName;

  // Cargar lista de usuarios desde el JSON en assets
  Future<List<dynamic>> _loadUsers() async {
    final String response =
        await rootBundle.loadString('assets/data/users.json');
    return json.decode(response);
  }

  // LOGIN DEPURADO
  Future<bool> login(String email, String password) async {
    final users = await _loadUsers();

    // Buscar usuario sin usar firstWhere (evita errores)
    final user = users.firstWhere(
      (u) =>
          u['email'].toString().trim() == email.trim() &&
          u['password'].toString().trim() == password.trim(),
      orElse: () => null, // <-- Esto ahora sí es seguro para dynamic
    );

    if (user != null) {
      _isAuthenticated = true;
      _userName = user['nombre'].toString();
      notifyListeners();
      return true;
    }

    return false; // Datos incorrectos
  }

  void logout() {
    _isAuthenticated = false;
    _userName = "";
    notifyListeners();
  }
}


// import 'dart:convert';
// import 'package:flutter/services.dart';
// import 'package:flutter/material.dart';


// class AuthProvider extends ChangeNotifier {
//   bool _isAuthenticated = false;
//   String _userName = "";

//   bool get isAuthenticated => _isAuthenticated;
//   String get userName => _userName;

//   // Cargar lista de usuarios desde el JSON
//   Future<List<dynamic>> _loadUsers() async {
//     final String response = await rootBundle.loadString('assets/data/users.json');
//     return json.decode(response);
//   }

//   // LOGIN usando el contenido real del JSON
//   Future<bool> login(String email, String password) async {
//     final users = await _loadUsers();

//     final user = users.firstWhere(
//       (u) =>
//           u['email'] == email.trim() &&
//           u['password'] == password.trim(),
//       orElse: () => null,
//     );

//     if (user != null) {
//       _isAuthenticated = true;
//       _userName = user['nombre']; // ← Nombre real Sofía Castro
//       notifyListeners();
//       return true;
//     }

//     return false; // Usuario o contraseña incorrectos
//   }

//   void logout() {
//     _isAuthenticated = false;
//     _userName = "";
//     notifyListeners();
//   }
// }
