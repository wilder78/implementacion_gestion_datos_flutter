// widgets/widgets_product_list/product_image.dart

import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  final Map<String, dynamic> product;
  final bool hasDiscount;

  const ProductImage({
    super.key,
    required this.product,
    required this.hasDiscount,
  });

  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.image_not_supported, size: 32, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imagenBase = product["imagen"] as String?;
    final imageFileName = imagenBase != null && imagenBase.isNotEmpty
        ? (imagenBase.contains('.') ? imagenBase : '$imagenBase.png')
        : null;

    return Stack(
      children: [
        // Imagen principal
        Container(
          height: 100,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16),
            ),
            color: Colors.grey[100],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16),
            ),
            child: imageFileName != null && imageFileName.isNotEmpty
                ? Image.asset(
                    'assets/images/spare-parts/$imageFileName',
                    fit: BoxFit.contain,
                    width: double.infinity,
                    errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                  )
                : _buildPlaceholderImage(),
          ),
        ),
        
        // Badge de descuento (esquina superior izquierda)
        if (hasDiscount)
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '-${product["descuento"]}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        
        // Ícono de favorito (esquina superior derecha)
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border,
              size: 16,
              color: Colors.grey,
            ),
          ),
        ),
      ],
    );
  }
}