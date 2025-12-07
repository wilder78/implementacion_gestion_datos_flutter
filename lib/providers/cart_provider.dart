// lib/providers/cart_provider.dart
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'dart:convert';

class CartProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];
  String? _userId;
  String? _token;

  // Getter para Dio que incluye el token dinámicamente
  Dio get _dio {
    return Dio(
      BaseOptions(
        baseUrl: 'http://10.0.2.2:8080/api',
        connectTimeout: Duration(seconds: 10),
        receiveTimeout: Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          // ⚠️ Agregar token si existe
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      ),
    )..interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          error: true,
          logPrint: (log) => print('🌐 $log'),
        ),
      );
  }

  List<Map<String, dynamic>> get items => List.unmodifiable(_items);

  void update(String? userId, String? token) {
    _userId = userId;
    _token = token;
    print('🔐 CartProvider actualizado - UserId: $_userId, Token: ${_token != null ? "✅" : "❌"}');
    notifyListeners();
  }

  void addItem(Map<String, dynamic> product, [int quantity = 1]) {
    final productId = product["id"] ?? product["idProducto"];
    
    final index = _items.indexWhere(
      (item) => item["id"] == productId,
    );

    if (index >= 0) {
      _items[index]["cantidad"] = (_items[index]["cantidad"] ?? 1) + quantity;
    } else {
      _items.add({
        "id": productId,
        "nombre": product["nombre"] ?? product["nombreProducto"] ?? "Producto",
        "precio": product["precio"] ?? product["precioVenta"] ?? 0.0,
        "imagen": product["imagen"] ?? "",
        "cantidad": quantity,
      });
    }

    notifyListeners();
  }

  void removeItem(dynamic itemId) {
    _items.removeWhere((item) => item["id"] == itemId);
    notifyListeners();
  }

  void updateQuantity(dynamic itemId, int newQuantity) {
    final index = _items.indexWhere((item) => item["id"] == itemId);

    if (index >= 0) {
      if (newQuantity > 0) {
        _items[index]["cantidad"] = newQuantity;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  double get subtotal {
    return _items.fold(0.0, (sum, item) {
      final price = (item["precio"] ?? 0.0).toDouble();
      final qty = (item["cantidad"] ?? 0).toInt();
      return sum + (price * qty);
    });
  }

  double get taxAmount {
    return subtotal * 0.19;
  }

  double get finalTotal {
    return subtotal + taxAmount;
  }

  int get totalItems {
    return _items.fold(0, (sum, item) => sum + (item["cantidad"] ?? 0) as int);
  }

  Future<Map<String, dynamic>> confirmarPedido() async {
    if (_items.isEmpty) {
      throw Exception('El carrito está vacío');
    }

    // ⚠️ Verificar que haya token
    if (_token == null || _token!.isEmpty) {
      throw Exception('No hay sesión activa. Por favor inicia sesión nuevamente.');
    }

    int idUsuario = _userId != null ? int.parse(_userId!) : 9;

    final orderItems = _items.map((item) {
      final precio = (item["precio"] ?? 0.0).toDouble();
      final cantidad = (item["cantidad"] ?? 0).toInt();
      
      return {
        'idProducto': int.parse(item["id"].toString()),
        'nombreProducto': item["nombre"] ?? "Producto",
        'cantidad': cantidad,
        'precioUnitario': precio,
        'subtotal': precio * cantidad,
      };
    }).toList();

    final orderData = {
      'idUsuario': idUsuario,
      'subtotal': subtotal,
      'impuesto': 19.0,
      'total': finalTotal,
      'items': orderItems,
    };

    print('📤 Enviando pedido:');
    print('🔐 Token presente: ${_token != null}');
    print('👤 User ID: $idUsuario');
    print(jsonEncode(orderData));

    try {
      final response = await _dio.post('/orders', data: orderData);

      print('✅ Respuesta del servidor:');
      print(jsonEncode(response.data));

      if (response.data['success'] == true) {
        clearCart();
        print('✅ Pedido confirmado y carrito limpiado');
      }

      return response.data;
    } on DioException catch (e) {
      print('❌ Error DioException:');
      print('Status: ${e.response?.statusCode}');
      print('Data: ${e.response?.data}');
      
      if (e.response?.statusCode == 401) {
        throw Exception('Sesión expirada. Por favor inicia sesión nuevamente.');
      }
      
      throw Exception('Error al confirmar pedido: ${e.response?.data['error'] ?? e.message}');
    } catch (e) {
      print('❌ Error inesperado: $e');
      throw Exception('Error inesperado: $e');
    }
  }
}

// import 'dart:convert';
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// const double kTaxRate = 0.19;

// class CartProvider extends ChangeNotifier {
//   String? _userId;
//   String? _userToken;
//   final List<Map<String, dynamic>> _items = [];

//   // URLs
//   final String _baseUrl = "http://10.0.2.2:8080";
//   final String _cartApiPath = "/api/carrito";
//   final Duration _timeout = const Duration(seconds: 10);

//   CartProvider();

//   // ✅ Cargar carrito recibido desde AuthProvider
//   Future<void> loadCartFromServer(Map<String, dynamic> carritoData) async {
//     try {
//       final carritoId = carritoData['id'];
//       if (carritoId == null || _userId == null) return;

//       debugPrint('🛒 Carrito cargado: $carritoId');

//       await _saveCartToLocalDB(carritoId, int.parse(_userId!));

//       _items.clear();

//       if (carritoData['items'] is List) {
//         for (var item in carritoData['items']) {
//           final producto = item['producto'] ?? {};

//           _items.add({
//             "id": (item['idProducto'] ?? "").toString(),
//             "idItemCarrito": (item['id'] ?? "").toString(),
//             "nombre": producto['nombreProducto'] ?? 'Producto',
//             "precio": (producto['precioVenta'] as num?)?.toDouble() ?? 0.0,
//             "cantidad": (item['cantidad'] ?? 0) as int,
//             "imagen": producto['imagen'] ?? '',
//           });
//         }
//       }

//       debugPrint('✅ Items cargados: ${_items.length}');
//       notifyListeners();
//     } catch (e) {
//       debugPrint('❌ Error loadCartFromServer: $e');
//     }
//   }

//   // Getters
//   List<Map<String, dynamic>> get items => List.unmodifiable(_items);

//   int get itemCount => _items.length;

//   int get totalItems =>
//       _items.fold<int>(0, (sum, item) => sum + (item["cantidad"] as int? ?? 0));

//   double get subtotal => _items.fold<double>(0.0, (sum, item) {
//     final price = item["precio"] as num? ?? 0;
//     final qty = item["cantidad"] as num? ?? 0;
//     return sum + price.toDouble() * qty.toDouble();
//   });

//   double get taxAmount => subtotal * kTaxRate;
//   double get finalTotal => subtotal + taxAmount;

//   // ✅ Headers seguros
//   Map<String, String> get _authHeaders {
//     final headers = <String, String>{"Content-Type": "application/json"};

//     if (_userToken != null && _userToken!.isNotEmpty) {
//       headers["Authorization"] = "Bearer $_userToken";
//     }

//     return headers;
//   }

//   // ✅ Actualizar sesión desde AuthProvider
//   void update(String? userId, String? userToken) {
//     _userId = userId;
//     _userToken = userToken;

//     if (_userId != null && _userToken != null) {
//       fetchCartFromServer();
//     } else {
//       _items.clear();
//       notifyListeners();
//     }
//   }

//   // ✅ Obtener carrito desde el servidor
//   Future<void> fetchCartFromServer() async {
//     if (_userId == null || _userToken == null) {
//       debugPrint("⛔ Sesión inválida");
//       _items.clear();
//       notifyListeners();
//       return;
//     }

//     try {
//       debugPrint('🔄 Buscando carrito para userId: $_userId');

//       final response = await http
//           .get(
//             Uri.parse('$_baseUrl$_cartApiPath/$_userId'),
//             headers: _authHeaders,
//           )
//           .timeout(_timeout);

//       if (response.statusCode != 200 || response.body.isEmpty) {
//         debugPrint('ℹ️ Carrito no encontrado (${response.statusCode})');
//         _items.clear();
//         notifyListeners();
//         return;
//       }

//       final data = jsonDecode(response.body);

//       _items.clear();

//       if (data['items'] is List) {
//         for (var item in data['items']) {
//           final producto = item['producto'] ?? {};

//           _items.add({
//             "id": (item['idProducto'] ?? "").toString(),
//             "idItemCarrito": (item['id'] ?? "").toString(),
//             "nombre": producto['nombreProducto'] ?? 'Producto',
//             "precio": (producto['precioVenta'] as num?)?.toDouble() ?? 0.0,
//             "cantidad": (item['cantidad'] ?? 0) as int,
//             "imagen": producto['imagen'] ?? '',
//           });
//         }
//       }

//       notifyListeners();
//     } catch (e) {
//       debugPrint('❌ Error fetchCartFromServer: $e');
//       _items.clear();
//       notifyListeners();
//     }
//   }

//   // ✅ Guardado local simulado
//   Future<void> _saveCartToLocalDB(int carritoId, int userId) async {
//     debugPrint('💾 Guardado local: carrito=$carritoId user=$userId');
//   }

//   // ✅ Agregar producto (servidor + fallback local)
//   Future<void> addItem(Map<String, dynamic> product, int quantity) async {
//     if (_userId == null || _userToken == null) {
//       _addItemLocal(product, quantity);
//       return;
//     }

//     try {
//       final response = await http
//           .post(
//             Uri.parse('$_baseUrl$_cartApiPath/add'),
//             headers: _authHeaders,
//             body: jsonEncode({
//               "idProducto": product["idProducto"] ?? product["id"],
//               "cantidad": quantity,
//             }),
//           )
//           .timeout(_timeout);

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         await fetchCartFromServer();
//       } else {
//         debugPrint('⚠️ Error servidor, usando modo local');
//         _addItemLocal(product, quantity);
//       }
//     } catch (e) {
//       debugPrint('⚠️ Error conexión, usando modo local: $e');
//       _addItemLocal(product, quantity);
//     }
//   }

//   // ✅ Lógica local
//   void _addItemLocal(Map<String, dynamic> product, int quantity) {
//     final productId =
//         (product["idProducto"] ?? product["id"] ?? product["codigo"])
//             .toString();

//     final index = _items.indexWhere((item) => item["id"] == productId);
//     final price = double.tryParse(product["precio"]?.toString() ?? "0") ?? 0.0;

//     if (index >= 0) {
//       _items[index]["cantidad"] =
//           (_items[index]["cantidad"] as int? ?? 0) + quantity;
//     } else {
//       _items.add({
//         "id": productId,
//         "nombre": product["nombre"] ?? "Producto",
//         "precio": price,
//         "cantidad": quantity,
//         "imagen": product["imagen"] ?? "",
//       });
//     }

//     notifyListeners();
//   }

//   // ✅ Eliminar item
//   Future<void> removeItem(String id) async {
//     _items.removeWhere((item) => item["id"] == id);
//     notifyListeners();
//   }

//   // ✅ Actualizar cantidad
//   void updateQuantity(String id, int newQuantity) {
//     final index = _items.indexWhere((item) => item["id"] == id);
//     if (index == -1) return;

//     if (newQuantity <= 0) {
//       _items.removeAt(index);
//     } else {
//       _items[index]["cantidad"] = newQuantity;
//     }
//     notifyListeners();
//   }

//   // ✅ Vaciar carrito
//   Future<void> clearCart() async {
//     _items.clear();
//     notifyListeners();
//   }

//   // ✅ Confirmar pedido
//   Future<void> confirmarPedido() async {
//     if (_items.isEmpty || _userId == null || _userToken == null) {
//       print("⛔ No se puede confirmar pedido: sin usuario o carrito vacío");
//       return;
//     }

//     try {
//       final body = {
//         "idUsuario": int.parse(_userId!),
//         "items": _items.map((item) {
//           return {
//             "idProducto": int.parse(item["id"]),
//             "cantidad": item["cantidad"],
//             "precioUnitario": item["precio"],
//           };
//         }).toList(),
//       };

//       print("📦 Enviando orden al servidor...");
//       print(jsonEncode(body));

//       final response = await http
//           .post(
//             Uri.parse("$_baseUrl/api/orden"),
//             headers: _authHeaders,
//             body: jsonEncode(body),
//           )
//           .timeout(_timeout);

//       print("📩 Respuesta servidor: ${response.statusCode}");
//       print("📩 Body servidor: ${response.body}");

//       if (response.statusCode == 201 || response.statusCode == 200) {
//         _items.clear();
//         notifyListeners();
//       } else {
//         print("❌ Error al crear la orden: ${response.body}");
//       }
//     } catch (e) {
//       print("❌ Error al enviar la orden: $e");
//     }
//   }
// }
