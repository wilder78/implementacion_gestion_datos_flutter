// lib/widgets/products/product_card.dart

import 'package:flutter/material.dart';
import 'product_image.dart';
import 'quantity_selector.dart';

class ProductCard extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          ProductImage(imageUrl: p["imagen"]),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              p["nombre"] ?? "Producto",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          Text(
            "\$${p["precio"] ?? "---"}",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),

          const SizedBox(height: 6),

          QuantitySelector(
            quantity: quantity,
            onChanged: (value) {
              setState(() => quantity = value);
            },
          ),

          const SizedBox(height: 10),

          ElevatedButton(
            onPressed: () {},
            child: const Text("Agregar"),
          ),
        ],
      ),
    );
  }
}
