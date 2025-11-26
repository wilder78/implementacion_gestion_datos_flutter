// screens/product_list_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// IMPORTA TU BARRA SUPERIOR
import '../widgets/widgets_home/home_app_bar.dart';

// IMPORTA TU BARRA INFERIOR
import '../widgets/widgets_home/home_bottom_nav.dart';

class ProductListScreen extends StatelessWidget {
  final String filterType; // Ej: "marca", "modeloMoto"
  final String filterValue; // Ej: "AKT", "Frenos"

  const ProductListScreen({
    super.key,
    required this.filterType,
    required this.filterValue,
  });

  // ----------------------------------------------------
  // Cargar JSON desde assets
  // ----------------------------------------------------
  Future<List<dynamic>> _loadProducts() async {
    final jsonString = await rootBundle.loadString('assets/data/products.json');
    return json.decode(jsonString) as List<dynamic>;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🔥 BARRA SUPERIOR
      appBar: const HomeAppBar(userName: "Invitado"),

      // 🔥 BARRA INFERIOR
      bottomNavigationBar: const HomeBottomNav(),

      body: FutureBuilder(
        future: _loadProducts(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final List products = snapshot.data!;

          // ----------------------------------------------------
          // FILTRAR SOLO PRODUCTOS tipo "Repuesto"
          // ----------------------------------------------------
          final filtered = products.where((p) {
            final tipo = (p["tipoProducto"] ?? "").toString().toLowerCase();

            // Mostrar TODOS los repuestos si filterValue == "Repuestos"
            if (filterValue.toLowerCase() == "repuestos") {
              return tipo == "repuesto";
            }

            // Si el campo no existe → descartar
            if (!p.containsKey(filterType)) return false;

            final valorCampo = (p[filterType] ?? "").toString().toLowerCase();

            return tipo == "repuesto" &&
                valorCampo == filterValue.toLowerCase();
          }).toList();

          if (filtered.isEmpty) {
            return const Center(
              child: Text(
                "No hay productos para este filtro",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          // ----------------------------------------------------
          // GRID DE PRODUCTOS
          // ----------------------------------------------------
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.72,
            ),
            itemCount: filtered.length,
            itemBuilder: (context, i) {
              return _ProductCard(product: filtered[i] as Map);
            },
          );
        },
      ),
    );
  }
}

// ==========================================================
// 📌 TARJETA DE PRODUCTO
// ==========================================================

class _ProductCard extends StatelessWidget {
  final Map product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final image = product["image"];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
            offset: Offset(1, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: image != null && image.toString().isNotEmpty
                ? Image.network(
                    image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.broken_image, size: 60),
                  )
                : const Icon(Icons.image_not_supported, size: 60),
          ),

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              product["nombre"] ?? "Producto sin nombre",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              "\$${product["precioVenta"] ?? '0'}",
              style: const TextStyle(
                fontSize: 14,
                color: Colors.deepOrange,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

