// lib/widgets/cart/cart_list_header.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';

class CartListHeader extends StatelessWidget {
  const CartListHeader({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos Consumer si solo necesitamos leer el CartProvider aquí
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Productos (${cart.totalItems})",
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Chip(
                label: Text(
                  "Total: \$${cart.finalTotal.toStringAsFixed(0)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                backgroundColor: Colors.orange,
                labelStyle: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        );
      },
    );
  }
}