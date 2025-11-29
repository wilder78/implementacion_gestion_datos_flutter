import 'package:flutter/foundation.dart';
import 'product.dart';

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

  List<CartItem> get items => List.unmodifiable(_items);

  // --------------------------------------------------------
  // AGREGAR PRODUCTO AL CARRITO
  // --------------------------------------------------------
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

  // --------------------------------------------------------
  // ELIMINAR PRODUCTO COMPLETO
  // --------------------------------------------------------
  void removeItem(Product product) {
    _items.removeWhere(
      (item) => item.product.idProducto == product.idProducto,
    );
    notifyListeners();
  }

  // --------------------------------------------------------
  // DISMINUIR CANTIDAD
  // --------------------------------------------------------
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

  // --------------------------------------------------------
  // LIMPIAR TODO EL CARRITO
  // --------------------------------------------------------
  void clear() {
    _items.clear();
    notifyListeners();
  }

  // --------------------------------------------------------
  // TOTAL EN DINERO
  // --------------------------------------------------------
  double get totalPrice {
    return _items.fold(0.0, (sum, item) => sum + item.total);
  }

  // --------------------------------------------------------
  // TOTAL DE UNIDADES EN EL CARRITO
  // --------------------------------------------------------
  int get totalItems {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }
}

