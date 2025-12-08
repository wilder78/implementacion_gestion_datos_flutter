// lib/widgets/widgets_product_list/product_card.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import './product_image.dart';
import './product_info.dart';
import './product_actions.dart';
import '../../providers/cart_provider.dart';

class ProductCard extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  int _quantity = 1;
  bool _isAddingToCart = false;

  void _incrementQuantity() => setState(() => _quantity++);
  void _decrementQuantity() {
    if (_quantity > 1) setState(() => _quantity--);
  }

  String _getImageUrl(Map<String, dynamic> product) {
    final imagenId = product["imagen"];
    if (imagenId == null || imagenId.toString().isEmpty) return "";
    if (imagenId.toString().startsWith("http")) return imagenId.toString();
    const String baseUrl = "http://TU_SERVIDOR/images/productos/";
    return "$baseUrl$imagenId.jpg";
  }

  String _extractName(Map<String, dynamic> product) {
    final keys = ["nombreProducto", "nombre", "name", "productName", "descripcion", "description"];
    for (final key in keys) {
      final value = product[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return "Producto";
  }

  double _extractPrice(Map<String, dynamic> product) {
    final priceValue = product["precioVenta"] ?? product["precio"] ?? product["price"] ?? product["valor"];
    if (priceValue is num) return priceValue.toDouble();
    if (priceValue is String) return double.tryParse(priceValue) ?? 0.0;
    return 0.0;
  }

  Future<void> _addToCart() async {
    if (_isAddingToCart) return;

    setState(() => _isAddingToCart = true);

    final normalizedProduct = {
      "id": widget.product["idProducto"] ?? widget.product["id"] ?? 0,
      "nombre": _extractName(widget.product),
      "precio": _extractPrice(widget.product),
      "imagen": _getImageUrl(widget.product),
    };

    // ⚠️ QUITAR EL AWAIT - addItem es void, no Future
    Provider.of<CartProvider>(context, listen: false).addItem(normalizedProduct, _quantity);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🛒 "${_extractName(widget.product)}" (x$_quantity) agregado al carrito'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    setState(() => _isAddingToCart = false);
  }

  @override
  Widget build(BuildContext context) {
    final discountValue = widget.product["descuento"];
    final hasDiscount = discountValue is num && discountValue > 0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProductImage(product: widget.product, hasDiscount: hasDiscount),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ProductInfo(product: widget.product),
                    ProductActions(
                      quantity: _quantity,
                      isAddingToCart: _isAddingToCart,
                      onIncrement: _incrementQuantity,
                      onDecrement: _decrementQuantity,
                      onAddToCart: _addToCart,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
