import 'package:flutter/material.dart';

class BrandsCarousel extends StatelessWidget {
  const BrandsCarousel({super.key});

  static const List<Map<String, dynamic>> brands = [
    {'name': 'nmax-155', 'color': Color(0xFF0033A0)},
    {'name': 'discovery', 'color': Color(0xFFCC0000)},
    {'name': 'ax4-110', 'color': Color(0xFF004B87)},
    {'name': 'nkd-125', 'color': Color(0xFF6BBE45)},
    {'name': 'xtz-150', 'color': Color(0xFFFF6600)},
    {'name': 'tvs-apache', 'color': Color(0xFF0066B1)},
    {'name': 'eco-deluxe', 'color': Color(0xFFCC0000)},
    {'name': 'boxer-ct-100', 'color': Color(0xFF1E3A8A)},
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
            onTap: () => debugPrint('Seleccionaste: ${brand['name']}'),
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
    final String assetPath = 'assets/brands/${name.toLowerCase()}.png';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: AspectRatio(
          aspectRatio: 1,
          child: ClipOval(
            child: Image.asset(
              assetPath,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    name.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
