import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const double kTaxRate = 0.19;

class CartProvider extends ChangeNotifier {
  String? _userId;
  String? _userToken;
  final List<Map<String, dynamic>> _items = [];

  // ✅ URL CONSISTENTE con AuthProvider
  final String _baseUrl = "http://10.0.2.2:8080";
  final String _cartApiPath = "/api/carrito"; // ← Ruta corregida
  final Duration _timeout = const Duration(seconds: 10);

  CartProvider();

  // ✅ MÉTODO REQUERIDO POR AUTHPROVIDER - CLAVE PARA EL PROBLEMA
  Future<void> loadCartFromServer(Map<String, dynamic> carritoData) async {
    try {
      print(
        '🛒 Guardando carrito del servidor en memoria: ${carritoData['id']}',
      );

      // Guardar carrito principal (tabla carritos)
      await _saveCartToLocalDB(carritoData['id'], int.parse(_userId!));

      // Cargar items del carrito
      if (carritoData['items'] != null) {
        _items.clear();
        for (var item in carritoData['items']) {
          _items.add({
            "id": item['idProducto'].toString(),
            "idItemCarrito": item['id']?.toString() ?? '',
            "nombre": item['producto']['nombreProducto'] ?? 'Producto',
            "precio":
                (item['producto']['precioVenta'] as num?)?.toDouble() ?? 0.0,
            "cantidad": item['cantidad'] ?? 0,
            "imagen": item['producto']['imagen'] ?? '',
          });
        }
      }
      print('✅ Carrito cargado localmente: ${_items.length} items');
      notifyListeners();
    } catch (e) {
      print('❌ Error loadCartFromServer: $e');
    }
  }

  // Getters
  List<Map<String, dynamic>> get items => List.unmodifiable(_items);
  int get itemCount => _items.length;
  int get totalItems =>
      _items.fold(0, (sum, item) => sum + (item["cantidad"] as int? ?? 0));
  double get subtotal => _items.fold(0.0, (sum, item) {
    final price = item["precio"] as num? ?? 0;
    final qty = item["cantidad"] as num? ?? 0;
    return sum + price.toDouble() * qty.toDouble();
  });
  double get taxAmount => subtotal * kTaxRate;
  double get finalTotal => subtotal + taxAmount;

  // ✅ Headers con token
  Map<String, String> get _authHeaders {
    final headers = {"Content-Type": "application/json"};
    if (_userToken != null) headers["Authorization"] = "Bearer $_userToken";
    return headers;
  }

  // ✅ Update desde AuthProvider
  void update(String? userId, String? userToken) {
    _userId = userId;
    _userToken = userToken;
    if (userId != null && userToken != null) {
      fetchCartFromServer();
    } else {
      _items.clear();
    }
    notifyListeners();
  }

  // ✅ Carga carrito desde servidor (usando userId correcto)
  Future<void> fetchCartFromServer() async {
    if (_userId == null || _userToken == null) {
      print("⛔ No hay credenciales");
      _items.clear();
      return;
    }

    try {
      print('🔄 Cargando carrito para userId: $_userId');
      final response = await http
          .get(
            Uri.parse('$_baseUrl$_cartApiPath/$_userId'),
            headers: _authHeaders,
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ Carrito encontrado: ${data['id']}');

        // Cargar items del carrito
        _items.clear();
        if (data['items'] is List) {
          for (var item in data['items']) {
            _items.add({
              "id": item['idProducto'].toString(),
              "idItemCarrito": item['id']?.toString() ?? '',
              "nombre": item['producto']['nombreProducto'] ?? 'Producto',
              "precio":
                  (item['producto']['precioVenta'] as num?)?.toDouble() ?? 0.0,
              "cantidad": item['cantidad'] ?? 0,
              "imagen": item['producto']['imagen'] ?? '',
            });
          }
        }
        notifyListeners();
      } else {
        print(
          'ℹ️ No hay carrito para user $_userId (status: ${response.statusCode})',
        );
        _items.clear();
        notifyListeners();
      }
    } catch (e) {
      print('❌ Error fetchCart: $e');
      _items.clear();
      notifyListeners();
    }
  }

  // ✅ Guardar carrito en SQLite local (simulado)
  Future<void> _saveCartToLocalDB(int carritoId, int userId) async {
    // Aquí iría tu lógica sqflite:
    // await db.insert('carritos', {'id': carritoId, 'usuario_id': userId},
    //   conflictAlgorithm: ConflictAlgorithm.replace);
    print('💾 Carrito $carritoId guardado localmente para user $userId');
  }

  // ✅ Agregar producto
  Future<void> addItem(Map<String, dynamic> product, int quantity) async {
    if (_userId == null) {
      _addItemLocal(product, quantity);
      return;
    }

    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl$_cartApiPath/add'),
            headers: _authHeaders,
            body: jsonEncode({
              "idProducto": product["idProducto"] ?? product["id"],
              "cantidad": quantity,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchCartFromServer();
      } else {
        _addItemLocal(product, quantity);
      }
    } catch (e) {
      _addItemLocal(product, quantity);
    }
  }

  // Métodos locales (sin cambios)
  void _addItemLocal(Map<String, dynamic> product, int quantity) {
    final productId =
        (product["idProducto"] ?? product["id"] ?? product["codigo"])
            .toString();
    final index = _items.indexWhere((item) => item["id"] == productId);
    final price = double.tryParse(product["precio"]?.toString() ?? "0") ?? 0.0;

    if (index >= 0) {
      _items[index]["cantidad"] =
          (_items[index]["cantidad"] as int? ?? 0) + quantity;
    } else {
      _items.add({
        "id": productId,
        "nombre": product["nombre"] ?? "Producto",
        "precio": price,
        "cantidad": quantity,
        "imagen": product["imagen"] ?? "",
      });
    }
    notifyListeners();
  }

  Future<void> removeItem(String id) async {
    _items.removeWhere((item) => item["id"] == id);
    notifyListeners();
  }

  void updateQuantity(String id, int newQuantity) {
    final index = _items.indexWhere((item) => item["id"] == id);
    if (index == -1) return;
    if (newQuantity <= 0) {
      _items.removeAt(index);
    } else {
      _items[index]["cantidad"] = newQuantity;
    }
    notifyListeners();
  }

  Future<void> clearCart() async {
    _items.clear();
    notifyListeners();
  }

  Future<void> confirmarPedido() async {
    if (_items.isEmpty) return;
    print('✅ Pedido confirmado: $finalTotal');
    _items.clear();
    notifyListeners();
  }
}


// // lib/providers/cart_provider.dart

// import 'dart:convert';
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// const double kTaxRate = 0.19;

// class CartProvider extends ChangeNotifier {
//   String? _userId;
//   String? _userToken;

//   final String _baseUrl = "http://10.0.2.2:8080/api/carts";
//   final Duration _timeout = const Duration(seconds: 10);

//   final List<Map<String, dynamic>> _items = [];

//   CartProvider(this._userId, this._userToken);

//   // ✅ Método renombrado para compatibilidad con main.dart
//   void update(String? userId, String? userToken) {
//     _userId = userId;
//     _userToken = userToken;
//     if (userId != null && userToken != null) {
//       fetchCartFromServer();
//     } else {
//       _clearCartLocal();
//     }
//     notifyListeners();
//   }

//   // --- Getters ---
//   List<Map<String, dynamic>> get items => List.unmodifiable(_items);
//   int get itemCount => _items.length;
//   int get totalItems =>
//       _items.fold(0, (sum, item) => sum + (item["cantidad"] as int? ?? 0));
//   double get subtotal => _items.fold(0.0, (sum, item) {
//     final price = item["precio"] as num? ?? 0;
//     final qty = item["cantidad"] as num? ?? 0;
//     return sum + price.toDouble() * qty.toDouble();
//   });
//   double get taxAmount => subtotal * kTaxRate;
//   double get finalTotal => subtotal + taxAmount;

//   // --- Headers ---
//   Map<String, String> get _authHeaders {
//     final headers = {"Content-Type": "application/json"};
//     if (_userToken != null && _userToken!.isNotEmpty) {
//       headers["Authorization"] = "Bearer $_userToken";
//     }
//     return headers;
//   }

//   // --- Lógica local ---
//   void _addItemLocal(Map<String, dynamic> product, int quantity) {
//     final rawProductId =
//         product["idProducto"] ?? product["id"] ?? product["codigo"];
//     if (rawProductId == null) return;
//     final productId = rawProductId.toString();

//     final index = _items.indexWhere((item) => item["id"] == productId);
//     final rawPrice = product["precio"] ?? product["precioVenta"] ?? 0;
//     final price = (rawPrice is num)
//         ? rawPrice.toDouble()
//         : double.tryParse(rawPrice.toString()) ?? 0.0;

//     if (index >= 0) {
//       _items[index]["cantidad"] =
//           (_items[index]["cantidad"] as int? ?? 0) + quantity;
//     } else {
//       _items.add({
//         "id": productId,
//         "nombre": product["nombre"] ?? product["nombreProducto"] ?? "Producto",
//         "precio": price,
//         "cantidad": quantity,
//         "imagen": product["imagen"] ?? "",
//       });
//     }
//     notifyListeners();
//   }

//   void _removeItemLocal(String id) {
//     _items.removeWhere((item) => item["id"] == id);
//     notifyListeners();
//   }

//   void _updateQuantityLocal(String id, int newQuantity) {
//     final index = _items.indexWhere((item) => item["id"] == id);
//     if (index == -1) return;
//     if (newQuantity <= 0) {
//       _removeItemLocal(id);
//     } else {
//       _items[index]["cantidad"] = newQuantity;
//       notifyListeners();
//     }
//   }

//   void _clearCartLocal() {
//     _items.clear();
//     notifyListeners();
//   }

//   // =========================================================
//   // === 🔧 CORREGIDO: Carga del carrito desde el servidor ===
//   // =========================================================

//   Future<void> fetchCartFromServer() async {
//     if (_userId == null || _userToken == null) {
//       debugPrint("⛔ No hay credenciales para cargar el carrito.");
//       _clearCartLocal();
//       return;
//     }

//     try {
//       // 🔧 RUTA CORREGIDA: Usar /user en lugar de la raíz
//       final resp = await http
//           .get(Uri.parse("$_baseUrl/user"), headers: _authHeaders)
//           .timeout(_timeout);

//       if (resp.statusCode == 200) {
//         final jsonResponse = json.decode(utf8.decode(resp.bodyBytes));

//         // Backend devuelve un array de ItemsCarrito directamente
//         if (jsonResponse is List) {
//           _items.clear();
          
//           // 🔧 MAPEO CORREGIDO: Ajustar nombres de campos del backend
//           for (var item in jsonResponse) {
//             final producto = item['producto'];
//             if (producto != null) {
//               _items.add({
//                 "id": item['idProducto'].toString(),
//                 "idItemCarrito": item['idItemCarrito'].toString(),
//                 "nombre": producto['nombreProducto'] ?? "Producto",
//                 "precio": (producto['precioVenta'] as num?)?.toDouble() ?? 0.0,
//                 "cantidad": item['cantidad'] ?? 0,
//                 "imagen": producto['imagen'] ?? "",
//               });
//             }
//           }
//           debugPrint("✅ Carrito cargado: ${_items.length} items");
//         }
//       } else if (resp.statusCode == 404) {
//         debugPrint("ℹ️ No hay carrito para este usuario");
//         _clearCartLocal();
//       } else {
//         debugPrint("❌ Error al cargar carrito: ${resp.statusCode} ${resp.body}");
//         _clearCartLocal();
//       }
//     } on TimeoutException {
//       debugPrint("⏱️ Timeout al cargar carrito.");
//     } catch (e) {
//       debugPrint("💥 Excepción al cargar carrito: $e");
//     } finally {
//       notifyListeners();
//     }
//   }

//   // =========================================================
//   // === 🔧 CORREGIDO: Confirmar pedido ===
//   // =========================================================

//   Future<void> confirmarPedido() async {
//     if (_userId == null || _userToken == null) {
//       debugPrint("⚠️ No hay usuario autenticado");
//       return;
//     }

//     if (_items.isEmpty) {
//       debugPrint("⚠️ Carrito vacío");
//       return;
//     }

//     final url = Uri.parse("http://10.0.2.2:8080/api/orders/create");

//     final body = {
//       "idUsuario": int.tryParse(_userId!) ?? 0,
//       "subtotal": subtotal.toStringAsFixed(2),
//       "impuesto": taxAmount.toStringAsFixed(2),
//       "total": finalTotal.toStringAsFixed(2),
//       "items": _items.map((item) => {
//         "idProducto": int.tryParse(item["id"].toString()) ?? 0,
//         "cantidad": item["cantidad"] ?? 0,
//         "precioUnitario": (item["precio"] as num?)?.toDouble() ?? 0.0,
//       }).toList(),
//     };

//     try {
//       final resp = await http
//           .post(url, headers: _authHeaders, body: jsonEncode(body))
//           .timeout(_timeout);

//       if (resp.statusCode == 201 || resp.statusCode == 200) {
//         debugPrint("✅ Pedido confirmado");
//         _clearCartLocal();
//       } else {
//         debugPrint("❌ Error al registrar pedido: ${resp.statusCode}");
//       }
//     } on TimeoutException {
//       debugPrint("⏱️ Timeout al confirmar pedido");
//     } catch (e) {
//       debugPrint("💥 Excepción al confirmar pedido: $e");
//     }
//   }

//   // =========================================================
//   // === 🔧 CORREGIDO: Agregar item al carrito ===
//   // =========================================================

//   Future<void> addItem(Map<String, dynamic> product, int quantity) async {
//     final productId =
//         product["idProducto"] ?? product["id"] ?? product["codigo"];

//     if (_userId == null || _userToken == null) {
//       debugPrint("📦 Agregando item localmente (sin autenticación)");
//       _addItemLocal(product, quantity);
//       return;
//     }

//     try {
//       // 🔧 BODY CORREGIDO: Backend espera idProducto y cantidad
//       final resp = await http
//           .post(
//             Uri.parse("$_baseUrl/add"),
//             headers: _authHeaders,
//             body: jsonEncode({
//               "idProducto": int.tryParse(productId.toString()) ?? 0,
//               "cantidad": quantity
//             }),
//           )
//           .timeout(_timeout);

//       if (resp.statusCode == 200 || resp.statusCode == 201) {
//         debugPrint("✅ Item agregado al servidor");
//         await fetchCartFromServer();
//       } else {
//         debugPrint("⚠️ Fallo al añadir: ${resp.statusCode} ${resp.body}");
//         _addItemLocal(product, quantity);
//       }
//     } on TimeoutException {
//       debugPrint("⏱️ Timeout al agregar item");
//       _addItemLocal(product, quantity);
//     } catch (e) {
//       debugPrint("💥 Excepción: $e");
//       _addItemLocal(product, quantity);
//     }
//   }

//   // =========================================================
//   // === 🔧 CORREGIDO: Eliminar item del carrito ===
//   // =========================================================

//   Future<void> removeItem(String id) async {
//     if (_userId == null || _userToken == null) {
//       debugPrint("🗑️ Eliminando item localmente");
//       _removeItemLocal(id);
//       return;
//     }

//     // Buscar el idItemCarrito correspondiente
//     final item = _items.firstWhere(
//       (item) => item["id"] == id,
//       orElse: () => {},
//     );
    
//     final idItemCarrito = item["idItemCarrito"];
//     if (idItemCarrito == null) {
//       debugPrint("⚠️ No se encontró idItemCarrito, eliminando localmente");
//       _removeItemLocal(id);
//       return;
//     }

//     try {
//       // 🔧 RUTA CORREGIDA: Backend usa /item/:idItemCarrito
//       final resp = await http
//           .delete(
//             Uri.parse("$_baseUrl/item/$idItemCarrito"),
//             headers: _authHeaders,
//           )
//           .timeout(_timeout);

//       if (resp.statusCode == 200 || resp.statusCode == 204) {
//         debugPrint("✅ Item eliminado del servidor");
//         await fetchCartFromServer();
//       } else {
//         debugPrint("⚠️ Fallo al eliminar: ${resp.statusCode}");
//         _removeItemLocal(id);
//       }
//     } on TimeoutException {
//       debugPrint("⏱️ Timeout al eliminar item");
//       _removeItemLocal(id);
//     } catch (e) {
//       debugPrint("💥 Excepción: $e");
//       _removeItemLocal(id);
//     }
//   }

//   // =========================================================
//   // === 🔧 CORREGIDO: Actualizar cantidad ===
//   // =========================================================

//   Future<void> updateQuantity(String id, int newQuantity) async {
//     if (newQuantity <= 0) {
//       await removeItem(id);
//       return;
//     }

//     if (_userId == null || _userToken == null) {
//       debugPrint("🔄 Actualizando cantidad localmente");
//       _updateQuantityLocal(id, newQuantity);
//       return;
//     }

//     // Para actualizar cantidad, primero eliminamos y luego agregamos
//     // (si tu backend no tiene endpoint de actualización)
//     final item = _items.firstWhere(
//       (item) => item["id"] == id,
//       orElse: () => {},
//     );

//     if (item.isEmpty) {
//       debugPrint("⚠️ Item no encontrado");
//       return;
//     }

//     try {
//       // Crear producto temporal para agregar
//       final productData = {
//         "idProducto": int.tryParse(id) ?? 0,
//         "nombre": item["nombre"],
//         "precio": item["precio"],
//         "imagen": item["imagen"],
//       };

//       // Eliminar item actual
//       if (item["idItemCarrito"] != null) {
//         await http.delete(
//           Uri.parse("$_baseUrl/item/${item['idItemCarrito']}"),
//           headers: _authHeaders,
//         );
//       }

//       // Agregar con nueva cantidad
//       final resp = await http
//           .post(
//             Uri.parse("$_baseUrl/add"),
//             headers: _authHeaders,
//             body: jsonEncode({
//               "idProducto": int.tryParse(id) ?? 0,
//               "cantidad": newQuantity
//             }),
//           )
//           .timeout(_timeout);

//       if (resp.statusCode == 200 || resp.statusCode == 201) {
//         debugPrint("✅ Cantidad actualizada");
//         await fetchCartFromServer();
//       } else {
//         debugPrint("⚠️ Fallo al actualizar");
//         _updateQuantityLocal(id, newQuantity);
//       }
//     } catch (e) {
//       debugPrint("💥 Excepción: $e");
//       _updateQuantityLocal(id, newQuantity);
//     }
//   }

//   // =========================================================
//   // === 🔧 CORREGIDO: Limpiar carrito ===
//   // =========================================================

//   Future<void> clearCart() async {
//     if (_userId == null || _userToken == null) {
//       debugPrint("🧹 Limpiando carrito localmente");
//       _clearCartLocal();
//       return;
//     }

//     try {
//       // Primero necesitamos obtener el idCarrito
//       final cartResp = await http
//           .get(Uri.parse("$_baseUrl/user"), headers: _authHeaders)
//           .timeout(_timeout);

//       if (cartResp.statusCode == 200) {
//         // Extraer idCarrito de la primera respuesta
//         // (asumiendo que el backend devuelve items con idCarrito)
//         final jsonResponse = json.decode(utf8.decode(cartResp.bodyBytes));
        
//         String? idCarrito;
//         if (jsonResponse is List && jsonResponse.isNotEmpty) {
//           idCarrito = jsonResponse[0]['idCarrito']?.toString();
//         }

//         if (idCarrito != null) {
//           // 🔧 RUTA CORREGIDA: Backend usa /empty/:idCarrito
//           final resp = await http
//               .delete(
//                 Uri.parse("$_baseUrl/empty/$idCarrito"),
//                 headers: _authHeaders,
//               )
//               .timeout(_timeout);

//           if (resp.statusCode == 200 || resp.statusCode == 204) {
//             debugPrint("✅ Carrito limpiado en servidor");
//             _clearCartLocal();
//           } else {
//             debugPrint("⚠️ Fallo al vaciar: ${resp.statusCode}");
//             _clearCartLocal();
//           }
//         } else {
//           debugPrint("ℹ️ No hay carrito para limpiar");
//           _clearCartLocal();
//         }
//       } else {
//         _clearCartLocal();
//       }
//     } on TimeoutException {
//       debugPrint("⏱️ Timeout al limpiar carrito");
//       _clearCartLocal();
//     } catch (e) {
//       debugPrint("💥 Excepción: $e");
//       _clearCartLocal();
//     }
//   }
// }

