// widgets/widgets_product_list/product_info.dart

import 'package:flutter/material.dart';

class ProductInfo extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductInfo({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final nombre = product["nombre"] ?? "Producto sin nombre";
    final descripcion = product["descripcion"] ?? "Sin descripción disponible.";
    final precio = product["precioVenta"] ?? '0';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nombre del producto
        Text(
          nombre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 2),
        
        // Descripción
        Text(
          descripcion,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        
        // Precio
        Text(
          "\$$precio",
          style: const TextStyle(
            fontSize: 15,
            color: Colors.deepOrange,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}