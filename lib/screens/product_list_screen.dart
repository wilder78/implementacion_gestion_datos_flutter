// screens/product_list_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/widgets_home/home_app_bar.dart';
import '../widgets/widgets_home/home_bottom_nav.dart';
import '../widgets/widgets_home/home_categories.dart';
import '../widgets/widgets_product_list/product_grid.dart';
import '../widgets/widgets_product_list/empty_products_view.dart';
import '../widgets/widgets_product_list/loading_view.dart';
import '../widgets/widgets_product_list/error_view.dart';

class ProductListScreen extends StatelessWidget {
  final String filterType;
  final String filterValue;

  const ProductListScreen({
    super.key,
    required this.filterType,
    required this.filterValue,
  });

  Future<List<dynamic>> _loadProducts() async {
    final jsonString = await rootBundle.loadString('assets/data/products.json');
    return json.decode(jsonString) as List<dynamic>;
  }

  String _normalizeString(String text) {
    return text
        .toLowerCase()
        .trim()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ñ', 'n');
  }

  List<Map<String, dynamic>> _filterProducts(List<dynamic> products) {
    final cleanFilterValue = _normalizeString(filterValue);

    final categoryMap = {
      'repuesto': ['repuesto', 'repuestos'],
      'repuestos': ['repuesto', 'repuestos'],
      'freno': ['freno', 'frenos'],
      'frenos': ['freno', 'frenos'],
      'transmision': ['transmision', 'transmisión'],
      'transmisión': ['transmision', 'transmisión'],
      'electrico': ['electrico', 'eléctrico', 'electricos', 'eléctricos'],
      'eléctrico': ['electrico', 'eléctrico', 'electricos', 'eléctricos'],
      'electricos': ['electrico', 'eléctrico', 'electricos', 'eléctricos'],
      'eléctricos': ['electrico', 'eléctrico', 'electricos', 'eléctricos'],
      'lubricante': ['lubricante', 'lubricantes'],
      'lubricantes': ['lubricante', 'lubricantes'],
      'accesorio': ['accesorio', 'accesorios'],
      'accesorios': ['accesorio', 'accesorios'],
    };

    final targetValues = categoryMap[cleanFilterValue] ?? [cleanFilterValue];

    return products
        .where((p) {
          if (p is! Map<String, dynamic>) return false;
          final tipoProductoJSON = _normalizeString(p["tipoProducto"] ?? "");
          return targetValues.any(
            (target) => _normalizeString(target) == tipoProductoJSON,
          );
        })
        .map((p) => p as Map<String, dynamic>)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const HomeAppBar(userName: "Invitado"),
      bottomNavigationBar: const HomeBottomNav(),
      body: Column(
        children: [
          const HomeCategories(),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _loadProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView();
                }

                if (snapshot.hasError) {
                  return ErrorView(error: snapshot.error.toString());
                }

                if (!snapshot.hasData || snapshot.data == null) {
                  return const ErrorView(
                    error: "No se pudo cargar la lista de productos.",
                  );
                }

                final filtered = _filterProducts(snapshot.data!);

                if (filtered.isEmpty) {
                  return EmptyProductsView(filterValue: filterValue);
                }

                return ProductGrid(products: filtered);
              },
            ),
          ),
        ],
      ),
    );
  }
}

