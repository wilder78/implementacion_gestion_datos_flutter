// widgets/products/product_grid.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/products/product_card.dart';
import '../products_messages/empty_products_message.dart';
import '../products_messages/error_message.dart';

class ProductGrid extends StatelessWidget {
  final String filterType;
  final String filterValue;

  const ProductGrid({
    super.key,
    required this.filterType,
    required this.filterValue,
  });

  Future<List<dynamic>> _loadProducts() async {
    final jsonString = await rootBundle.loadString('assets/data/products.json');
    return json.decode(jsonString) as List<dynamic>;
  }

  List<Map<String, dynamic>> _filterProducts(
      List<dynamic> products, String filterValue) {
    final cleanFilterValue = filterValue.toLowerCase().trim();

    final acceptedValues = {
      'repuestos': ['repuesto', 'repuestos'],
      'frenos': ['freno', 'frenos'],
      'transmision': ['transmisión', 'transmision'],
      'electrico': ['eléctrico', 'electrico', 'eléctricos', 'electricos'],
      'lubricante': ['lubricante', 'lubricantes'],
      'accesorio': ['accesorio', 'accesorios'],
    };

    final targetValues = acceptedValues[cleanFilterValue] ?? [cleanFilterValue];

    return products
        .where((p) {
          if (p is! Map<String, dynamic>) return false;

          final tipo = (p["tipoProducto"] ?? "")
              .toString()
              .toLowerCase()
              .trim();

          return targetValues.contains(tipo);
        })
        .map((p) => p as Map<String, dynamic>)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _loadProducts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return ErrorMessage(snapshot.error.toString());
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const ErrorMessage("No se pudo cargar la data.");
        }

        final filtered = _filterProducts(snapshot.data!, filterValue);

        if (filtered.isEmpty) {
          return EmptyProductsMessage(filterValue);
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filtered.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.62,
          ),
          itemBuilder: (_, i) => ProductCard(product: filtered[i]),
        );
      },
    );
  }
}
