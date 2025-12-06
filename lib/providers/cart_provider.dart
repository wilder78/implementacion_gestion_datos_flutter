// lib/providers/cart_provider.dart

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_provider.dart'; // Importa tu AuthProvider

// Constante para la tasa de impuesto (19% como ejemplo)
const double TAX_RATE = 0.19;

class CartProvider extends ChangeNotifier {

  // --- PROPIEDADES DE AUTENTICACIÓN Y PERSISTENCIA ---
  String? _userId;
  String? _userToken;
  final String _cartUrl = "http://10.0.2.2:8080/api/cart"; 

  // --- ESTADO LOCAL DEL CARRITO ---
  final List<Map<String, dynamic>> _items = []; 

  // --- CONSTRUCTOR MODIFICADO ---
  CartProvider(this._userId, this._userToken);

  // --- GETTERS ---
  List<Map<String, dynamic>> get items => List.unmodifiable(_items);
  int get itemCount => _items.length;
  int get totalItems {
    int sum = 0;
    for (var item in _items) {
      sum += (item["cantidad"] as int? ?? 0);
    }
    return sum;
  }
  double get subtotal {
    double sum = 0;
    for (var item in _items) {
      if (item["precio"] != null && item["cantidad"] != null) {
        sum += (item["precio"] * item["cantidad"]);
      }
    }
    return sum;
  }
  double get taxAmount => subtotal * TAX_RATE;
  double get finalTotal => subtotal + taxAmount;
  
  // --- MÉTODOS DE SOPORTE Y LÓGICA LOCAL ---

  Map<String, String> get _authHeaders {
    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $_userToken", 
    };
  }

  // Lógica local auxiliar para añadir o actualizar
  void _addItemLocal(Map<String, dynamic> product, int quantity) {
    final productId = product["idProducto"] ?? product["id"] ?? product["codigo"];
    if (productId == null) return;
    final index = _items.indexWhere((item) => item["id"] == productId);

    if (index >= 0) {
      _items[index]["cantidad"] += quantity;
    } else {
      _items.add({
        "id": productId,
        "nombre": product["nombre"] ?? "Producto",
        "precio": (product["precio"] ?? 0).toDouble(),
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
  // === MÉTODOS PÚBLICOS DE SINCRONIZACIÓN Y ACCIÓN ===
  // =========================================================

  // 1. UPDATE (Resuelve el error en main.dart)
  void update(String? userId, String? userToken) {
    if (userId != _userId || userToken != _userToken) {
      _userId = userId;
      _userToken = userToken;

      if (_userId != null && _userToken != null) {
        // Cargar carrito persistente al iniciar sesión
        fetchCartFromServer();
      } else {
        // Limpiar carrito local al cerrar sesión
        _clearCartLocal(); 
      }
    }
  }

  // 2. RECUPERAR EL CARRITO DEL BACKEND
  Future<void> fetchCartFromServer() async {
    if (_userId == null || _userToken == null) return;

    try {
      final response = await http.get(
        Uri.parse(_cartUrl),
        headers: _authHeaders,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        
        _items.clear(); 
        
        for (var itemData in data) {
          // *** AJUSTA ESTE MAPEO A LA ESTRUCTURA REAL DE TU API ***
          _items.add({
            "id": itemData["idProducto"].toString(), 
            "nombre": itemData["nombre"],
            "precio": (itemData["precioUnitario"] ?? 0).toDouble(),
            "cantidad": itemData["cantidad"] as int,
            "imagen": itemData["imagenUrl"] ?? "",
          });
        }
        notifyListeners();
        
      } else if (response.statusCode == 404) {
        _items.clear();
        notifyListeners();
      } else {
        print("Error al cargar el carrito: ${response.statusCode}");
      }
    } catch (e) {
      print("Excepción al cargar el carrito: $e");
    }
  }

  // 3. AÑADIR ITEM
  Future<void> addItem(Map<String, dynamic> product, int quantity) async {
    final productId = product["idProducto"] ?? product["id"] ?? product["codigo"] ?? "";

    if (_userId == null || _userToken == null) {
      _addItemLocal(product, quantity); // Lógica de invitado
      return;
    }
    
    // Lógica persistente
    try {
      final response = await http.post(
        Uri.parse("$_cartUrl/add"), 
        headers: _authHeaders,
        body: jsonEncode({"productId": productId, "quantity": quantity}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchCartFromServer(); 
      } else {
        print("Fallo al añadir item persistente: ${response.statusCode}");
      }
    } catch (e) {
      print("Excepción al añadir item: $e");
    }
  }
  
  // 4. ELIMINAR ITEM
  Future<void> removeItem(String id) async {
    if (_userId == null || _userToken == null) {
      _removeItemLocal(id); // Lógica de invitado
      return;
    }

    // Lógica persistente
    try {
      final response = await http.delete(
        Uri.parse("$_cartUrl/item/$id"), 
        headers: _authHeaders,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        await fetchCartFromServer();
      } else {
        print("Fallo al eliminar item persistente: ${response.statusCode}");
      }
    } catch (e) {
      print("Excepción al eliminar item: $e");
    }
  }

  // 5. ACTUALIZAR CANTIDAD (Resuelve error en cart_item_widget.dart)
  Future<void> updateQuantity(String id, int newQuantity) async {
    if (newQuantity <= 0) {
      await removeItem(id); 
      return;
    }

    if (_userId == null || _userToken == null) {
      _updateQuantityLocal(id, newQuantity); // Lógica de invitado
      return;
    }

    // Lógica persistente
    try {
      final response = await http.put(
        Uri.parse("$_cartUrl/update"), 
        headers: _authHeaders,
        body: jsonEncode({"productId": id, "quantity": newQuantity}),
      );

      if (response.statusCode == 200) {
        await fetchCartFromServer();
      } else {
        print("Fallo al actualizar cantidad persistente: ${response.statusCode}");
      }
    } catch (e) {
      print("Excepción al actualizar cantidad: $e");
    }
  }

  // 6. VACIAR CARRITO (Resuelve errores en auth_provider.dart, cart_screen.dart y cart_summary.dart)
  Future<void> clearCart() async {
    if (_userId == null || _userToken == null) {
      _clearCartLocal(); // Lógica de invitado
      return;
    }

    // Lógica persistente
    try {
      final response = await http.delete(
        Uri.parse(_cartUrl), 
        headers: _authHeaders,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        _clearCartLocal(); 
      } else {
        print("Fallo al vaciar carrito persistente: ${response.statusCode}");
      }
    } catch (e) {
      print("Excepción al vaciar carrito: $e");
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
