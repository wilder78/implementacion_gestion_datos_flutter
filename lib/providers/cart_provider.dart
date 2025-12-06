// lib/providers/cart_provider.dart
import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const double kTaxRate = 0.19;

class CartProvider extends ChangeNotifier {
  String? _userId;
  String? _userToken;

  final String _baseUrl = "http://10.0.2.2:8080/api/carts";
  final Duration _timeout = const Duration(seconds: 10);

  final List<Map<String, dynamic>> _items = [];

  CartProvider(this._userId, this._userToken);

  // --- Getters ---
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

  // --- Headers ---
  Map<String, String> get _authHeaders {
    final headers = {"Content-Type": "application/json"};
    if (_userToken != null && _userToken!.isNotEmpty) {
      headers["Authorization"] = "Bearer $_userToken";
    }
    return headers;
  }

  // --- Lógica local ---
  void _addItemLocal(Map<String, dynamic> product, int quantity) {
    final rawProductId =
        product["idProducto"] ?? product["id"] ?? product["codigo"];
    if (rawProductId == null) return;
    final productId = rawProductId.toString();

    final index = _items.indexWhere((item) => item["id"] == productId);
    final rawPrice = product["precio"] ?? 0;
    final price = (rawPrice is num)
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice.toString()) ?? 0.0;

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

  void _removeItemLocal(String id) {
    _items.removeWhere((item) => item["id"] == id);
    notifyListeners();
  }

  void _updateQuantityLocal(String id, int newQuantity) {
    final index = _items.indexWhere((item) => item["id"] == id);
    if (index == -1) return;
    if (newQuantity <= 0) {
      _removeItemLocal(id);
    } else {
      _items[index]["cantidad"] = newQuantity;
      notifyListeners();
    }
  }

  void _clearCartLocal() {
    _items.clear();
    notifyListeners();
  }

  // =========================================================
  // === Sincronización con backend ===
  // =========================================================

  Future<void> update(String? userId, String? userToken) async {
    final changed = (userId != _userId) || (userToken != _userToken);
    if (!changed) return;

    _userId = userId;
    _userToken = userToken;

    if (_userId != null && _userToken != null) {
      await fetchCartFromServer();
    } else {
      _clearCartLocal();
    }
  }

  Future<void> fetchCartFromServer() async {
    if (_userId == null || _userToken == null) return;

    try {
      final resp = await http
          .get(Uri.parse(_baseUrl), headers: _authHeaders)
          .timeout(_timeout);

      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        final list = decoded is List
            ? decoded
            : (decoded is Map && decoded["data"] is List
                  ? decoded["data"]
                  : []);

        _items
          ..clear()
          ..addAll(
            list.map<Map<String, dynamic>>((item) {
              final idProd = item["idProducto"] ?? item["id"] ?? item["codigo"];
              final precioUnit = item["precioUnitario"] ?? item["precio"] ?? 0;
              final cantidad = item["cantidad"] ?? 0;

              return {
                "id": idProd.toString(),
                "nombre":
                    item["nombre"] ?? item["productoNombre"] ?? "Producto",
                "precio": (precioUnit is num)
                    ? precioUnit.toDouble()
                    : double.tryParse(precioUnit.toString()) ?? 0.0,
                "cantidad": (cantidad is num)
                    ? cantidad.toInt()
                    : int.tryParse(cantidad.toString()) ?? 0,
                "imagen": item["imagenUrl"] ?? item["imagen"] ?? "",
              };
            }),
          );

        notifyListeners();
      } else {
        debugPrint(
          "❌ Error al cargar carrito: ${resp.statusCode} ${resp.body}",
        );
      }
    } on TimeoutException {
      debugPrint("⏱️ Timeout cargando carrito");
    } catch (e) {
      debugPrint("💥 Excepción al cargar carrito: $e");
    }
  }

  // 🔧 CORREGIDO: Ahora agrega localmente si el servidor falla
  Future<void> addItem(Map<String, dynamic> product, int quantity) async {
    final productId =
        product["idProducto"] ?? product["id"] ?? product["codigo"];

    // Si no hay autenticación, agregar solo localmente
    if (_userId == null || _userToken == null) {
      debugPrint("📦 Agregando item localmente (sin autenticación)");
      _addItemLocal(product, quantity);
      return;
    }

    // Intentar agregar al servidor
    try {
      final resp = await http
          .post(
            Uri.parse("$_baseUrl/add"),
            headers: _authHeaders,
            body: jsonEncode({"productId": productId, "quantity": quantity}),
          )
          .timeout(_timeout);

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        debugPrint("✅ Item agregado al servidor, recargando carrito...");
        await fetchCartFromServer();
      } else {
        debugPrint(
          "⚠️ Fallo al añadir al servidor: ${resp.statusCode} ${resp.body}",
        );
        debugPrint("📦 Fallback: Agregando localmente");
        _addItemLocal(product, quantity);
      }
    } on TimeoutException {
      debugPrint("⏱️ Timeout al agregar item");
      debugPrint("📦 Fallback: Agregando localmente");
      _addItemLocal(product, quantity);
    } catch (e) {
      debugPrint("💥 Excepción al añadir item: $e");
      debugPrint("📦 Fallback: Agregando localmente");
      _addItemLocal(product, quantity);
    }
  }

  // 🔧 CORREGIDO: Ahora elimina localmente si el servidor falla
  Future<void> removeItem(String id) async {
    // Si no hay autenticación, eliminar solo localmente
    if (_userId == null || _userToken == null) {
      debugPrint("🗑️ Eliminando item localmente (sin autenticación)");
      _removeItemLocal(id);
      return;
    }

    // Intentar eliminar del servidor
    try {
      final resp = await http
          .delete(Uri.parse("$_baseUrl/item/$id"), headers: _authHeaders)
          .timeout(_timeout);

      if (resp.statusCode == 200 || resp.statusCode == 204) {
        debugPrint("✅ Item eliminado del servidor, recargando carrito...");
        await fetchCartFromServer();
      } else {
        debugPrint(
          "⚠️ Fallo al eliminar del servidor: ${resp.statusCode} ${resp.body}",
        );
        debugPrint("🗑️ Fallback: Eliminando localmente");
        _removeItemLocal(id);
      }
    } on TimeoutException {
      debugPrint("⏱️ Timeout al eliminar item");
      debugPrint("🗑️ Fallback: Eliminando localmente");
      _removeItemLocal(id);
    } catch (e) {
      debugPrint("💥 Excepción al eliminar item: $e");
      debugPrint("🗑️ Fallback: Eliminando localmente");
      _removeItemLocal(id);
    }
  }

  // 🔧 CORREGIDO: Ahora actualiza localmente si el servidor falla
  Future<void> updateQuantity(String id, int newQuantity) async {
    if (newQuantity <= 0) {
      await removeItem(id);
      return;
    }

    // Si no hay autenticación, actualizar solo localmente
    if (_userId == null || _userToken == null) {
      debugPrint("🔄 Actualizando cantidad localmente (sin autenticación)");
      _updateQuantityLocal(id, newQuantity);
      return;
    }

    // Intentar actualizar en el servidor
    try {
      final resp = await http
          .put(
            Uri.parse("$_baseUrl/update"),
            headers: _authHeaders,
            body: jsonEncode({"productId": id, "quantity": newQuantity}),
          )
          .timeout(_timeout);

      if (resp.statusCode == 200) {
        debugPrint("✅ Cantidad actualizada en servidor, recargando carrito...");
        await fetchCartFromServer();
      } else {
        debugPrint(
          "⚠️ Fallo al actualizar cantidad: ${resp.statusCode} ${resp.body}",
        );
        debugPrint("🔄 Fallback: Actualizando localmente");
        _updateQuantityLocal(id, newQuantity);
      }
    } on TimeoutException {
      debugPrint("⏱️ Timeout al actualizar cantidad");
      debugPrint("🔄 Fallback: Actualizando localmente");
      _updateQuantityLocal(id, newQuantity);
    } catch (e) {
      debugPrint("💥 Excepción al actualizar cantidad: $e");
      debugPrint("🔄 Fallback: Actualizando localmente");
      _updateQuantityLocal(id, newQuantity);
    }
  }

  // 🔧 CORREGIDO: Ahora limpia localmente si el servidor falla
  Future<void> clearCart() async {
    // Si no hay autenticación, limpiar solo localmente
    if (_userId == null || _userToken == null) {
      debugPrint("🧹 Limpiando carrito localmente (sin autenticación)");
      _clearCartLocal();
      return;
    }

    // Intentar limpiar en el servidor
    try {
      final resp = await http
          .delete(Uri.parse(_baseUrl), headers: _authHeaders)
          .timeout(_timeout);

      if (resp.statusCode == 200 || resp.statusCode == 204) {
        debugPrint("✅ Carrito limpiado en servidor");
        _clearCartLocal();
      } else {
        debugPrint(
          "⚠️ Fallo al vaciar carrito: ${resp.statusCode} ${resp.body}",
        );
        debugPrint("🧹 Fallback: Limpiando localmente");
        _clearCartLocal();
      }
    } on TimeoutException {
      debugPrint("⏱️ Timeout al limpiar carrito");
      debugPrint("🧹 Fallback: Limpiando localmente");
      _clearCartLocal();
    } catch (e) {
      debugPrint("💥 Excepción al vaciar carrito: $e");
      debugPrint("🧹 Fallback: Limpiando localmente");
      _clearCartLocal();
    }
  }
}

// import 'package:flutter/material.dart';

// // Constante para la tasa de impuesto (19% como ejemplo)
// const double TAX_RATE = 0.19;

// class CartProvider extends ChangeNotifier {
//   final List<Map<String, dynamic>> _items = [];

//   List<Map<String, dynamic>> get items => List.unmodifiable(_items);

//   /// Obtener cantidad total de productos diferentes
//   int get itemCount => _items.length;

//   /// Obtener cantidad total de items (suma de todas las cantidades)
//   int get totalItems {
//     int sum = 0;
//     for (var item in _items) {
//       sum += (item["cantidad"] as int? ?? 0);
//     }
//     return sum;
//   }

//   // --- LÓGICA DE CÁLCULO ACTUALIZADA ---

//   /// 1. Obtener el Subtotal del carrito (suma de precios * cantidad)
//   double get subtotal {
//     double sum = 0;
//     for (var item in _items) {
//       if (item["precio"] != null && item["cantidad"] != null) {
//         sum += (item["precio"] * item["cantidad"]);
//       }
//     }
//     return sum;
//   }

//   /// 2. Obtener el monto del Impuesto
//   double get taxAmount {
//     return subtotal * TAX_RATE;
//   }

//   /// 3. Obtener el Total final (Subtotal + Impuesto)
//   double get finalTotal {
//     return subtotal + taxAmount;
//   }

//   // --- MÉTODOS ---

//   /// Agregar producto al carrito
//   void addItem(Map<String, dynamic> product, int quantity) {
//     final productId =
//         product["idProducto"] ?? product["id"] ?? product["codigo"];

//     if (productId == null) return;

//     // Si ya existe en el carrito, solo aumenta la cantidad
//     final index = _items.indexWhere((item) => item["id"] == productId);

//     if (index >= 0) {
//       _items[index]["cantidad"] += quantity;
//     } else {
//       _items.add({
//         "id": productId,
//         "nombre": product["nombre"] ?? "Producto",
//         "precio": (product["precio"] ?? 0).toDouble(),
//         "cantidad": quantity,
//         "imagen": product["imagen"] ?? "",
//       });
//     }

//     notifyListeners();
//   }

//   /// Eliminar producto del carrito
//   void removeItem(String id) {
//     _items.removeWhere((item) => item["id"] == id);
//     notifyListeners();
//   }

//   /// Cambiar cantidad de un producto
//   void updateQuantity(String id, int newQuantity) {
//     final index = _items.indexWhere((item) => item["id"] == id);
//     if (index == -1) return;

//     if (newQuantity <= 0) {
//       removeItem(id);
//     } else {
//       _items[index]["cantidad"] = newQuantity;
//       notifyListeners();
//     }
//   }

//   /// Vaciar carrito (Método renombrado a clearCart para la UI)
//   void clearCart() {
//     _items.clear();
//     notifyListeners();
//   }
// }
