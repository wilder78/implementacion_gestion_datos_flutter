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

  // Nota: 10.0.2.2 es el alias de localhost para el emulador de Android.
  final String _loginUrl = "http://10.0.2.2:8080/api/auth/login";
  final String _registerUrl = "http://10.0.2.2:8080/api/users";
  final Duration _timeout = const Duration(seconds: 10);

  /* ============================================================
      LOGIN (SIN CAMBIOS)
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

      final data = jsonDecode(response.body);
      final user = _extractUser(data);

      if (user == null) {
        _errorMessage = "Respuesta del servidor inválida";
        return false;
      }

      _setUserSession(user);
      return true;
    } catch (e) {
      return _handleException(e);
    }
  }

  /* ============================================================
      REGISTER (CORREGIDO: Se añadió idRol y manejo de respuesta)
  ============================================================ */
  Future<bool> register(String nombre, String email, String password) async {
    _errorMessage = null;
    notifyListeners();

    try {
      print("Intentando registrar: $nombre, $email");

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
              "idRol": 4,
              "idEstado": 1,
            }),
          )
          .timeout(_timeout);

      print("Status Code: ${response.statusCode}");
      print("Body: ${response.body}");

      // ⛔ EMAIL YA EXISTE
      if (response.statusCode == 409) {
        _errorMessage = "El usuario ya existe con ese email.";
        notifyListeners();
        return false;
      }

      // ✔ REGISTRO EXITOSO (200 o 201)
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final user = _extractUser(data);

        if (user != null) {
          _setUserSession(user);
          return true;
        }

        _errorMessage =
            "Registro exitoso, pero no se pudieron cargar los datos del usuario.";
        notifyListeners();
        return true;
      }

      return _handleHttpError(response);
    } on TimeoutException {
      _errorMessage = "Tiempo de espera agotado. Verifica tu conexión.";
    } on SocketException {
      _errorMessage =
          "No se pudo conectar al servidor. ¿Está encendido el backend?";
    } on FormatException {
      _errorMessage = "Respuesta del servidor inválida.";
    } catch (e) {
      print("Error inesperado en register: $e");
      _errorMessage = "Error inesperado: $e";
    }

    notifyListeners();
    return false;
  }

  /* ============================================================
      EXTRACCIÓN UNIFICADA DE DATOS DE USUARIO (SIN CAMBIOS)
  ============================================================ */
  Map<String, dynamic>? _extractUser(dynamic json) {
    if (json is! Map) return null;

    // Caso login: { "user": {...} }
    if (json["user"] is Map) return Map<String, dynamic>.from(json["user"]);

    // Caso donde "data" contiene el usuario
    if (json["data"] is Map) {
      final d = json["data"];
      if (d["user"] is Map) return Map<String, dynamic>.from(d["user"]);
      if (d["nombre"] != null || d["idUsuario"] != null) {
        return Map<String, dynamic>.from(d);
      }
    }

    // Caso raíz contiene usuario
    if (json.containsKey("nombre") || json.containsKey("idRol")) {
      return Map<String, dynamic>.from(json);
    }

    return null;
  }

  /* ============================================================
      SETEAR SESIÓN DEL USUARIO (SIN CAMBIOS)
  ============================================================ */
  void _setUserSession(Map<String, dynamic> user) {
    _isAuthenticated = true;
    _userName = user["nombre"]?.toString() ?? "Usuario";
    _userRole = (user["idRol"] is int)
        ? user["idRol"]
        : int.tryParse(user["idRol"]?.toString() ?? "") ?? 0;

    notifyListeners();
  }

  /* ============================================================
      MANEJO DE ERRORES HTTP (SIN CAMBIOS)
  ============================================================ */
  bool _handleHttpError(http.Response response) {
    String bodyMessage = "Error del servidor (${response.statusCode})";
    try {
      final json = jsonDecode(response.body);
      if (json is Map && json["error"] is String) {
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
        _errorMessage = "Credenciales incorrectas";
        break;
      case 404:
        _errorMessage = "Endpoint no encontrado";
        break;
      case 409:
        _errorMessage = "El usuario ya existe";
        break;
      case 500:
        _errorMessage = bodyMessage.contains("Error al crear usuario")
            ? bodyMessage
            : "Error interno del servidor";
        break;
      default:
        _errorMessage = bodyMessage;
    }
    return false;
  }

  /* ============================================================
      MANEJO DE EXCEPCIONES (SIN CAMBIOS)
  ============================================================ */
  bool _handleException(dynamic e) {
    if (e is TimeoutException) {
      _errorMessage = "Tiempo de espera agotado. Verifica tu conexión.";
    } else if (e is SocketException) {
      _errorMessage =
          "Sin conexión al servidor. Asegúrate de que tu backend esté corriendo.";
    } else if (e is FormatException) {
      _errorMessage = "Respuesta inválida del servidor.";
    } else {
      _errorMessage = "Error inesperado: $e";
    }
    return false;
  }

  /* ============================================================
      LOGOUT (SIN CAMBIOS)
  ============================================================ */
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

//   Future<bool> login(String email, String password) async {
//     _errorMessage = null;

//     try {
//       final url = Uri.parse("http://10.0.2.2:8080/api/auth/login");

//       final response = await http
//           .post(
//             url,
//             headers: {"Content-Type": "application/json"},
//             body: jsonEncode({"email": email, "password": password}),
//           )
//           .timeout(const Duration(seconds: 10));

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);

//         if (data["user"] != null && data["user"] is Map) {
//           final user = data["user"];

//           _isAuthenticated = true;
//           _userName = user["nombre"]?.toString() ?? "Usuario";
//           _userRole = user["idRol"] as int? ?? 0;

//           notifyListeners();
//           return true;
//         } else {
//           _errorMessage = "Respuesta del servidor inválida";
//           return false;
//         }
//       }

//       if (response.statusCode == 401) {
//         _errorMessage = "Credenciales incorrectas";
//         return false;
//       }

//       if (response.statusCode == 404) {
//         _errorMessage = "Endpoint no encontrado (404)";
//         return false;
//       }

//       if (response.statusCode == 500) {
//         _errorMessage = "Error interno del servidor (500)";
//         return false;
//       }

//       _errorMessage = "Error del servidor (${response.statusCode})";
//       return false;
//     } on TimeoutException {
//       _errorMessage = "El servidor no responde (timeout)";
//       return false;
//     } on SocketException {
//       _errorMessage = "Sin conexión a internet o servidor no accesible";
//       return false;
//     } on FormatException {
//       _errorMessage = "Respuesta inválida del servidor";
//       return false;
//     } catch (e) {
//       _errorMessage = "Error inesperado: $e";
//       return false;
//     }
//   }

//   void logout() {
//     _isAuthenticated = false;
//     _userName = "";
//     _userRole = null;
//     _errorMessage = null;
//     notifyListeners();
//   }
// }



  /* ============================================================
      Codigo de deepseek
  ============================================================ */
// import 'dart:async'; // Añade este import para TimeoutException
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// class AuthProvider extends ChangeNotifier {
//   bool _isAuthenticated = false;
//   String _userName = "";
//   int? _userRole;
//   String? _errorMessage;
//   String? _token;

//   bool get isAuthenticated => _isAuthenticated;
//   String get userName => _userName;
//   int? get userRole => _userRole;
//   String? get errorMessage => _errorMessage;
//   String? get token => _token;

//   final String _baseUrl = "http://10.0.2.2:8080";
//   final Duration _timeout = const Duration(seconds: 10);

//   /* ============================================================
//       REGISTER - CORREGIDO BASADO EN POSTMAN
//   ============================================================ */
//   Future<bool> register(String nombre, String email, String password) async {
//     _errorMessage = null;
//     notifyListeners();

//     print("🔄 [REGISTER] Iniciando registro...");

//     try {
//       final requestBody = {
//         "nombre": nombre.trim(),
//         "email": email.trim().toLowerCase(),
//         "password": password,
//         "idEstado": 1,
//       };

//       print("📤 POST → $_baseUrl/api/users");
//       print("📦 Body: ${jsonEncode(requestBody)}");

//       final response = await http
//           .post(
//             Uri.parse("$_baseUrl/api/users"),
//             headers: {
//               "Content-Type": "application/json",
//               "Accept": "application/json",
//               "Origin": "http://localhost",
//             },
//             body: jsonEncode(requestBody),
//           )
//           .timeout(_timeout);

//       print("📥 Status: ${response.statusCode}");
//       print("📄 Body: ${response.body}");

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         final Map<String, dynamic> json = jsonDecode(response.body);
//         print("📊 JSON parseado: $json");

//         // ---- EXTRACCIÓN DIRECTA SEGÚN LO QUE TU BACKEND DEVUELVE ----
//         if (json.containsKey("data") && json["data"] is Map) {
//           final usuario = json["data"] as Map<String, dynamic>;

//           print("👤 Usuario decodificado: $usuario");

//           _isAuthenticated = true;
//           _userName = usuario["nombre"]?.toString() ?? nombre;
//           _userRole = usuario["idRol"] is int
//               ? usuario["idRol"]
//               : int.tryParse(usuario["idRol"]?.toString() ?? "4") ?? 4;

//           notifyListeners();
//           return true;
//         }

//         print("⚠️ Estructura inesperada pero registro exitoso");
//         _isAuthenticated = true;
//         _userName = nombre;
//         _userRole = 4;
//         notifyListeners();
//         return true;
//       }

//       // ---- ERRORES DEL SERVIDOR ----
//       switch (response.statusCode) {
//         case 400:
//           _errorMessage = "Datos inválidos";
//           break;

//         case 409:
//           _errorMessage = "El email ya está registrado";
//           break;

//         case 404:
//           _errorMessage = "Endpoint no encontrado";
//           break;

//         case 500:
//           try {
//             final err = jsonDecode(response.body);
//             _errorMessage =
//                 err["error"]?.toString() ?? "Error interno del servidor";
//           } catch (_) {
//             _errorMessage = "Error interno del servidor";
//           }
//           break;

//         default:
//           _errorMessage = "Error ${response.statusCode}";
//       }

//       print("❌ Error: $_errorMessage");
//       notifyListeners();
//       return false;
//     } on TimeoutException {
//       _errorMessage = "Tiempo de espera agotado";
//     } on SocketException {
//       _errorMessage =
//           "No se puede conectar al servidor. Verifique la IP o si está activo.";
//     } on FormatException {
//       _errorMessage = "Formato de respuesta inválido";
//     } catch (e) {
//       _errorMessage = "Error inesperado: $e";
//     }

//     notifyListeners();
//     return false;
//   }

//   /* ============================================================
//       LOGIN - CORREGIDO (similar al registro)
//   ============================================================ */
//   Future<bool> login(String email, String password) async {
//     _errorMessage = null;
//     notifyListeners();

//     print("🔄 [LOGIN] Intentando login...");
//     print("📤 Endpoint: $_baseUrl/api/auth/login");
//     print("📧 Email: $email");

//     try {
//       final response = await http
//           .post(
//             Uri.parse("$_baseUrl/api/auth/login"),
//             headers: {
//               "Content-Type": "application/json",
//               "Accept": "application/json",
//               "Origin": "http://localhost",
//             },
//             body: jsonEncode({
//               "email": email.trim().toLowerCase(),
//               "password": password,
//             }),
//           )
//           .timeout(_timeout);

//       print("📥 Respuesta login:");
//       print("   Status: ${response.statusCode}");
//       print("   Body: ${response.body}");

//       if (response.statusCode == 200) {
//         print("✅ Login exitoso!");

//         try {
//           final Map<String, dynamic> responseData = jsonDecode(response.body);
//           print("📊 Datos login: $responseData");

//           // Intentar extraer usuario de diferentes formas
//           Map<String, dynamic>? usuario;

//           if (responseData.containsKey("data")) {
//             final data = responseData["data"];
//             if (data is List && data.isNotEmpty) {
//               usuario = data[0] as Map<String, dynamic>;
//             } else if (data is Map) {
//               usuario = data as Map<String, dynamic>;
//             }
//           } else if (responseData.containsKey("user")) {
//             usuario = responseData["user"] as Map<String, dynamic>;
//           } else if (responseData["idUsuario"] != null) {
//             usuario = responseData;
//           }

//           if (usuario != null) {
//             print("👤 Usuario login: $usuario");

//             // Configurar sesión
//             _isAuthenticated = true;
//             _userName = usuario["nombre"]?.toString() ?? "Usuario";
//             _userRole = usuario["idRol"] is int
//                 ? usuario["idRol"]
//                 : int.tryParse(usuario["idRol"]?.toString() ?? "4") ?? 4;

//             // Extraer token si existe
//             if (responseData["token"] != null) {
//               _token = responseData["token"].toString();
//               print("🔑 Token recibido");
//             }

//             print("🎯 Sesión login configurada:");
//             print("   Nombre: $_userName");
//             print("   Rol: $_userRole");

//             notifyListeners();
//             return true;
//           } else {
//             _errorMessage =
//                 "Login exitoso pero datos de usuario no encontrados";
//             notifyListeners();
//             return false;
//           }
//         } catch (e) {
//           print("❌ Error parseando login: $e");
//           _errorMessage = "Error procesando respuesta del servidor";
//           notifyListeners();
//           return false;
//         }
//       } else if (response.statusCode == 404) {
//         // El endpoint existe pero usuario no encontrado
//         try {
//           final errorData = jsonDecode(response.body);
//           _errorMessage =
//               errorData["error"]?.toString() ?? "Usuario no encontrado";
//         } catch (_) {
//           _errorMessage = "Usuario no encontrado";
//         }
//       } else if (response.statusCode == 401) {
//         _errorMessage = "Contraseña incorrecta";
//       } else if (response.statusCode == 400) {
//         _errorMessage = "Datos inválidos";
//       } else {
//         _errorMessage = "Error ${response.statusCode}";
//       }

//       print("❌ Login fallido: $_errorMessage");
//       notifyListeners();
//       return false;
//     } on TimeoutException catch (e) {
//       print("⏰ Timeout login: $e");
//       _errorMessage = "Tiempo de espera agotado";
//       notifyListeners();
//       return false;
//     } on SocketException catch (e) {
//       print("🔌 SocketException login: $e");
//       _errorMessage = "No se puede conectar al servidor";
//       notifyListeners();
//       return false;
//     } on FormatException catch (e) {
//       print("📄 FormatException login: $e");
//       _errorMessage = "Respuesta inválida del servidor";
//       notifyListeners();
//       return false;
//     } catch (e) {
//       print("💥 Error login inesperado: $e");
//       _errorMessage = "Error: $e";
//       notifyListeners();
//       return false;
//     }
//   }

//   /* ============================================================
//       MANEJO DE EXCEPCIONES (función auxiliar si la necesitas)
//   ============================================================ */
//   bool _handleException(dynamic e) {
//     if (e is TimeoutException) {
//       _errorMessage = "Tiempo de espera agotado";
//     } else if (e is SocketException) {
//       _errorMessage = "No se puede conectar al servidor";
//     } else if (e is FormatException) {
//       _errorMessage = "Respuesta inválida del servidor";
//     } else {
//       _errorMessage = "Error: $e";
//     }

//     notifyListeners();
//     return false;
//   }

//   /* ============================================================
//       LOGOUT
//   ============================================================ */
//   void logout() {
//     _isAuthenticated = false;
//     _userName = "";
//     _userRole = null;
//     _errorMessage = null;
//     _token = null;
//     notifyListeners();
//   }

//   /* ============================================================
//       LIMPIAR ERROR
//   ============================================================ */
//   void clearError() {
//     _errorMessage = null;
//     notifyListeners();
//   }

//   /* ============================================================
//       PRUEBA RÁPIDA DE REGISTRO
//   ============================================================ */
//   Future<void> testRegistration() async {
//     final timestamp = DateTime.now().millisecondsSinceEpoch;
//     final testEmail = "test_$timestamp@test.com";

//     print("\n🔬 ===== INICIANDO PRUEBA DE REGISTRO =====");
//     print("📧 Email de prueba: $testEmail");
//     print("🔑 Password: 123456");

//     final success = await register(
//       "Usuario Test $timestamp",
//       testEmail,
//       "123456",
//     );

//     if (success) {
//       print("✅ ¡PRUEBA EXITOSA!");
//       print("   Usuario: $_userName");
//       print("   Rol: $_userRole");
//       print("   Autenticado: $_isAuthenticated");
//     } else {
//       print("❌ PRUEBA FALLIDA");
//       print("   Error: $_errorMessage");
//     }

//     print("🔬 ===== FIN DE PRUEBA =====\n");
//   }
// }