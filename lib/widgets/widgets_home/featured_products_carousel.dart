import 'package:flutter/material.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/product_card.dart'; // Importamos el nuevo widget

class FeaturedProductsCarousel extends StatelessWidget {
  const FeaturedProductsCarousel({super.key});

  // Datos para la sección de Productos Destacados (Mantenidos aquí)
  final List<Map<String, dynamic>> featuredProducts = const [
    {
      'title': 'Kit de Freno',
      'price': '\$45.900',
      'image': 'assets/freno.jpg',
      'isOffer': true,
    },
    {
      'title': 'Cadena RK',
      'price': '\$89.900',
      'image': 'assets/cadena.jpg',
      'isOffer': false,
    },
    {
      'title': 'Aceite Motul',
      'price': '\$32.500',
      'image': 'assets/aceite.jpg',
      'isOffer': true,
    },
    {
      'title': 'Filtro Aire',
      'price': '\$18.700',
      'image': 'assets/filtro.jpg',
      'isOffer': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260.0,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: featuredProducts.length,
        itemBuilder: (context, index) {
          final product = featuredProducts[index];

          return Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: SizedBox(
              width: 160.0,
              // ⭐️ Usamos el nuevo ProductCard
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