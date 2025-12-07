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

// // widgets/widgets_product_list/product_card.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import './product_image.dart';
// import './product_info.dart';
// import './product_actions.dart';
// import '../../providers/cart_provider.dart';

// class ProductCard extends StatefulWidget {
//   final Map<String, dynamic> product;

//   const ProductCard({super.key, required this.product});

//   @override
//   State<ProductCard> createState() => _ProductCardState();
// }

// class _ProductCardState extends State<ProductCard> {
//   int _quantity = 1;
//   bool _isAddingToCart = false;

//   void _incrementQuantity() {
//     setState(() {
//       _quantity++;
//     });
//   }

//   void _decrementQuantity() {
//     if (_quantity > 1) {
//       setState(() {
//         _quantity--;
//       });
//     }
//   }

//   String _getImageUrl(Map<String, dynamic> product) {
//     final imagenId = product["imagen"] ?? "";

//     if (imagenId.startsWith('http://') || imagenId.startsWith('https://')) {
//       return imagenId;
//     }

//     const String baseUrl = "http://TU_SERVIDOR/images/productos/";
//     return "$baseUrl$imagenId.jpg";
//   }

//   // NUEVO MÉTODO: Extraer nombre de cualquier posible clave
//   String _extractName(Map<String, dynamic> product) {
//     // Debug para ver qué tenemos
//     debugPrint('🔍 ProductCard - extractName:');
//     debugPrint('   Keys disponibles: ${product.keys.join(', ')}');
//     debugPrint('   nombreProducto: "${product['nombreProducto']}"');
//     debugPrint('   nombre: "${product['nombre']}"');
    
//     // Buscar en todas las posibles claves
//     final nameKeys = [
//       'nombreProducto', // Esta es la clave que usamos en la normalización
//       'nombre',
//       'name',
//       'productName',
//       'descripcion',  // Fallback
//       'description',   // Fallback
//     ];
    
//     for (var key in nameKeys) {
//       if (product.containsKey(key) && 
//           product[key] != null && 
//           product[key].toString().trim().isNotEmpty) {
//         final name = product[key].toString();
//         debugPrint('   ✅ Nombre encontrado en clave "$key": $name');
//         return name;
//       }
//     }
    
//     debugPrint('   ⚠️ No se encontró nombre, usando por defecto');
//     return 'Producto';
//   }

//   Future<void> _addToCart() async {
//     if (_isAddingToCart) return;

//     setState(() {
//       _isAddingToCart = true;
//     });

//     await Future.delayed(const Duration(milliseconds: 400));

//     // CORREGIDO: Usar _extractName() en lugar de buscar directamente
//     final normalizedProduct = {
//       "id": widget.product["idProducto"] ??
//           widget.product["id"] ??
//           widget.product["codigo"] ??
//           0,
//       "nombre": _extractName(widget.product), // ¡CORREGIDO AQUÍ!
//       "precio": _extractPrice(widget.product),
//       "imagen": _getImageUrl(widget.product),
//     };

//     Provider.of<CartProvider>(
//       context,
//       listen: false,
//     ).addItem(normalizedProduct, _quantity);

//     if (!mounted) return;

//     // CORREGIDO: También aquí usar _extractName()
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           '🛒 Agregado "${_extractName(widget.product)}" (x$_quantity) al carrito.',
//         ),
//         duration: const Duration(seconds: 2),
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//     );

//     setState(() {
//       _isAddingToCart = false;
//     });
//   }

//   double _extractPrice(Map<String, dynamic> product) {
//     final priceValue = product["precioVenta"] ??
//         product["precio"] ??
//         product["price"] ??
//         product["valor"] ??
//         0;

//     if (priceValue is num) {
//       return priceValue.toDouble();
//     } else if (priceValue is String) {
//       return double.tryParse(priceValue) ?? 0.0;
//     }

//     return 0.0;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final discountValue = widget.product["descuento"];
//     final hasDiscount =
//         discountValue != null && (discountValue is num && discountValue > 0);

//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.1),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             ProductImage(product: widget.product, hasDiscount: hasDiscount),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.all(10),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     ProductInfo(product: widget.product),
//                     ProductActions(
//                       quantity: _quantity,
//                       isAddingToCart: _isAddingToCart,
//                       onIncrement: _incrementQuantity,
//                       onDecrement: _decrementQuantity,
//                       onAddToCart: _addToCart,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
