import 'package:flutter/material.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/product_card.dart'; // Reutilizamos ProductCard

class NewProductsCarousel extends StatelessWidget {
  const NewProductsCarousel({super.key});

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
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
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
