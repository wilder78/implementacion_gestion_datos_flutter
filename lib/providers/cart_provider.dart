// lib/providers/cart_provider.dart
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'dart:convert';

class CartProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];
  String? _userId;
  String? _token;

  Dio get _dio {
    return Dio(
      BaseOptions(
        baseUrl: 'http://10.0.2.2:8080/api',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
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

  double get taxAmount => subtotal * 0.19;

  double get finalTotal => subtotal + taxAmount;

  int get totalItems {
    return _items.fold<int>(0, (sum, item) => sum + (item["cantidad"] ?? 0) as int);
  }

  Future<Map<String, dynamic>> confirmarPedido() async {
    if (_items.isEmpty) {
      throw Exception('El carrito está vacío');
    }

    if (_token == null || _token!.isEmpty) {
      throw Exception('No hay sesión activa. Por favor inicia sesión nuevamente.');
    }

    final int idUsuario = _userId != null ? int.parse(_userId!) : 9;

    final orderItems = _items.map((item) {
      final double precio = (item["precio"] ?? 0.0).toDouble();
      final int cantidad = (item["cantidad"] ?? 0).toInt();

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

    print(jsonEncode(orderData));

    try {
      final response = await _dio.post('/orders', data: orderData);

      if (response.data['success'] == true) {
        clearCart();
      }

      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Sesión expirada. Por favor inicia sesión nuevamente.');
      }

      throw Exception('Error al confirmar pedido: ${e.response?.data['error'] ?? e.message}');
    } catch (e) {
      throw Exception('Error inesperado: $e');
    }
  }
}



// // lib/providers/cart_provider.dart
// import 'package:flutter/foundation.dart';
// import 'package:dio/dio.dart';
// import 'dart:convert';

// class CartProvider extends ChangeNotifier {
//   final List<Map<String, dynamic>> _items = [];
//   String? _userId;
//   String? _token;

//   // Getter para Dio que incluye el token dinámicamente
//   Dio get _dio {
//     return Dio(
//       BaseOptions(
//         baseUrl: 'http://10.0.2.2:8080/api',
//         connectTimeout: Duration(seconds: 10),
//         receiveTimeout: Duration(seconds: 10),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           // ⚠️ Agregar token si existe
//           if (_token != null) 'Authorization': 'Bearer $_token',
//         },
//       ),
//     )..interceptors.add(
//         LogInterceptor(
//           request: true,
//           requestHeader: true,
//           requestBody: true,
//           responseBody: true,
//           error: true,
//           logPrint: (log) => print('🌐 $log'),
//         ),
//       );
//   }

//   List<Map<String, dynamic>> get items => List.unmodifiable(_items);

//   void update(String? userId, String? token) {
//     _userId = userId;
//     _token = token;
//     print('🔐 CartProvider actualizado - UserId: $_userId, Token: ${_token != null ? "✅" : "❌"}');
//     notifyListeners();
//   }

//   void addItem(Map<String, dynamic> product, [int quantity = 1]) {
//     final productId = product["id"] ?? product["idProducto"];
    
//     final index = _items.indexWhere(
//       (item) => item["id"] == productId,
//     );

//     if (index >= 0) {
//       _items[index]["cantidad"] = (_items[index]["cantidad"] ?? 1) + quantity;
//     } else {
//       _items.add({
//         "id": productId,
//         "nombre": product["nombre"] ?? product["nombreProducto"] ?? "Producto",
//         "precio": product["precio"] ?? product["precioVenta"] ?? 0.0,
//         "imagen": product["imagen"] ?? "",
//         "cantidad": quantity,
//       });
//     }

//     notifyListeners();
//   }

//   void removeItem(dynamic itemId) {
//     _items.removeWhere((item) => item["id"] == itemId);
//     notifyListeners();
//   }

//   void updateQuantity(dynamic itemId, int newQuantity) {
//     final index = _items.indexWhere((item) => item["id"] == itemId);

//     if (index >= 0) {
//       if (newQuantity > 0) {
//         _items[index]["cantidad"] = newQuantity;
//       } else {
//         _items.removeAt(index);
//       }
//       notifyListeners();
//     }
//   }

//   void clearCart() {
//     _items.clear();
//     notifyListeners();
//   }

//   double get subtotal {
//     return _items.fold(0.0, (sum, item) {
//       final price = (item["precio"] ?? 0.0).toDouble();
//       final qty = (item["cantidad"] ?? 0).toInt();
//       return sum + (price * qty);
//     });
//   }

//   double get taxAmount {
//     return subtotal * 0.19;
//   }

//   double get finalTotal {
//     return subtotal + taxAmount;
//   }

//   int get totalItems {
//     return _items.fold(0, (sum, item) => sum + (item["cantidad"] ?? 0) as int);
//   }

//   Future<Map<String, dynamic>> confirmarPedido() async {
//     if (_items.isEmpty) {
//       throw Exception('El carrito está vacío');
//     }

//     // ⚠️ Verificar que haya token
//     if (_token == null || _token!.isEmpty) {
//       throw Exception('No hay sesión activa. Por favor inicia sesión nuevamente.');
//     }

//     int idUsuario = _userId != null ? int.parse(_userId!) : 9;

//     final orderItems = _items.map((item) {
//       final precio = (item["precio"] ?? 0.0).toDouble();
//       final cantidad = (item["cantidad"] ?? 0).toInt();
      
//       return {
//         'idProducto': int.parse(item["id"].toString()),
//         'nombreProducto': item["nombre"] ?? "Producto",
//         'cantidad': cantidad,
//         'precioUnitario': precio,
//         'subtotal': precio * cantidad,
//       };
//     }).toList();

//     final orderData = {
//       'idUsuario': idUsuario,
//       'subtotal': subtotal,
//       'impuesto': 19.0,
//       'total': finalTotal,
//       'items': orderItems,
//     };

//     print('📤 Enviando pedido:');
//     print('🔐 Token presente: ${_token != null}');
//     print('👤 User ID: $idUsuario');
//     print(jsonEncode(orderData));

//     try {
//       final response = await _dio.post('/orders', data: orderData);

//       print('✅ Respuesta del servidor:');
//       print(jsonEncode(response.data));

//       if (response.data['success'] == true) {
//         clearCart();
//         print('✅ Pedido confirmado y carrito limpiado');
//       }

//       return response.data;
//     } on DioException catch (e) {
//       print('❌ Error DioException:');
//       print('Status: ${e.response?.statusCode}');
//       print('Data: ${e.response?.data}');
      
//       if (e.response?.statusCode == 401) {
//         throw Exception('Sesión expirada. Por favor inicia sesión nuevamente.');
//       }
      
//       throw Exception('Error al confirmar pedido: ${e.response?.data['error'] ?? e.message}');
//     } catch (e) {
//       print('❌ Error inesperado: $e');
//       throw Exception('Error inesperado: $e');
//     }
//   }
// }
