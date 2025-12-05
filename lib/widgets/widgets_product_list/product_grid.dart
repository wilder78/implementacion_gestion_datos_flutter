// widgets/widgets_product_list/product_grid.dart

import 'package:flutter/material.dart';
import './product_card.dart';

class ProductGrid extends StatelessWidget {
  final List<Map<String, dynamic>> products;

  const ProductGrid({
    super.key,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    // DEBUG CRÍTICO: Verificar lo que realmente llega
    debugPrint('🔄 ProductGrid.build() iniciado');
    debugPrint('📦 Número de productos recibidos: ${products.length}');
    
    if (products.isNotEmpty) {
      debugPrint('🔍 INSpeccionando el PRIMER producto:');
      debugPrint('   Tipo: ${products[0].runtimeType}');
      debugPrint('   Es Map?: ${products[0] is Map}');
      debugPrint('   Keys disponibles: ${(products[0] as Map).keys.join(', ')}');
      debugPrint('   Contiene "nombreProducto"?: ${(products[0] as Map).containsKey('nombreProducto')}');
      debugPrint('   Valor de "nombreProducto": "${(products[0] as Map)['nombreProducto']}"');
      debugPrint('   Contiene "nombre"?: ${(products[0] as Map).containsKey('nombre')}');
      debugPrint('   Producto completo: ${products[0]}');
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.62,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        
        // Debug para cada producto
        debugPrint('📱 ProductGrid item $index:');
        debugPrint('   nombreProducto: "${product['nombreProducto']}"');
        
        // FORZAR: Si no hay nombreProducto, buscar alternativas
        final Map<String, dynamic> safeProduct = Map.from(product);
        
        if (!safeProduct.containsKey('nombreProducto') || 
            safeProduct['nombreProducto'] == null || 
            safeProduct['nombreProducto'].toString().isEmpty) {
          
          debugPrint('   ⚠️  nombreProducto vacío o no existe');
          debugPrint('   Keys disponibles: ${safeProduct.keys.join(', ')}');
          
          // Buscar en otras posibles keys
          final alternativeKeys = ['nombre', 'name', 'productName', 'descripcion', 'description'];
          for (var key in alternativeKeys) {
            if (safeProduct.containsKey(key) && 
                safeProduct[key] != null && 
                safeProduct[key].toString().isNotEmpty) {
              safeProduct['nombreProducto'] = safeProduct[key].toString();
              debugPrint('   ✅ Usando key alternativa "$key": ${safeProduct[key]}');
              break;
            }
          }
          
          if (!safeProduct.containsKey('nombreProducto') || 
              safeProduct['nombreProducto'].toString().isEmpty) {
            safeProduct['nombreProducto'] = 'Producto ${index + 1}';
            debugPrint('   ⚠️  Asignando nombre por defecto');
          }
        }
        
        return ProductCard(product: safeProduct);
      },
    );
  }
}
