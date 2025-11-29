// lib/providers/cart_provider.dart

import 'package:flutter/material.dart';


class CartProvider extends ChangeNotifier {
  /// Lista interna del carrito
  /// Cada item será un Map:
  /// {
  ///   "id": "ABC123",
  ///   "nombre": "Producto X",
  ///   "precio": 10000,
  ///   "cantidad": 2,
  ///   "imagen": "url.jpg"
  /// }
  final List<Map<String, dynamic>> _items = [];

  List<Map<String, dynamic>> get items => List.unmodifiable(_items);

  /// Obtener cantidad total de productos diferentes
  int get itemCount => _items.length;

  /// Obtener cantidad total de items (suma de todas las cantidades)
  int get totalItems {
    int sum = 0;
    for (var item in _items) {
      sum += (item["cantidad"] as int? ?? 0);
    }
    return sum;
  }

  /// Obtener total del carrito
  double get total {
    double sum = 0;
    for (var item in _items) {
      if (item["precio"] != null && item["cantidad"] != null) {
        sum += (item["precio"] * item["cantidad"]);
      }
    }
    return sum;
  }

  /// Agregar producto al carrito
  void addItem(Map<String, dynamic> product, int quantity) {
    final productId =
        product["idProducto"] ?? product["id"] ?? product["codigo"];

    if (productId == null) return;

    // Si ya existe en el carrito, solo aumenta la cantidad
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

  /// Eliminar producto del carrito
  void removeItem(String id) {
    _items.removeWhere((item) => item["id"] == id);
    notifyListeners();
  }

  /// Cambiar cantidad de un producto
  void updateQuantity(String id, int newQuantity) {
    final index = _items.indexWhere((item) => item["id"] == id);
    if (index == -1) return;

    if (newQuantity <= 0) {
      removeItem(id);
    } else {
      _items[index]["cantidad"] = newQuantity;
      notifyListeners();
    }
  }

  /// Vaciar carrito
  void clear() {
    _items.clear();
    notifyListeners();
  }
}



// // lib/providers/cart_provider.dart

// import 'package:flutter/material.dart';


// class CartProvider extends ChangeNotifier {
//   /// Lista interna del carrito
//   /// Cada item será un Map:
//   /// {
//   ///   "id": "ABC123",
//   ///   "nombre": "Producto X",
//   ///   "precio": 10000,
//   ///   "cantidad": 2,
//   ///   "imagen": "url.jpg"
//   /// }
//   final List<Map<String, dynamic>> _items = [];

//   List<Map<String, dynamic>> get items => List.unmodifiable(_items);

//   /// Obtener cantidad total de productos diferentes
//   int get itemCount => _items.length;

//   /// Obtener total del carrito
//   double get total {
//     double sum = 0;
//     for (var item in _items) {
//       if (item["precio"] != null && item["cantidad"] != null) {
//         sum += (item["precio"] * item["cantidad"]);
//       }
//     }
//     return sum;
//   }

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

//   /// Vaciar carrito
//   void clear() {
//     _items.clear();
//     notifyListeners();
//   }
// }
