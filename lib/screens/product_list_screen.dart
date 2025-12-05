// screens/product_list_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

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

  static const String _apiUrl = 'http://10.0.2.2:8080/api/products';

  const ProductListScreen({
    super.key,
    required this.filterType,
    required this.filterValue,
  });

  Future<List<Map<String, dynamic>>> _fetchProducts() async {
    debugPrint('🌐 Solicitando productos de: $_apiUrl');
    
    try {
      final response = await http.get(Uri.parse(_apiUrl));
      
      if (response.statusCode != 200) {
        throw Exception('Error HTTP ${response.statusCode}: ${response.body}');
      }

      final jsonData = json.decode(response.body);
      debugPrint('✅ Respuesta JSON recibida, tipo: ${jsonData.runtimeType}');

      List<dynamic> productsList = [];

      // Manejar diferentes estructuras de respuesta
      if (jsonData is List) {
        productsList = jsonData;
        debugPrint('📋 Lista directa con ${productsList.length} productos');
      } else if (jsonData is Map) {
        const possibleKeys = ['products', 'data', 'items', 'productos'];
        for (final key in possibleKeys) {
          if (jsonData.containsKey(key) && jsonData[key] is List) {
            productsList = jsonData[key];
            debugPrint('📋 Lista encontrada en key "$key" con ${productsList.length} productos');
            break;
          }
        }
      }

      if (productsList.isEmpty) {
        debugPrint('⚠️ La API devolvió una lista vacía');
        return [];
      }

      // Normalizar todos los productos
      final normalized = productsList
          .where((item) => item is Map<String, dynamic>)
          .map((item) => _normalizeProduct(item as Map<String, dynamic>))
          .toList();

      debugPrint('✅ Total productos normalizados: ${normalized.length}');
      
      // Mostrar categorías únicas
      final uniqueCategories = normalized
          .map((p) => p['tipoProducto'] as String)
          .where((cat) => cat.isNotEmpty)
          .toSet()
          .toList();
      debugPrint('📂 Categorías encontradas: $uniqueCategories');

      return normalized;

    } catch (e) {
      debugPrint('❌ Error al cargar productos: $e');
      rethrow;
    }
  }

  Map<String, dynamic> _normalizeProduct(Map<String, dynamic> product) {
    // Extraer nombre
    String extractName() {
      const nameKeys = ['nombreProducto', 'nombre', 'name', 'productName'];
      
      for (final key in nameKeys) {
        final value = product[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString().trim();
        }
      }
      
      return 'Producto sin nombre';
    }

    // Extraer categoría
    String extractCategory() {
      if (product['categoria'] is Map) {
        final categoria = product['categoria'] as Map;
        const catKeys = ['nombreCategoria', 'name', 'nombre'];
        
        for (final key in catKeys) {
          final value = categoria[key];
          if (value != null && value.toString().trim().isNotEmpty) {
            return value.toString().trim();
          }
        }
      }
      
      // Fallback a tipoProducto si existe
      final tipoProducto = product['tipoProducto'];
      if (tipoProducto != null && tipoProducto.toString().trim().isNotEmpty) {
        return tipoProducto.toString().trim();
      }
      
      return '';
    }

    // Extraer precio
    String extractPrice(String priceKey, [String fallback = '0.00']) {
      final value = product[priceKey];
      
      if (value == null) return fallback;
      
      if (value is num) {
        return value.toStringAsFixed(2);
      }
      
      if (value is String) {
        final parsed = double.tryParse(value);
        return parsed?.toStringAsFixed(2) ?? fallback;
      }
      
      return fallback;
    }

    final nombre = extractName();
    final categoria = extractCategory();

    return {
      'idProducto': product['idProducto']?.toString() ?? '0',
      'nombreProducto': nombre,
      'nombre': nombre,
      'descripcion': product['descripcion']?.toString() ?? 
                    product['description']?.toString() ?? '',
      'precioVenta': extractPrice('precioVenta', '0.00'),
      'precio': extractPrice('precioVenta', '0.00'),
      'precioCompra': extractPrice('precioCompra', '0.00'),
      'imagen': product['imagen']?.toString() ?? 
               product['image']?.toString() ?? '',
      'stock': (product['stock'] is num) ? (product['stock'] as num).toInt() : 0,
      'categoria': product['categoria'],
      'tipoProducto': categoria,
      'modeloMoto': product['modelosMoto']?.toString() ?? 
                   product['modelo']?.toString() ?? '',
      'marcaRepuesto': product['marcaRepuesto']?.toString() ?? 
                      product['marca']?.toString() ?? '',
      'detalles': product['detalles']?.toString() ?? '',
      'medidaEstandar': product['medidaEstandar']?.toString() ?? '',
    };
  }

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

  List<Map<String, dynamic>> _filterByCategory(
    List<Map<String, dynamic>> products,
    String categoryFilter,
  ) {
    if (categoryFilter.isEmpty) {
      debugPrint('⚠️ Filtro vacío, mostrando todos los productos');
      return products;
    }

    final cleanFilter = _normalizeText(categoryFilter);
    debugPrint('\n🔍 ===== FILTRANDO PRODUCTOS =====');
    debugPrint('🔍 Filtro solicitado: "$categoryFilter" → normalizado: "$cleanFilter"');
    debugPrint('🔍 Total productos antes del filtro: ${products.length}');
    
    // Mapeo de categorías con variaciones
    final categoryVariations = {
      'repuesto': ['repuesto', 'repuestos', 'parte', 'partes'],
      'repuestos': ['repuesto', 'repuestos', 'parte', 'partes'],
      'freno': ['freno', 'frenos'],
      'frenos': ['freno', 'frenos'],
      'transmision': ['transmision', 'transmision'],
      'transmisión': ['transmision', 'transmision'],
      'electrico': ['electrico', 'electrico', 'electricos', 'electricos'],
      'eléctrico': ['electrico', 'electrico', 'electricos', 'electricos'],
      'electricos': ['electrico', 'electrico', 'electricos', 'electricos'],
      'eléctricos': ['electrico', 'electrico', 'electricos', 'electricos'],
      'lubricante': ['lubricante', 'lubricantes'],
      'lubricantes': ['lubricante', 'lubricantes'],
      'accesorio': ['accesorio', 'accesorios'],
      'accesorios': ['accesorio', 'accesorios'],
    };

    final targetCategories = categoryVariations[cleanFilter] ?? [cleanFilter];
    debugPrint('🎯 Buscando coincidencias con: $targetCategories');
    
    final filtered = products.where((product) {
      final productCategory = product['tipoProducto'] ?? '';
      final cleanProductCategory = _normalizeText(productCategory);
      
      // Debug cada producto
      final matches = targetCategories.any((target) => 
        cleanProductCategory.contains(target) || target.contains(cleanProductCategory)
      );
      
      if (matches) {
        debugPrint('  ✅ ${product['nombreProducto']} → Categoría: "$productCategory"');
      }
      
      return matches;
    }).toList();

    debugPrint('✅ Total productos filtrados: ${filtered.length}');
    debugPrint('🔍 ===== FIN FILTRO =====\n');
    
    return filtered;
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
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _fetchProducts(),
              builder: (context, snapshot) {
                // Mostrar estado de carga
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView();
                }

                // Manejar errores
                if (snapshot.hasError) {
                  debugPrint('❌ Error en FutureBuilder: ${snapshot.error}');
                  return ErrorView(error: snapshot.error.toString());
                }

                // Verificar datos
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  debugPrint('ℹ️ No hay datos disponibles');
                  return EmptyProductsView(filterValue: filterValue);
                }

                final allProducts = snapshot.data!;
                debugPrint('\n📦 Total productos cargados: ${allProducts.length}');

                // Aplicar filtro
                final filteredProducts = _filterByCategory(
                  allProducts, 
                  filterValue
                );

                if (filteredProducts.isEmpty) {
                  debugPrint('⚠️ No se encontraron productos para la categoría "$filterValue"');
                  return EmptyProductsView(filterValue: filterValue);
                }

                // Debug de los primeros 3 productos filtrados
                debugPrint('\n🎯 Primeros productos a mostrar:');
                for (int i = 0; i < (filteredProducts.length < 3 ? filteredProducts.length : 3); i++) {
                  final p = filteredProducts[i];
                  debugPrint('   ${i + 1}. "${p['nombreProducto']}" - \$${p['precioVenta']} - Cat: ${p['tipoProducto']}');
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

//   // ⚠️ URL de tu API: ¡REEMPLAZA ESTA URL CON TU ENDPOINT REAL!
//   static const String _apiUrl = 'http://10.0.2.2:8080/api/products';

//   const ProductListScreen({
//     super.key,
//     required this.filterType,
//     required this.filterValue,
//   });

//   // 🌐 Función para cargar productos desde la API
//   Future<List<dynamic>> _loadProducts() async {
//     final uri = Uri.parse(_apiUrl);
    
//     debugPrint('🌐 Fetching products from: $uri');

//     try {
//       final response = await http.get(uri);

//       debugPrint('📡 Status Code: ${response.statusCode}');
//       debugPrint('📄 Response Body (primeros 500 chars): ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}');

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
        
//         debugPrint('📊 Tipo de dato recibido: ${data.runtimeType}');

//         // Si la API devuelve directamente una lista
//         if (data is List) {
//           debugPrint('✅ Es una lista con ${data.length} elementos');
//           return data;
//         } 
//         // Si devuelve un objeto, imprimir todas las keys
//         else if (data is Map) {
//           debugPrint('📦 Es un Map con keys: ${data.keys.toList()}');
          
//           // Intentar con diferentes nombres de keys comunes
//           if (data.containsKey('products')) {
//             debugPrint('✅ Encontrado key "products"');
//             return data['products'] as List<dynamic>;
//           } else if (data.containsKey('data')) {
//             debugPrint('✅ Encontrado key "data"');
//             return data['data'] as List<dynamic>;
//           } else if (data.containsKey('items')) {
//             debugPrint('✅ Encontrado key "items"');
//             return data['items'] as List<dynamic>;
//           } else {
//             // Mostrar el contenido completo del Map
//             debugPrint('❌ Estructura del Map: $data');
//             throw FormatException('La API devolvió un objeto pero sin key conocida. Keys disponibles: ${data.keys.toList()}');
//           }
//         } 
//         else {
//           debugPrint('❌ Tipo de dato desconocido: ${data.runtimeType}');
//           throw FormatException('La API no devolvió una lista ni un objeto válido.');
//         }
//       } else {
//         debugPrint('❌ HTTP Error ${response.statusCode}');
//         debugPrint('Body: ${response.body}');
//         throw Exception('Fallo al cargar productos (HTTP ${response.statusCode}).');
//       }
//     } catch (e) {
//       debugPrint('❌ Error cargando productos: $e');
//       debugPrint('Stack trace: ${StackTrace.current}');
//       rethrow;
//     }
//   }

//   String _normalizeString(String text) {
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

//   List<Map<String, dynamic>> _filterProducts(List<dynamic> products) {
//     final cleanFilterValue = _normalizeString(filterValue);

//     // Mapeo de categorías
//     final categoryMap = {
//       'repuesto': ['repuesto', 'repuestos'],
//       'repuestos': ['repuesto', 'repuestos'],
//       'freno': ['freno', 'frenos'],
//       'frenos': ['freno', 'frenos'],
//       'transmision': ['transmision', 'transmisión'],
//       'transmisión': ['transmision', 'transmisión'],
//       'electrico': ['electrico', 'eléctrico', 'electricos', 'eléctricos'],
//       'eléctrico': ['electrico', 'eléctrico', 'electricos', 'eléctricos'],
//       'electricos': ['electrico', 'eléctrico', 'electricos', 'eléctricos'],
//       'eléctricos': ['electrico', 'eléctrico', 'electricos', 'eléctricos'],
//       'lubricante': ['lubricante', 'lubricantes'],
//       'lubricantes': ['lubricante', 'lubricantes'],
//       'accesorio': ['accesorio', 'accesorios'],
//       'accesorios': ['accesorio', 'accesorios'],
//     };

//     final targetValues = categoryMap[cleanFilterValue] ?? [cleanFilterValue];

//     return products
//         .where((p) {
//           if (p is! Map<String, dynamic>) return false;
          
//           // 🔧 FIX: Buscar en categoria.nombreCategoria en lugar de tipoProducto
//           String categoryName = "";
          
//           if (p.containsKey("categoria") && p["categoria"] is Map) {
//             categoryName = _normalizeString(
//               p["categoria"]["nombreCategoria"] ?? ""
//             );
//           }
          
//           // Debug: ver qué categoría tiene cada producto
//           debugPrint('Producto: ${p["nombreProducto"]} - Categoría: $categoryName');
          
//           // Verificar si la categoría coincide con alguno de los valores objetivo
//           return targetValues.any(
//             (target) => _normalizeString(target) == categoryName,
//           );
//         })
//         .map((p) => p as Map<String, dynamic>)
//         .toList();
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
//             child: FutureBuilder<List<dynamic>>(
//               future: _loadProducts(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const LoadingView();
//                 }

//                 if (snapshot.hasError) {
//                   return ErrorView(error: snapshot.error.toString());
//                 }

//                 if (!snapshot.hasData || snapshot.data == null) {
//                   return const ErrorView(
//                     error: "No se pudo cargar la lista de productos.",
//                   );
//                 }

//                 // Aplicar el filtro local
//                 final filtered = _filterProducts(snapshot.data!);
                
//                 debugPrint('📦 Productos filtrados para "$filterValue": ${filtered.length}');

//                 if (filtered.isEmpty) {
//                   return EmptyProductsView(filterValue: filterValue);
//                 }

//                 return ProductGrid(products: filtered);
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }




// // screens/product_list_screen.dart

// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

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

//   const ProductListScreen({
//     super.key,
//     required this.filterType,
//     required this.filterValue,
//   });

//   Future<List<dynamic>> _loadProducts() async {
//     final jsonString = await rootBundle.loadString('assets/data/products.json');
//     return json.decode(jsonString) as List<dynamic>;
//   }

//   String _normalizeString(String text) {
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

//   List<Map<String, dynamic>> _filterProducts(List<dynamic> products) {
//     final cleanFilterValue = _normalizeString(filterValue);

//     final categoryMap = {
//       'repuesto': ['repuesto', 'repuestos'],
//       'repuestos': ['repuesto', 'repuestos'],
//       'freno': ['freno', 'frenos'],
//       'frenos': ['freno', 'frenos'],
//       'transmision': ['transmision', 'transmisión'],
//       'transmisión': ['transmision', 'transmisión'],
//       'electrico': ['electrico', 'eléctrico', 'electricos', 'eléctricos'],
//       'eléctrico': ['electrico', 'eléctrico', 'electricos', 'eléctricos'],
//       'electricos': ['electrico', 'eléctrico', 'electricos', 'eléctricos'],
//       'eléctricos': ['electrico', 'eléctrico', 'electricos', 'eléctricos'],
//       'lubricante': ['lubricante', 'lubricantes'],
//       'lubricantes': ['lubricante', 'lubricantes'],
//       'accesorio': ['accesorio', 'accesorios'],
//       'accesorios': ['accesorio', 'accesorios'],
//     };

//     final targetValues = categoryMap[cleanFilterValue] ?? [cleanFilterValue];

//     return products
//         .where((p) {
//           if (p is! Map<String, dynamic>) return false;
//           final tipoProductoJSON = _normalizeString(p["tipoProducto"] ?? "");
//           return targetValues.any(
//             (target) => _normalizeString(target) == tipoProductoJSON,
//           );
//         })
//         .map((p) => p as Map<String, dynamic>)
//         .toList();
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
//             child: FutureBuilder<List<dynamic>>(
//               future: _loadProducts(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const LoadingView();
//                 }

//                 if (snapshot.hasError) {
//                   return ErrorView(error: snapshot.error.toString());
//                 }

//                 if (!snapshot.hasData || snapshot.data == null) {
//                   return const ErrorView(
//                     error: "No se pudo cargar la lista de productos.",
//                   );
//                 }

//                 final filtered = _filterProducts(snapshot.data!);

//                 if (filtered.isEmpty) {
//                   return EmptyProductsView(filterValue: filterValue);
//                 }

//                 return ProductGrid(products: filtered);
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

