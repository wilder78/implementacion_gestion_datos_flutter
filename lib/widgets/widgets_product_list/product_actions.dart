// widgets/widgets_product_list/product_actions.dart

import 'package:flutter/material.dart';
import './quantity_selector.dart';
import './add_to_cart_button.dart';

class ProductActions extends StatelessWidget {
  final int quantity;
  final bool isAddingToCart;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onAddToCart;

  const ProductActions({
    super.key,
    required this.quantity,
    required this.isAddingToCart,
    required this.onIncrement,
    required this.onDecrement,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        QuantitySelector(
          quantity: quantity,
          onIncrement: onIncrement,
          onDecrement: onDecrement,
        ),
        const SizedBox(height: 6),
        AddToCartButton(
          isAddingToCart: isAddingToCart,
          onAddToCart: onAddToCart,
        ),
      ],
    );
  }
}