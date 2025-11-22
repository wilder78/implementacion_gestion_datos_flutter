// ===============================================
// OPCIÓN 2: Crea el archivo widgets/brands_carousel.dart
// ===============================================

import 'package:flutter/material.dart';

class BrandsCarousel extends StatelessWidget {
  const BrandsCarousel({super.key});

  // Lista de marcas (puedes agregar más o cargar desde API)
  static const List<Map<String, dynamic>> brands = [
    {'name': 'YAMAHA', 'color': Color(0xFF0033A0)},
    {'name': 'HONDA', 'color': Color(0xFFCC0000)},
    {'name': 'SUZUKI', 'color': Color(0xFF004B87)},
    {'name': 'KAWASAKI', 'color': Color(0xFF6BBE45)},
    {'name': 'KTM', 'color': Color(0xFFFF6600)},
    {'name': 'BMW', 'color': Color(0xFF0066B1)},
    {'name': 'DUCATI', 'color': Color(0xFFCC0000)},
    {'name': 'BAJAJ', 'color': Color(0xFF1E3A8A)},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: brands.length,
        itemBuilder: (context, index) {
          final brand = brands[index];
          return _buildBrandCard(
            name: brand['name'],
            color: brand['color'],
            onTap: () {
              debugPrint('Seleccionaste: ${brand['name']}');
            },
          );
        },
      ),
    );
  }

  Widget _buildBrandCard({
    required String name,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.9),
              color.withOpacity(0.7),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icono placeholder (reemplaza con Image.asset para logos reales)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.two_wheeler,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 11,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// ===============================================
// OPCIÓN AVANZADA: Con logos de imagen reales
// ===============================================

// Reemplaza el Icon por:
// Image.asset(
//   'assets/brands/${name.toLowerCase()}.png',
//   width: 40,
//   height: 40,
//   color: Colors.white,
// ),

// Y agrega las imágenes en tu carpeta assets/brands/