import 'package:flutter/material.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/home_app_bar.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/home_search_bar.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/home_promo_banner.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/home_categories.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/featured_products_carousel.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/new_products_carousel.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/brands_carousel.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/home_bottom_nav.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/section_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],

      appBar: const HomeAppBar(),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            HomeSearchBar(),
            PromoBanner(),
            SizedBox(height: 24),

            HomeCategories(),
            SizedBox(height: 24),

            SectionHeader(title: 'Productos Destacados'),
            FeaturedProductsCarousel(),
            SizedBox(height: 24),

            SectionHeader(title: 'Marcas Destacadas'),
            BrandsCarousel(),
            SizedBox(height: 24),

            SectionHeader(title: 'Productos Nuevos'),
            NewProductsCarousel(),
            SizedBox(height: 24),
          ],
        ),
      ),

      bottomNavigationBar: const HomeBottomNav(),
    );
  }
}
