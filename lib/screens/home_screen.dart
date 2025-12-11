// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/home_app_bar.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/home_search_bar.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/home_promo_banner.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/home_categories.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/featured_products_carousel.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/new_products_carousel.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/brands_carousel.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/home_bottom_nav.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/section_header.dart';
import 'package:implementacion_gestion_datos_flutter/screens/product_list_screen.dart';

class HomeScreen extends StatelessWidget {
  final String userName;

  const HomeScreen({
    super.key,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: HomeAppBar(userName: userName),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeSearchBar(),
            HomePromoBanner(),
            const SizedBox(height: 24),

            HomeCategories(),
            const SizedBox(height: 24),

            // 🔹 Productos Destacados
            SectionHeader(title: 'Productos Destacados'),
            FeaturedProductsCarousel(),
            const SizedBox(height: 24),

            // 🔹 Marcas Destacadas
            SectionHeader(title: 'Marcas Destacadas'),
            BrandsCarousel(),
            const SizedBox(height: 24),

            // 🔹 Productos Nuevos con botón "Ver todos"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Productos Nuevos',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ProductListScreen(
                            filterType: 'estado',
                            filterValue: 'Nuevo',
                          ),
                        ),
                      );
                    },
                    child: Text(
                      'Ver todos',
                      style: TextStyle(color: Colors.orange[700]),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const NewProductsCarousel(),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: const HomeBottomNav(),
    );
  }
}



// // lib/screens/cart_screen.dart

// import 'package:flutter/material.dart';
// import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/home_app_bar.dart';
// import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/home_search_bar.dart';
// import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/home_promo_banner.dart';
// import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/home_categories.dart';
// import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/featured_products_carousel.dart';
// import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/new_products_carousel.dart';
// import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/brands_carousel.dart';
// import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/home_bottom_nav.dart';
// import 'package:implementacion_gestion_datos_flutter/widgets/widgets_home/section_header.dart';

// class HomeScreen extends StatelessWidget {
//   final String userName;

//   const HomeScreen({
//     super.key,
//     required this.userName,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[50],

//       appBar: HomeAppBar(userName: userName),

//       body: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
            
//             HomeSearchBar(),
//             HomePromoBanner(),
//             const SizedBox(height: 24),

//             HomeCategories(),
//             const SizedBox(height: 24),

//             const SectionHeader(title: 'Productos Destacados'),
//             FeaturedProductsCarousel(),
//             const SizedBox(height: 24),

//             const SectionHeader(title: 'Marcas Destacadas'),
//             BrandsCarousel(),
//             const SizedBox(height: 24),

//             const SectionHeader(title: 'Productos Nuevos'),
//             NewProductsCarousel(),
//             const SizedBox(height: 24),
//           ],
//         ),
//       ),

//       bottomNavigationBar: const HomeBottomNav(),
//     );
//   }
// }
