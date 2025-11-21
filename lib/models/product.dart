// lib/models/product.dart

import 'package:flutter/material.dart';

class Product {
  // Atributos requeridos explícitamente 
  final String id;
  final String name;
  final double price;
  final String description;
  final String imageUrl;
  final String category;
  final int stock;

  // Atributos adicionales necesarios o sugeridos por otros estados (Home, Detail)
  final double rating; // Sugerido por la tarjeta de producto en HomeScreen
  final bool isFeatured; // Para 'Productos destacados' del Home 
  final bool isNew; // Para 'Productos nuevos' del Home 
  final List<String> variants; // Para 'Disponibilidad y variantes' del Producto Individual 

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.stock,
    // Atributos adicionales
    this.rating = 0.0,
    this.isFeatured = false,
    this.isNew = false,
    this.variants = const [],
  });

  // Método factory para crear un Product desde un mapa (útil para datos mock o API)
  factory Product.fromMap(Map<String, dynamic> data) {
    return Product(
      id: data['id'] as String,
      name: data['name'] as String,
      price: data['price'] as double,
      description: data['description'] as String,
      imageUrl: data['imageUrl'] as String,
      category: data['category'] as String,
      stock: data['stock'] as int,
      // Manejo de campos opcionales/adicionales
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      isFeatured: data['isFeatured'] as bool? ?? false,
      isNew: data['isNew'] as bool? ?? false,
      variants: List<String>.from(data['variants'] ?? []),
    );
  }

  // Método para convertir el objeto Product a un mapa (útil para guardarlo o enviarlo)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'imageUrl': imageUrl,
      'category': category,
      'stock': stock,
      'rating': rating,
      'isFeatured': isFeatured,
      'isNew': isNew,
      'variants': variants,
    };
  }
}