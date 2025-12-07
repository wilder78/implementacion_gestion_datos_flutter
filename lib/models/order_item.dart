// lib/models/order_item.dart
import 'cart_model.dart'; // Para acceder a CartItem

class OrderItem {
  final int idProducto;
  final String nombreProducto;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;

  OrderItem({
    required this.idProducto,
    required this.nombreProducto,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
  });

  factory OrderItem.fromCartItem(CartItem cartItem) {
    return OrderItem(
      idProducto: int.parse(cartItem.product.idProducto),
      nombreProducto: cartItem.product.nombre,
      cantidad: cartItem.quantity,
      precioUnitario: cartItem.product.precioVenta,
      subtotal: cartItem.total,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idProducto': idProducto,
      'nombreProducto': nombreProducto,
      'cantidad': cantidad,
      'precioUnitario': precioUnitario,
      'subtotal': subtotal,
    };
  }
}