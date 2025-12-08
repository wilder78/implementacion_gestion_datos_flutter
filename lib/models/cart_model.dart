// lib/models/cart_model.dart
import 'package:flutter/foundation.dart';
import 'product.dart';
import 'order_item.dart';
import '../services/order_service.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get total => product.precioVenta * quantity;
}

class CartModel extends ChangeNotifier {
  final List<CartItem> _items = [];
  final OrderService? _orderService;

  CartModel({OrderService? orderService}) : _orderService = orderService;

  List<CartItem> get items => List.unmodifiable(_items);

  void addItem(Product product) {
    final index = _items.indexWhere(
      (item) => item.product.idProducto == product.idProducto,
    );

    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }

    notifyListeners();
  }

  void removeItem(Product product) {
    _items.removeWhere(
      (item) => item.product.idProducto == product.idProducto,
    );
    notifyListeners();
  }

  void decreaseQuantity(Product product) {
    final index = _items.indexWhere(
      (item) => item.product.idProducto == product.idProducto,
    );

    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  double get subtotal {
    return _items.fold(0.0, (sum, item) => sum + item.total);
  }

  double get impuestoMonto {
    return subtotal * 0.19;
  }

  double get totalPrice {
    return subtotal + impuestoMonto;
  }

  int get totalItems {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  Future<Map<String, dynamic>> confirmarPedido(int idUsuario) async {
    if (_orderService == null) {
      throw Exception('OrderService no está configurado');
    }

    if (_items.isEmpty) {
      throw Exception('El carrito está vacío');
    }

    final orderItems = _items.map((cartItem) {
      return OrderItem.fromCartItem(cartItem);
    }).toList();

    final result = await _orderService!.crearOrden(
      idUsuario: idUsuario,
      subtotal: subtotal,
      impuesto: impuestoMonto,
      total: totalPrice,
      items: orderItems,
    );

    if (result['success'] == true) {
      clear();
    }

    return result;
  }
}


// // lib/models/cart_model.dart
// import 'package:flutter/foundation.dart';
// import 'product.dart';
// import 'order_item.dart';
// import '../services/order_service.dart';

// class CartItem {
//   final Product product;
//   int quantity;

//   CartItem({
//     required this.product,
//     this.quantity = 1,
//   });

//   double get total => product.precioVenta * quantity;
// }

// class CartModel extends ChangeNotifier {
//   final List<CartItem> _items = [];
//   final OrderService? _orderService;

//   CartModel({OrderService? orderService}) : _orderService = orderService;

//   List<CartItem> get items => List.unmodifiable(_items);

//   // --------------------------------------------------------
//   // AGREGAR PRODUCTO AL CARRITO
//   // --------------------------------------------------------
//   void addItem(Product product) {
//     final index = _items.indexWhere(
//       (item) => item.product.idProducto == product.idProducto,
//     );

//     if (index >= 0) {
//       _items[index].quantity++;
//     } else {
//       _items.add(CartItem(product: product));
//     }

//     notifyListeners();
//   }

//   // --------------------------------------------------------
//   // ELIMINAR PRODUCTO COMPLETO
//   // --------------------------------------------------------
//   void removeItem(Product product) {
//     _items.removeWhere(
//       (item) => item.product.idProducto == product.idProducto,
//     );
//     notifyListeners();
//   }

//   // --------------------------------------------------------
//   // DISMINUIR CANTIDAD
//   // --------------------------------------------------------
//   void decreaseQuantity(Product product) {
//     final index = _items.indexWhere(
//       (item) => item.product.idProducto == product.idProducto,
//     );

//     if (index >= 0) {
//       if (_items[index].quantity > 1) {
//         _items[index].quantity--;
//       } else {
//         _items.removeAt(index);
//       }
//       notifyListeners();
//     }
//   }

//   // --------------------------------------------------------
//   // LIMPIAR TODO EL CARRITO
//   // --------------------------------------------------------
//   void clear() {
//     _items.clear();
//     notifyListeners();
//   }

//   // --------------------------------------------------------
//   // TOTAL EN DINERO (SUBTOTAL)
//   // --------------------------------------------------------
//   double get subtotal {
//     return _items.fold(0.0, (sum, item) => sum + item.total);
//   }

//   // --------------------------------------------------------
//   // CALCULAR IMPUESTO (19%)
//   // --------------------------------------------------------
//   double get impuestoMonto {
//     return subtotal * 0.19;
//   }

//   // --------------------------------------------------------
//   // TOTAL A PAGAR (SUBTOTAL + IMPUESTO)
//   // --------------------------------------------------------
//   double get totalPrice {
//     return subtotal + impuestoMonto;
//   }

//   // --------------------------------------------------------
//   // TOTAL DE UNIDADES EN EL CARRITO
//   // --------------------------------------------------------
//   int get totalItems {
//     return _items.fold(0, (sum, item) => sum + item.quantity);
//   }

//   // --------------------------------------------------------
//   // CONFIRMAR PEDIDO
//   // --------------------------------------------------------
//   Future<Map<String, dynamic>> confirmarPedido(int idUsuario) async {
//     if (_orderService == null) {
//       throw Exception('OrderService no está configurado');
//     }

//     if (_items.isEmpty) {
//       throw Exception('El carrito está vacío');
//     }

//     // Convertir CartItem a OrderItem usando el factory
//     final orderItems = _items.map((cartItem) {
//       return OrderItem.fromCartItem(cartItem);
//     }).toList();

//     print('🛒 Confirmando pedido con ${_items.length} productos');
//     print('💰 Subtotal: \$${subtotal.toStringAsFixed(2)}');
//     print('📊 Impuesto: \$${impuestoMonto.toStringAsFixed(2)}');
//     print('💵 Total: \$${totalPrice.toStringAsFixed(2)}');

//     // Crear la orden
//     final result = await _orderService!.crearOrden(
//       idUsuario: idUsuario,
//       subtotal: subtotal,
//       impuesto: 19.0,
//       total: totalPrice,
//       items: orderItems,
//     );

//     // Si fue exitoso, limpiar el carrito
//     if (result['success'] == true) {
//       clear();
//       print('✅ Carrito limpiado después de confirmar pedido');
//     }

//     return result;
//   }
// }
