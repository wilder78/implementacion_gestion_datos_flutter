import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  String _userName = "";
  int? _userRole;
  String? _errorMessage;

  bool get isAuthenticated => _isAuthenticated;
  String get userName => _userName;
  int? get userRole => _userRole;
  String? get errorMessage => _errorMessage;

  Future<bool> login(String email, String password) async {
    _errorMessage = null;

    try {
      final url = Uri.parse("http://10.0.2.2:8080/api/auth/login");

      final response = await http
          .post(
            url,
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"email": email, "password": password}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["user"] != null && data["user"] is Map) {
          final user = data["user"];

          _isAuthenticated = true;
          _userName = user["nombre"]?.toString() ?? "Usuario";
          _userRole = user["idRol"] as int? ?? 0;

          notifyListeners();
          return true;
        } else {
          _errorMessage = "Respuesta del servidor inválida";
          return false;
        }
      }

      if (response.statusCode == 401) {
        _errorMessage = "Credenciales incorrectas";
        return false;
      }

      if (response.statusCode == 404) {
        _errorMessage = "Endpoint no encontrado (404)";
        return false;
      }

      if (response.statusCode == 500) {
        _errorMessage = "Error interno del servidor (500)";
        return false;
      }

      _errorMessage = "Error del servidor (${response.statusCode})";
      return false;
    } on TimeoutException {
      _errorMessage = "El servidor no responde (timeout)";
      return false;
    } on SocketException {
      _errorMessage = "Sin conexión a internet o servidor no accesible";
      return false;
    } on FormatException {
      _errorMessage = "Respuesta inválida del servidor";
      return false;
    } catch (e) {
      _errorMessage = "Error inesperado: $e";
      return false;
    }
  }

  void logout() {
    _isAuthenticated = false;
    _userName = "";
    _userRole = null;
    _errorMessage = null;
    notifyListeners();
  }
}


// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// class AuthProvider extends ChangeNotifier {
//   bool _isAuthenticated = false;
//   String _userName = "";
//   int? _userRole;
//   String? _errorMessage;

//   bool get isAuthenticated => _isAuthenticated;
//   String get userName => _userName;
//   int? get userRole => _userRole;
//   String? get errorMessage => _errorMessage;

//   // LOGIN DESDE API
//   Future<bool> login(String email, String password) async {
//     _errorMessage = null;

//     debugPrint('═══════════════════════════════════════');
//     debugPrint('🔐 AUTH PROVIDER - INICIANDO LOGIN');
//     debugPrint('📧 Email recibido: $email');
//     debugPrint('🔑 Password length: ${password.length}');
//     debugPrint('═══════════════════════════════════════');

//     try {
//       final url = Uri.parse("http://10.0.2.2:8080/api/auth/login");

//       debugPrint('🌐 URL del endpoint: $url');
//       debugPrint('📤 Enviando request...');

//       final response = await http
//           .post(
//             url,
//             headers: {"Content-Type": "application/json"},
//             body: jsonEncode({"email": email, "password": password}),
//           )
//           .timeout(
//             const Duration(seconds: 10),
//             onTimeout: () {
//               debugPrint('⏱️ TIMEOUT: El servidor no respondió en 10 segundos');
//               throw TimeoutException('Timeout: El servidor no responde');
//             },
//           );

//       debugPrint('═══════════════════════════════════════');
//       debugPrint('📡 RESPUESTA DEL SERVIDOR');
//       debugPrint('Status code: ${response.statusCode}');
//       debugPrint('Response body: ${response.body}');
//       debugPrint('═══════════════════════════════════════');

//       // Manejo de diferentes códigos de estado
//       if (response.statusCode == 200) {
//         debugPrint('✅ Status 200 - Procesando respuesta...');

//         final data = jsonDecode(response.body);
//         debugPrint('🔍 JSON decodificado: $data');
//         debugPrint('🔍 Tipo de data["data"]: ${data["data"]?.runtimeType}');

//         // ✅ CÓDIGO CORREGIDO:
//         if (data["user"] != null && data["user"] is Map) {
//           final user = data["user"];

//           _isAuthenticated = true;
//           _userName = user["nombre"]?.toString() ?? "Usuario";
//           _userRole = user["idRol"] as int? ?? 0;

//           debugPrint('✅✅✅ LOGIN EXITOSO ✅✅✅');
//           debugPrint('👤 Usuario: $_userName');
//           debugPrint('🎭 Rol: $_userRole');
//           debugPrint('═══════════════════════════════════════');

//           notifyListeners();
//           return true;
//         } else {
//           _errorMessage = "Respuesta del servidor inválida";
//           debugPrint('❌ ERROR: data["data"] es null o no es un Map');
//           debugPrint('❌ Valor de data["data"]: ${data["data"]}');
//           debugPrint('═══════════════════════════════════════');
//           return false;
//         }
//       } else if (response.statusCode == 401) {
//         _errorMessage = "Credenciales incorrectas";
//         debugPrint('🔐 ERROR 401: Credenciales incorrectas');
//         debugPrint('Response: ${response.body}');
//         debugPrint('═══════════════════════════════════════');
//         return false;
//       } else if (response.statusCode == 404) {
//         _errorMessage = "Endpoint no encontrado (404)";
//         debugPrint('🔍 ERROR 404: Endpoint no existe');
//         debugPrint('¿Está corriendo el backend en el puerto 8080?');
//         debugPrint('═══════════════════════════════════════');
//         return false;
//       } else if (response.statusCode == 500) {
//         _errorMessage = "Error interno del servidor (500)";
//         debugPrint('⚠️ ERROR 500: Error en el servidor');
//         debugPrint('Response: ${response.body}');
//         debugPrint('═══════════════════════════════════════');
//         return false;
//       } else {
//         _errorMessage = "Error del servidor (${response.statusCode})";
//         debugPrint('⚠️ ERROR ${response.statusCode}');
//         debugPrint('Response: ${response.body}');
//         debugPrint('═══════════════════════════════════════');
//         return false;
//       }
//     } on TimeoutException catch (e) {
//       _errorMessage = "El servidor no responde (timeout)";
//       debugPrint('═══════════════════════════════════════');
//       debugPrint('⏱️ TIMEOUT EXCEPTION');
//       debugPrint('Error: $e');
//       debugPrint('🔧 SOLUCIÓN: Verifica que el backend esté corriendo');
//       debugPrint('═══════════════════════════════════════');
//       return false;
//     } on SocketException catch (e) {
//       _errorMessage = "Sin conexión a internet o servidor no accesible";
//       debugPrint('═══════════════════════════════════════');
//       debugPrint('📡 SOCKET EXCEPTION (Error de red)');
//       debugPrint('Error: $e');
//       debugPrint('🔧 POSIBLES CAUSAS:');
//       debugPrint('   1. El backend no está corriendo');
//       debugPrint('   2. Puerto incorrecto (¿es 8080?)');
//       debugPrint('   3. Firewall bloqueando');
//       debugPrint('═══════════════════════════════════════');
//       return false;
//     } on FormatException catch (e) {
//       _errorMessage = "Respuesta inválida del servidor (JSON mal formado)";
//       debugPrint('═══════════════════════════════════════');
//       debugPrint('📄 FORMAT EXCEPTION (JSON inválido)');
//       debugPrint('Error: $e');
//       debugPrint('Response body era: ${e.source}');
//       debugPrint('═══════════════════════════════════════');
//       return false;
//     } catch (e, stackTrace) {
//       _errorMessage = "Error inesperado: $e";
//       debugPrint('═══════════════════════════════════════');
//       debugPrint('🚨 EXCEPCIÓN GENERAL NO CAPTURADA');
//       debugPrint('Error: $e');
//       debugPrint('Stack trace:');
//       debugPrint('$stackTrace');
//       debugPrint('═══════════════════════════════════════');
//       return false;
//     }
//   }

//   void logout() {
//     debugPrint('═══════════════════════════════════════');
//     debugPrint('🚪 LOGOUT - Cerrando sesión');
//     debugPrint('═══════════════════════════════════════');

//     _isAuthenticated = false;
//     _userName = "";
//     _userRole = null;
//     _errorMessage = null;
//     notifyListeners();
//   }
// }
