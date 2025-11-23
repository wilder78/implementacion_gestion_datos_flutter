import 'package:flutter/material.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/product_card.dart'; // Reutilizamos ProductCard

class NewProductsCarousel extends StatelessWidget {
  const NewProductsCarousel({super.key});

  // Datos específicos para la sección de Productos Nuevos
  final List<Map<String, dynamic>> newProducts = const [
    {
      'title': 'Bujía Iridium',
      'price': '\$12.500',
      'image': 'assets/bujia.jpg',
      'isOffer': false,
    },
    {
      'title': 'Pastillas de Freno',
      'price': '\$25.990',
      'image': 'assets/pastillas.jpg',
      'isOffer': true,
    },
    {
      'title': 'Guantes Moto',
      'price': '\$65.000',
      'image': 'assets/guantes.jpg',
      'isOffer': false,
    },
    {
      'title': 'Casco Integral',
      'price': '\$190.000',
      'image': 'assets/casco.jpg',
      'isOffer': true,
    },
    // Añade más productos nuevos aquí si lo deseas
  ];

  @override
  Widget build(BuildContext context) {
    // La estructura del carrusel es la misma
    return SizedBox(
      // Mantenemos la misma altura para la consistencia visual
      height: 260.0,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: newProducts.length,
        itemBuilder: (context, index) {
          final product = newProducts[index];

          return Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: SizedBox(
              width: 160.0,
              // Usamos el ProductCard centralizado
              child: ProductCard(
                title: product['title'],
                price: product['price'],
                image: product['image'],
                isOffer: product['isOffer'],
              ),
            ),
          );
        },
      ),
    );
  }
}
