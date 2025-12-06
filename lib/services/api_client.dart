// lib/services/api_client.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../providers/auth_provider.dart'; // Para obtener el token

class ApiClient {
  final AuthProvider _authProvider;
  final String _baseUrl = 'http://10.0.2.2:8080/api'; // URL base de tu backend

  ApiClient(this._authProvider);

  Map<String, String> get _baseHeaders => {
    "Content-Type": "application/json",
    "Accept": "application/json",
    // Incluir el token SOLO si el usuario está logueado
    if (_authProvider.userToken != null) 
      "Authorization": "Bearer ${_authProvider.userToken!}",
  };

  // Método genérico para GET
  Future<http.Response> get(String endpoint) {
    return http.get(
      Uri.parse('$_baseUrl$endpoint'),
      headers: _baseHeaders,
    );
  }

  // Método genérico para POST
  Future<http.Response> post(String endpoint, {Map<String, dynamic>? body}) {
    return http.post(
      Uri.parse('$_baseUrl$endpoint'),
      headers: _baseHeaders,
      body: body != null ? jsonEncode(body) : null,
    );
  }
  
  // Implementar put y delete de manera similar
}