// lib/screens/product_list_screen.dart
import 'package:flutter/material.dart';
import '../services/product_service.dart';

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

  // 🔹 Normaliza texto para comparar categorías
  String _normalizeText(String text) {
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

  // 🔹 Filtra productos por categoría
  List<Map<String, dynamic>> _filterByCategory(
    List<Map<String, dynamic>> products,
    String categoryFilter,
  ) {
    if (categoryFilter.isEmpty) return products;

    final cleanFilter = _normalizeText(categoryFilter);

    final categoryVariations = {
      'repuesto': ['repuesto', 'repuestos', 'parte', 'partes'],
      'freno': ['freno', 'frenos'],
      'transmision': ['transmision'],
      'electrico': ['electrico', 'electricos'],
      'lubricante': ['lubricante', 'lubricantes'],
      'accesorio': ['accesorio', 'accesorios'],
    };

    final targetCategories = categoryVariations[cleanFilter] ?? [cleanFilter];

    return products.where((product) {
      final productCategory = product['tipoProducto'] ?? '';
      final cleanProductCategory = _normalizeText(productCategory);

      return targetCategories.any(
        (target) =>
            cleanProductCategory.contains(target) ||
            target.contains(cleanProductCategory),
      );
    }).toList();
  }

  // 🔹 Aplica filtro según tipo (categoría o estado)
  List<Map<String, dynamic>> _applyFilter(
    List<Map<String, dynamic>> products,
    String filterType,
    String filterValue,
  ) {
    if (filterType == 'estado') {
      return products
          .where(
            (p) =>
                p['estado']?.toString().toLowerCase() ==
                filterValue.toLowerCase(),
          )
          .toList();
    } else if (filterType == 'category') {
      return _filterByCategory(products, filterValue);
    }
    return products; // si es 'all' u otro caso
  }

  @override
  Widget build(BuildContext context) {
    final productService = ProductService();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          filterType == 'estado' && filterValue.toLowerCase() == 'nuevo'
              ? 'Productos Nuevos'
              : 'Productos',
        ),
      ),
      bottomNavigationBar: const HomeBottomNav(),
      body: Column(
        children: [
          const HomeCategories(),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: productService.fetchProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView();
                }
                if (snapshot.hasError) {
                  return ErrorView(error: snapshot.error.toString());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return EmptyProductsView(filterValue: filterValue);
                }

                final allProducts = snapshot.data!;
                final filteredProducts = _applyFilter(
                  allProducts,
                  filterType,
                  filterValue,
                );

                if (filteredProducts.isEmpty) {
                  return EmptyProductsView(filterValue: filterValue);
                }

                return ProductGrid(products: filteredProducts);
              },
            ),
          ),
        ],
      ),
    );
  }
}

// // screens/product_list_screen.dart

// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// import '../widgets/widgets_home/home_app_bar.dart';
// import '../widgets/widgets_home/home_bottom_nav.dart';
// import '../widgets/widgets_home/home_categories.dart';
// import '../widgets/widgets_product_list/product_grid.dart';
// import '../widgets/widgets_product_list/empty_products_view.dart';
// import '../widgets/widgets_product_list/loading_view.dart';
// import '../widgets/widgets_product_list/error_view.dart';

// class ProductListScreen extends StatelessWidget {
//   final String filterType;
//   final String filterValue;

//   static const String _apiUrl = 'http://10.0.2.2:8080/api/products';

//   const ProductListScreen({
//     super.key,
//     required this.filterType,
//     required this.filterValue,
//   });

//   Future<List<Map<String, dynamic>>> _fetchProducts() async {
//     try {
//       final response = await http.get(Uri.parse(_apiUrl));

//       if (response.statusCode != 200) {
//         throw Exception('Error HTTP ${response.statusCode}');
//       }

//       final jsonData = json.decode(response.body);

//       List<dynamic> productsList = [];

//       if (jsonData is List) {
//         productsList = jsonData;
//       } else if (jsonData is Map) {
//         const possibleKeys = ['products', 'data', 'items', 'productos'];
//         for (final key in possibleKeys) {
//           if (jsonData.containsKey(key) && jsonData[key] is List) {
//             productsList = jsonData[key];
//             break;
//           }
//         }
//       }

//       if (productsList.isEmpty) {
//         return [];
//       }

//       return productsList
//           .where((item) => item is Map<String, dynamic>)
//           .map((item) => _normalizeProduct(item as Map<String, dynamic>))
//           .toList();
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Map<String, dynamic> _normalizeProduct(Map<String, dynamic> product) {
//     String extractName() {
//       const nameKeys = ['nombreProducto', 'nombre', 'name', 'productName'];

//       for (final key in nameKeys) {
//         final value = product[key];
//         if (value != null && value.toString().trim().isNotEmpty) {
//           return value.toString().trim();
//         }
//       }
//       return 'Producto sin nombre';
//     }

//     String extractCategory() {
//       if (product['categoria'] is Map) {
//         final categoria = product['categoria'] as Map;
//         const catKeys = ['nombreCategoria', 'name', 'nombre'];

//         for (final key in catKeys) {
//           final value = categoria[key];
//           if (value != null && value.toString().trim().isNotEmpty) {
//             return value.toString().trim();
//           }
//         }
//       }

//       final tipoProducto = product['tipoProducto'];
//       if (tipoProducto != null && tipoProducto.toString().trim().isNotEmpty) {
//         return tipoProducto.toString().trim();
//       }

//       return '';
//     }

//     String extractPrice(String priceKey, [String fallback = '0.00']) {
//       final value = product[priceKey];

//       if (value == null) return fallback;
//       if (value is num) return value.toStringAsFixed(2);

//       if (value is String) {
//         final parsed = double.tryParse(value);
//         return parsed?.toStringAsFixed(2) ?? fallback;
//       }

//       return fallback;
//     }

//     final nombre = extractName();
//     final categoria = extractCategory();

//     return {
//       'idProducto': product['idProducto']?.toString() ?? '0',
//       'nombreProducto': nombre,
//       'nombre': nombre,
//       'descripcion': product['descripcion']?.toString() ??
//           product['description']?.toString() ??
//           '',
//       'precioVenta': extractPrice('precioVenta', '0.00'),
//       'precio': extractPrice('precioVenta', '0.00'),
//       'precioCompra': extractPrice('precioCompra', '0.00'),
//       'imagen': product['imagen']?.toString() ??
//           product['image']?.toString() ??
//           '',
//       'stock':
//           (product['stock'] is num) ? (product['stock'] as num).toInt() : 0,
//       'categoria': product['categoria'],
//       'tipoProducto': categoria,
//       'modeloMoto': product['modelosMoto']?.toString() ??
//           product['modelo']?.toString() ??
//           '',
//       'marcaRepuesto': product['marcaRepuesto']?.toString() ??
//           product['marca']?.toString() ??
//           '',
//       'detalles': product['detalles']?.toString() ?? '',
//       'medidaEstandar': product['medidaEstandar']?.toString() ?? '',
//     };
//   }

//   String _normalizeText(String text) {
//     return text
//         .toLowerCase()
//         .trim()
//         .replaceAll('á', 'a')
//         .replaceAll('é', 'e')
//         .replaceAll('í', 'i')
//         .replaceAll('ó', 'o')
//         .replaceAll('ú', 'u')
//         .replaceAll('ñ', 'n');
//   }

//   List<Map<String, dynamic>> _filterByCategory(
//     List<Map<String, dynamic>> products,
//     String categoryFilter,
//   ) {
//     if (categoryFilter.isEmpty) {
//       return products;
//     }

//     final cleanFilter = _normalizeText(categoryFilter);

//     final categoryVariations = {
//       'repuesto': ['repuesto', 'repuestos', 'parte', 'partes'],
//       'repuestos': ['repuesto', 'repuestos', 'parte', 'partes'],
//       'freno': ['freno', 'frenos'],
//       'frenos': ['freno', 'frenos'],
//       'transmision': ['transmision', 'transmision'],
//       'transmision': ['transmision', 'transmision'],
//       'electrico': ['electrico', 'electrico', 'electricos', 'electricos'],
//       'electricos': ['electrico', 'electrico', 'electricos', 'electricos'],
//       'lubricante': ['lubricante', 'lubricantes'],
//       'lubricantes': ['lubricante', 'lubricantes'],
//       'accesorio': ['accesorio', 'accesorios'],
//       'accesorios': ['accesorio', 'accesorios'],
//     };

//     final targetCategories = categoryVariations[cleanFilter] ?? [cleanFilter];

//     return products.where((product) {
//       final productCategory = product['tipoProducto'] ?? '';
//       final cleanProductCategory = _normalizeText(productCategory);

//       return targetCategories.any(
//         (target) =>
//             cleanProductCategory.contains(target) ||
//             target.contains(cleanProductCategory),
//       );
//     }).toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: const HomeAppBar(userName: "Invitado"),
//       bottomNavigationBar: const HomeBottomNav(),
//       body: Column(
//         children: [
//           const HomeCategories(),
//           Expanded(
//             child: FutureBuilder<List<Map<String, dynamic>>>(
//               future: _fetchProducts(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const LoadingView();
//                 }

//                 if (snapshot.hasError) {
//                   return ErrorView(error: snapshot.error.toString());
//                 }

//                 if (!snapshot.hasData || snapshot.data!.isEmpty) {
//                   return EmptyProductsView(filterValue: filterValue);
//                 }

//                 final allProducts = snapshot.data!;
//                 final filteredProducts = _filterByCategory(
//                   allProducts,
//                   filterValue,
//                 );

//                 if (filteredProducts.isEmpty) {
//                   return EmptyProductsView(filterValue: filterValue);
//                 }

//                 return ProductGrid(products: filteredProducts);
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
