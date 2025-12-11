import 'package:flutter/material.dart';
import 'package:implementacion_gestion_datos_flutter/services/product_service.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/product_card.dart';

class NewProductsCarousel extends StatelessWidget {
  const NewProductsCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final productService = ProductService();

    return SizedBox(
      height: 240.0, // Altura reducida para el estilo compacto
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: productService.fetchNewProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay productos nuevos'));
          }

          final newProducts = snapshot.data!.take(6).toList();

          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: newProducts.length,
            itemBuilder: (context, index) {
              final product = newProducts[index];

              final nombre = product['nombreProducto'] ?? 'Sin nombre';
              final precio = product['precioVenta'] ?? '0.00';
              final imagen = product['imagen']?.toString() ?? '';
              final estado = product['estado']?.toString().toLowerCase() ?? '';
              final rating = 4.5; // Calificación fija como en la imagen

              return Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: SizedBox(
                  width: 140.0, // Ancho fijo para mantener consistencia
                  child: ProductCard(
                    title: nombre,
                    price: '\$$precio',
                    image: imagen,
                    isOffer: estado == 'promocion',
                    rating: rating,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/product_card.dart'; // Reutilizamos ProductCard

// class NewProductsCarousel extends StatelessWidget {
//   const NewProductsCarousel({super.key});

//   final List<Map<String, dynamic>> newProducts = const [
//     {
//       'title': 'Bujía Iridium',
//       'price': '\$12.500',
//       'image': 'assets/bujia.jpg',
//       'isOffer': false,
//     },
//     {
//       'title': 'Pastillas de Freno',
//       'price': '\$25.990',
//       'image': 'assets/pastillas.jpg',
//       'isOffer': true,
//     },
//     {
//       'title': 'Guantes Moto',
//       'price': '\$65.000',
//       'image': 'assets/guantes.jpg',
//       'isOffer': false,
//     },
//     {
//       'title': 'Casco Integral',
//       'price': '\$190.000',
//       'image': 'assets/casco.jpg',
//       'isOffer': true,
//     },
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 260.0,
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         padding: const EdgeInsets.symmetric(horizontal: 16.0),
//         itemCount: newProducts.length,
//         itemBuilder: (context, index) {
//           final product = newProducts[index];

//           return Padding(
//             padding: const EdgeInsets.only(right: 16.0),
//             child: SizedBox(
//               width: 160.0,
//               child: ProductCard(
//                 title: product['title'],
//                 price: product['price'],
//                 image: product['image'],
//                 isOffer: product['isOffer'],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
