import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cart_provider.dart';

class CartItemWidget extends StatelessWidget {
  final Map<String, dynamic> item;

  const CartItemWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    final int quantity = item["cantidad"] ?? 1;
    final double price = (item["precio"] ?? 0).toDouble();
    final String name = item["nombre"] ?? "Producto";
    final String imageUrl = item["imagen"] ?? "";
    final dynamic itemId = item["id"];
    final double total = price * quantity;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),

        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            imageUrl,
            width: 65,
            height: 65,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 65,
              height: 65,
              color: Colors.grey[200],
              child: Icon(
                Icons.image_not_supported,
                size: 30,
                color: Colors.grey[400],
              ),
            ),
          ),
        ),

        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              "\$${price.toStringAsFixed(0)} c/u",
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
            const SizedBox(height: 2),
            Text(
              "Total: \$${total.toStringAsFixed(0)}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.orange,
                fontSize: 15,
              ),
            ),
          ],
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                Icons.remove,
                color: quantity > 1 ? Colors.orange : Colors.grey,
              ),
              onPressed: quantity > 1
                  ? () => cart.updateQuantity(itemId, quantity - 1)
                  : null,
            ),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                "$quantity",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),

            IconButton(
              icon: const Icon(Icons.add, color: Colors.orange),
              onPressed: () => cart.updateQuantity(itemId, quantity + 1),
            ),
          ],
        ),
      ),
    );
  }
}

