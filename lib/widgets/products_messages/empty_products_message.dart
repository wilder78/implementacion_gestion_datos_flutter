// widgets/products_messages/empty_products_message.dart

import 'package:flutter/material.dart';

class EmptyProductsMessage extends StatelessWidget {
  final String filter;

  const EmptyProductsMessage(this.filter, {super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        "No hay productos para el filtro: $filter",
        style: const TextStyle(fontSize: 16, color: Colors.grey),
      ),
    );
  }
}
