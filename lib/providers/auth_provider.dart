import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
// Importamos el paquete para el almacenamiento seguro
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Importamos los modelos y providers necesarios
import '../models/user_model.dart';
import 'cart_provider.dart'; // NECESARIO para que logout pueda limpiar el carrito

class AuthProvider extends ChangeNotifier {
  // 1. Estados de la Sesión basados en UserModel
  UserModel? _currentUser;
  final _storage =
      const FlutterSecureStorage(); // Instancia de almacenamiento seguro
  String? _errorMessage;

  // Getters actualizados
  bool get isAuthenticated => _currentUser != null;
  String get userName => _currentUser?.nombre ?? "";
  int? get userRole => _currentUser?.idRol;
  String? get userToken => _currentUser?.token; // Nuevo Getter para el token
  String? get userId =>
      _currentUser?.idUsuario.toString(); // Nuevo Getter para el ID
  String? get errorMessage => _errorMessage;

  final String _loginUrl = "http://10.0.2.2:8080/api/auth/login";
  final String _registerUrl = "http://10.0.2.2:8080/api/users";
  final Duration _timeout = const Duration(seconds: 10);

  // --- A. LÓGICA DE INICIO AUTOMÁTICO AL ARRANCAR LA APP ---
  Future<void> autoLogin() async {
    final token = await _storage.read(key: 'userToken');
    final userId = await _storage.read(key: 'userId');

    if (token == null || userId == null) return;

    try {
      _currentUser = UserModel(
        idUsuario: userId,
        nombre: 'Cargando...',
        email: 'Cargando...',
        idEstado: 1,
        idRol: 4,
        token: token,
      );
      notifyListeners();
    } catch (_) {
      await logout(); // Limpiar si la reconstrucción falla.
    }
  }

  /* ============================================================
      LOGIN (CORREGIDO: Inyecta el token en el mapa de usuario)
  ============================================================ */
  Future<bool> login(String email, String password) async {
    _errorMessage = null;

    try {
      final response = await http
          .post(
            Uri.parse(_loginUrl),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"email": email, "password": password}),
          )
          .timeout(_timeout);

      if (response.statusCode != 200) return _handleHttpError(response);

      final data = jsonDecode(response.body); // { message, user: {...}, token: "..." }
      final userMap = _extractUser(data); // { idUsuario: 9, nombre: "..." }

      if (userMap == null) {
        _errorMessage =
            "Respuesta del servidor inválida: datos de usuario no encontrados.";
        return false;
      }

      // --- CORRECCIÓN CLAVE ---
      // 1. Verificar si el token existe en la RAIZ de la respuesta (data).
      if (!data.containsKey('token')) {
        _errorMessage = "La respuesta de login no contiene el token.";
        return false;
      }
      
      // 2. Inyectar el token en el userMap para que el UserModel lo pueda procesar.
      userMap['token'] = data['token'];

      final user = UserModel.fromJson(userMap);
      await _setUserSession(user);
      return true;
    } catch (e) {
      return _handleException(e);
    } finally {
      notifyListeners();
    }
  }

  /* ============================================================
      REGISTER (MODIFICADO para usar la misma lógica de inyección de token)
  ============================================================ */
  Future<bool> register(String nombre, String email, String password) async {
    _errorMessage = null;

    try {
      final response = await http
          .post(
            Uri.parse(_registerUrl),
            headers: {
              "Content-Type": "application/json",
              "Accept": "application/json",
            },
            body: jsonEncode({
              "nombre": nombre.trim(),
              "email": email.trim().toLowerCase(),
              "password": password,
              "idRol": 4, // Rol por defecto
              "idEstado": 1, // Estado por defecto
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 409) {
        _errorMessage = "El usuario ya existe con ese email.";
        return false;
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final userMap = _extractUser(data);

        if (userMap != null) {
          
          // --- CORRECCIÓN CLAVE ---
          // Si el registro devuelve un token en la RAIZ:
          if (data.containsKey('token')) {
            userMap['token'] = data['token']; // Inyectar el token
          } else {
            _errorMessage =
              "Registro exitoso, pero el servidor no devolvió el token.";
            return true;
          }
          
          final user = UserModel.fromJson(userMap);
          await _setUserSession(user);
          return true;
        }

        _errorMessage =
            "Registro exitoso, pero no se pudieron cargar los datos del usuario.";
        return true;
      }

      return _handleHttpError(response);
    } catch (e) {
      return _handleException(e);
    } finally {
      notifyListeners();
    }
  }

  /* ============================================================
      SETEAR SESIÓN DEL USUARIO
  ============================================================ */
  Future<void> _setUserSession(UserModel user) async {
    _currentUser = user;
    await _storage.write(key: 'userToken', value: user.token);
    await _storage.write(key: 'userId', value: user.idUsuario.toString());
  }

  /* ============================================================
      LOGOUT
  ============================================================ */
  Future<void> logout([BuildContext? context]) async {
    _currentUser = null;

    await _storage.delete(key: 'userToken');
    await _storage.delete(key: 'userId');

    if (context != null) {
      Provider.of<CartProvider>(context, listen: false).clearCart();
    }

    _errorMessage = null;
    notifyListeners();
  }

  // ============================================================
  // === MÉTODOS DE SOPORTE RESTAURADOS ===
  // ============================================================

  /* EXTRACCIÓN UNIFICADA DE DATOS DE USUARIO */
  Map<String, dynamic>? _extractUser(dynamic json) {
    if (json is! Map) return null;

    // Tu API devuelve el usuario bajo la clave "user"
    if (json["user"] is Map) return Map<String, dynamic>.from(json["user"]);
    if (json["data"] is Map) return Map<String, dynamic>.from(json["data"]);

    // O en la raíz, si tiene campos de usuario
    if (json.containsKey("nombre") || json.containsKey("idUsuario")) {
      return Map<String, dynamic>.from(json);
    }

    return null;
  }

  /* MANEJO DE ERRORES HTTP */
  bool _handleHttpError(http.Response response) {
    String bodyMessage = "Error del servidor (${response.statusCode})";
    try {
      final json = jsonDecode(response.body);
      if (json is Map && json["message"] is String) {
        bodyMessage = json["message"];
      } else if (json is Map && json["error"] is String) {
        bodyMessage = json["error"];
      }
    } catch (_) {
      // Ignorar si el cuerpo no es JSON
    }

    switch (response.statusCode) {
      case 400:
        _errorMessage = bodyMessage;
        break;
      case 401:
        _errorMessage = "Credenciales incorrectas o sesión expirada";
        break;
      case 404:
        _errorMessage = "Recurso no encontrado (404)";
        break;
      case 500:
        _errorMessage = "Error interno del servidor. Intenta más tarde.";
        break;
      default:
        _errorMessage = bodyMessage;
    }
    notifyListeners();
    return false;
  }

  /* MANEJO DE EXCEPCIONES */
  bool _handleException(dynamic e) {
    if (e is TimeoutException) {
      _errorMessage = "Tiempo de espera agotado. Verifica tu conexión.";
    } else if (e is SocketException) {
      _errorMessage =
          "No se pudo conectar al servidor. Asegúrate de que el backend esté corriendo.";
    } else if (e is FormatException) {
      _errorMessage = "Respuesta inválida del servidor.";
    } else {
      _errorMessage = "Error inesperado: $e";
    }
    notifyListeners();
    return false;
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

//   // Nota: 10.0.2.2 es el alias de localhost para el emulador de Android.
//   final String _loginUrl = "http://10.0.2.2:8080/api/auth/login";
//   final String _registerUrl = "http://10.0.2.2:8080/api/users";
//   final Duration _timeout = const Duration(seconds: 10);

//   /* ============================================================
//       LOGIN (SIN CAMBIOS)
//   ============================================================ */
//   Future<bool> login(String email, String password) async {
//     _errorMessage = null;

//     try {
//       final response = await http
//           .post(
//             Uri.parse(_loginUrl),
//             headers: {"Content-Type": "application/json"},
//             body: jsonEncode({"email": email, "password": password}),
//           )
//           .timeout(_timeout);

//       if (response.statusCode != 200) return _handleHttpError(response);

//       final data = jsonDecode(response.body);
//       final user = _extractUser(data);

//       if (user == null) {
//         _errorMessage = "Respuesta del servidor inválida";
//         return false;
//       }

//       _setUserSession(user);
//       return true;
//     } catch (e) {
//       return _handleException(e);
//     }
//   }

//   /* ============================================================
//       REGISTER (CORREGIDO: Se añadió idRol y manejo de respuesta)
//   ============================================================ */
//   Future<bool> register(String nombre, String email, String password) async {
//     _errorMessage = null;
//     notifyListeners();

//     try {
//       print("Intentando registrar: $nombre, $email");

//       final response = await http
//           .post(
//             Uri.parse(_registerUrl),
//             headers: {
//               "Content-Type": "application/json",
//               "Accept": "application/json",
//             },
//             body: jsonEncode({
//               "nombre": nombre.trim(),
//               "email": email.trim().toLowerCase(),
//               "password": password,
//               "idRol": 4,
//               "idEstado": 1,
//             }),
//           )
//           .timeout(_timeout);

//       print("Status Code: ${response.statusCode}");
//       print("Body: ${response.body}");

//       // ⛔ EMAIL YA EXISTE
//       if (response.statusCode == 409) {
//         _errorMessage = "El usuario ya existe con ese email.";
//         notifyListeners();
//         return false;
//       }

//       // ✔ REGISTRO EXITOSO (200 o 201)
//       if (response.statusCode == 200 || response.statusCode == 201) {
//         final data = jsonDecode(response.body);
//         final user = _extractUser(data);

//         if (user != null) {
//           _setUserSession(user);
//           return true;
//         }

//         _errorMessage =
//             "Registro exitoso, pero no se pudieron cargar los datos del usuario.";
//         notifyListeners();
//         return true;
//       }

//       return _handleHttpError(response);
//     } on TimeoutException {
//       _errorMessage = "Tiempo de espera agotado. Verifica tu conexión.";
//     } on SocketException {
//       _errorMessage =
//           "No se pudo conectar al servidor. ¿Está encendido el backend?";
//     } on FormatException {
//       _errorMessage = "Respuesta del servidor inválida.";
//     } catch (e) {
//       print("Error inesperado en register: $e");
//       _errorMessage = "Error inesperado: $e";
//     }

//     notifyListeners();
//     return false;
//   }

//   /* ============================================================
//       EXTRACCIÓN UNIFICADA DE DATOS DE USUARIO (SIN CAMBIOS)
//   ============================================================ */
//   Map<String, dynamic>? _extractUser(dynamic json) {
//     if (json is! Map) return null;

//     // Caso login: { "user": {...} }
//     if (json["user"] is Map) return Map<String, dynamic>.from(json["user"]);

//     // Caso donde "data" contiene el usuario
//     if (json["data"] is Map) {
//       final d = json["data"];
//       if (d["user"] is Map) return Map<String, dynamic>.from(d["user"]);
//       if (d["nombre"] != null || d["idUsuario"] != null) {
//         return Map<String, dynamic>.from(d);
//       }
//     }

//     // Caso raíz contiene usuario
//     if (json.containsKey("nombre") || json.containsKey("idRol")) {
//       return Map<String, dynamic>.from(json);
//     }

//     return null;
//   }

//   /* ============================================================
//       SETEAR SESIÓN DEL USUARIO (SIN CAMBIOS)
//   ============================================================ */
//   void _setUserSession(Map<String, dynamic> user) {
//     _isAuthenticated = true;
//     _userName = user["nombre"]?.toString() ?? "Usuario";
//     _userRole = (user["idRol"] is int)
//         ? user["idRol"]
//         : int.tryParse(user["idRol"]?.toString() ?? "") ?? 0;

//     notifyListeners();
//   }

//   /* ============================================================
//       MANEJO DE ERRORES HTTP (SIN CAMBIOS)
//   ============================================================ */
//   bool _handleHttpError(http.Response response) {
//     String bodyMessage = "Error del servidor (${response.statusCode})";
//     try {
//       final json = jsonDecode(response.body);
//       if (json is Map && json["error"] is String) {
//         bodyMessage = json["error"];
//       }
//     } catch (_) {
//       // Ignorar si el cuerpo no es JSON
//     }

//     switch (response.statusCode) {
//       case 400:
//         _errorMessage = bodyMessage;
//         break;
//       case 401:
//         _errorMessage = "Credenciales incorrectas";
//         break;
//       case 404:
//         _errorMessage = "Endpoint no encontrado";
//         break;
//       case 409:
//         _errorMessage = "El usuario ya existe";
//         break;
//       case 500:
//         _errorMessage = bodyMessage.contains("Error al crear usuario")
//             ? bodyMessage
//             : "Error interno del servidor";
//         break;
//       default:
//         _errorMessage = bodyMessage;
//     }
//     return false;
//   }

//   /* ============================================================
//       MANEJO DE EXCEPCIONES (SIN CAMBIOS)
//   ============================================================ */
//   bool _handleException(dynamic e) {
//     if (e is TimeoutException) {
//       _errorMessage = "Tiempo de espera agotado. Verifica tu conexión.";
//     } else if (e is SocketException) {
//       _errorMessage =
//           "Sin conexión al servidor. Asegúrate de que tu backend esté corriendo.";
//     } else if (e is FormatException) {
//       _errorMessage = "Respuesta inválida del servidor.";
//     } else {
//       _errorMessage = "Error inesperado: $e";
//     }
//     return false;
//   }

//   /* ============================================================
//       LOGOUT (SIN CAMBIOS)
//   ============================================================ */
//   void logout() {
//     _isAuthenticated = false;
//     _userName = "";
//     _userRole = null;
//     _errorMessage = null;
//     notifyListeners();
//   }
// }
