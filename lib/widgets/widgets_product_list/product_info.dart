// widgets/widgets_product_list/product_info.dart

import 'package:flutter/material.dart';

class ProductInfo extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductInfo({
    super.key,
    required this.product,
  });

  // Método para extraer el nombre de forma robusta
  String _extractProductName() {
    // Debug: ver qué contiene el producto
    debugPrint('🔍 ProductInfo - Keys disponibles: ${product.keys.join(', ')}');
    
    // Lista de posibles claves para el nombre (orden de prioridad)
    final possibleNameKeys = [
      'nombreProducto', // Prioridad 1: la clave que usa la normalización
      'nombre',         // Prioridad 2
      'name',           // Prioridad 3 (inglés)
      'productName',    // Prioridad 4
      'descripcion',    // Prioridad 5 (fallback)
      'description',    // Prioridad 6 (fallback inglés)
      'detalles',       // Prioridad 7 (último fallback)
    ];
    
    for (var key in possibleNameKeys) {
      if (product.containsKey(key) && 
          product[key] != null && 
          product[key].toString().trim().isNotEmpty) {
        final name = product[key].toString().trim();
        debugPrint('✅ Nombre encontrado en clave "$key": $name');
        return name;
      }
    }
    
    debugPrint('⚠️ No se encontró nombre en ninguna clave conocida');
    debugPrint('🔍 Producto completo: $product');
    return "Producto sin nombre";
  }

  // Método para extraer la descripción
  String _extractProductDescription() {
    final possibleDescKeys = [
      'descripcion',
      'description',
      'detalles',
    ];
    
    for (var key in possibleDescKeys) {
      if (product.containsKey(key) && 
          product[key] != null && 
          product[key].toString().trim().isNotEmpty) {
        return product[key].toString().trim();
      }
    }
    
    return "Sin descripción disponible.";
  }

  // Método para extraer el precio formateado
  String _extractFormattedPrice() {
    final possiblePriceKeys = [
      'precioVenta',
      'precio',
      'price',
      'valor',
    ];
    
    for (var key in possiblePriceKeys) {
      if (product.containsKey(key) && product[key] != null) {
        final priceValue = product[key];
        
        if (priceValue is num) {
          return priceValue.toStringAsFixed(2);
        } else if (priceValue is String) {
          // Intentar parsear si es string numérico
          final parsed = double.tryParse(priceValue);
          if (parsed != null) {
            return parsed.toStringAsFixed(2);
          }
          return priceValue; // Devolver el string tal cual
        }
      }
    }
    
    return '0.00';
  }

  @override
  Widget build(BuildContext context) {
    // Extraer datos usando métodos robustos
    final nombre = _extractProductName();
    final descripcion = _extractProductDescription();
    final precio = _extractFormattedPrice();

    // Debug final antes de mostrar
    debugPrint('📋 ProductInfo - Datos a mostrar:');
    debugPrint('   Nombre: "$nombre"');
    debugPrint('   Descripción: "$descripcion"');
    debugPrint('   Precio: "\$$precio"');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nombre del producto - ¡ESTO ES LO CRÍTICO!
        Text(
          nombre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: Colors.black87,
          ),
        ),
        
        const SizedBox(height: 2),
        
        // Descripción
        Text(
          descripcion,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
            height: 1.2,
          ),
        ),
        
        const SizedBox(height: 4),
        
        // Precio
        Text(
          "\$$precio",
          style: const TextStyle(
            fontSize: 15,
            color: Colors.deepOrange,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

