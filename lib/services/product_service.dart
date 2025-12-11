// lib/services/product_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductService {
  static const String _apiUrl = 'http://10.0.2.2:8080/api/products';

  /// Obtiene todos los productos desde la API
  Future<List<Map<String, dynamic>>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));

      if (response.statusCode != 200) {
        throw Exception('Error HTTP ${response.statusCode}');
      }

      final jsonData = json.decode(response.body);

      List<dynamic> productsList = [];

      if (jsonData is List) {
        productsList = jsonData;
      } else if (jsonData is Map) {
        const possibleKeys = ['products', 'data', 'items', 'productos'];
        for (final key in possibleKeys) {
          if (jsonData.containsKey(key) && jsonData[key] is List) {
            productsList = jsonData[key];
            break;
          }
        }
      }

      if (productsList.isEmpty) return [];

      return productsList
          .where((item) => item is Map<String, dynamic>)
          .map((item) => _normalizeProduct(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Obtiene solo los productos cuyo estado sea "Nuevo"
  Future<List<Map<String, dynamic>>> fetchNewProducts() async {
    final allProducts = await fetchProducts();
    return allProducts.where((product) {
      final estado = product['estado']?.toString().toLowerCase();
      return estado == 'nuevo';
    }).toList();
  }

  /// Normaliza los datos de producto para que siempre tengan las mismas claves
  Map<String, dynamic> _normalizeProduct(Map<String, dynamic> product) {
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

      final tipoProducto = product['tipoProducto'];
      if (tipoProducto != null && tipoProducto.toString().trim().isNotEmpty) {
        return tipoProducto.toString().trim();
      }

      return '';
    }

    String extractPrice(String priceKey, [String fallback = '0.00']) {
      final value = product[priceKey];
      if (value == null) return fallback;
      if (value is num) return value.toStringAsFixed(2);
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
          product['description']?.toString() ??
          '',
      'precioVenta': extractPrice('precioVenta', '0.00'),
      'precio': extractPrice('precioVenta', '0.00'),
      'precioCompra': extractPrice('precioCompra', '0.00'),
      'imagen': product['imagen']?.toString() ??
          product['image']?.toString() ??
          '',
      'stock': (product['stock'] is num) ? (product['stock'] as num).toInt() : 0,
      'categoria': product['categoria'],
      'tipoProducto': categoria,
      'modeloMoto': product['modelosMoto']?.toString() ??
          product['modelo']?.toString() ??
          '',
      'marcaRepuesto': product['marcaRepuesto']?.toString() ??
          product['marca']?.toString() ??
          '',
      'detalles': product['detalles']?.toString() ?? '',
      'medidaEstandar': product['medidaEstandar']?.toString() ?? '',
      // 🔹 Extraemos correctamente el estado.nombre si viene como objeto
      'estado': product['estado'] is Map
          ? product['estado']['nombre']?.toString() ?? ''
          : product['estado']?.toString() ?? '',
    };
  }
}


// // lib/services/product_service.dart
// import 'dart:convert';
// import 'package:http/http.dart' as http;

// class ProductService {
//   static const String _apiUrl = 'http://10.0.2.2:8080/api/products';

//   Future<List<Map<String, dynamic>>> fetchProducts() async {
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
//       'stock': (product['stock'] is num) ? (product['stock'] as num).toInt() : 0,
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
// }
