// // screens/product_list_screen.dart

// import 'package:flutter/material.dart';
// import '../widgets/widgets_home/home_app_bar.dart';
// import '../widgets/widgets_home/home_bottom_nav.dart';
// import '../widgets/widgets_home/home_categories.dart';
// import '../widgets/products/product_grid.dart';

// class ProductListScreen extends StatelessWidget {
//   final String filterType;
//   final String filterValue;

//   const ProductListScreen({
//     super.key,
//     required this.filterType,
//     required this.filterValue,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: const HomeAppBar(userName: "Invitado"),
//       bottomNavigationBar: const HomeBottomNav(),
//       body: Column(
//         children: [
//           const HomeCategories(),
//           Expanded(
//             child: ProductGrid(
//               filterType: filterType,
//               filterValue: filterValue,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// screens/product_list_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/widgets_home/home_app_bar.dart';
import '../widgets/widgets_home/home_bottom_nav.dart';
import '../widgets/widgets_home/home_categories.dart';

class ProductListScreen extends StatelessWidget {
  final String filterType;
  final String filterValue;

  const ProductListScreen({
    super.key,
    required this.filterType,
    required this.filterValue,
  });

  Future<List<dynamic>> _loadProducts() async {
    final jsonString = await rootBundle.loadString('assets/data/products.json');
    return json.decode(jsonString) as List<dynamic>;
  }

  // =======================================================
  // 🎯 MÉTODO DE FILTRADO CORREGIDO Y UNIFICADO
  // =======================================================
  List<Map<String, dynamic>> _filterProducts(List<dynamic> products) {
    // Convertimos el valor del filtro a minúsculas y eliminamos espacios
    final cleanFilterValue = filterValue.toLowerCase().trim();

    // Definimos los plurales/singulares aceptados para cada categoría.
    // Esto asegura flexibilidad en la base de datos (Ej: 'Freno' vs 'Frenos')
    // Nota: Esto asume que todas las categorías usan el campo "tipoProducto" para filtrar.
    final acceptedValues = {
      'repuestos': ['repuesto', 'repuestos'],
      'frenos': ['freno', 'frenos'],
      'transmision': ['transmisión', 'transmision'],
      'electrico': ['eléctrico', 'electrico', 'eléctricos', 'electricos'],
      'lubricante': ['lubricante', 'lubricantes'],
      'accesorio': ['accesorio', 'accesorios'],
    };

    // Obtenemos la lista de valores aceptados para el filtro actual.
    // Si el valor recibido es "Frenos", buscará ['freno', 'frenos'].
    final targetValues = acceptedValues[cleanFilterValue] ?? [cleanFilterValue];

    return products
        .where((p) {
          if (p is! Map<String, dynamic>) return false;

          // Obtenemos el valor del tipo de producto del JSON, limpio y en minúsculas
          final tipoProductoJSON = (p["tipoProducto"] ?? "")
              .toString()
              .toLowerCase()
              .trim();

          // La condición es simple: el tipoProducto del JSON debe estar en la lista
          // de valores aceptados para el filtro actual.
          return targetValues.contains(tipoProductoJSON);
        })
        .map((p) => p as Map<String, dynamic>)
        .toList();
  }
  // =======================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const HomeAppBar(userName: "Invitado"),
      bottomNavigationBar: const HomeBottomNav(),
      body: Column(
        children: [
          const HomeCategories(),
          Expanded(
            child: FutureBuilder(
              future: _loadProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text("Error al cargar productos: ${snapshot.error}"),
                  );
                }

                if (!snapshot.hasData || snapshot.data == null) {
                  return const Center(
                    child: Text("No se pudo cargar la lista de productos."),
                  );
                }

                final filtered = _filterProducts(snapshot.data!);

                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      "No hay productos para el filtro: ${filterValue}",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.62, // 🔧 Cambiado de 0.75 a 0.62
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    return _ProductCard(product: filtered[i]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatefulWidget {
  final Map product;

  const _ProductCard({required this.product});

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  int _quantity = 1;
  bool _isAddingToCart = false;

  Future<void> _addToCart() async {
    setState(() {
      _isAddingToCart = true;
    });

    // Simular proceso de añadir al carrito
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '✅ Agregado "${widget.product["nombre"] ?? "Producto"}" (x$_quantity) al carrito.',
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    setState(() {
      _isAddingToCart = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.product["image"];
    final nombre = widget.product["nombre"] ?? "Producto sin nombre";
    final descripcion =
        widget.product["descripcion"] ?? "Sin descripción disponible.";
    final precio = widget.product["precioVenta"] ?? '0';
    final hasDiscount =
        widget.product["descuento"] != null &&
        (widget.product["descuento"] as num) > 0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Imagen del producto con badge de descuento
            Stack(
              children: [
                Container(
                  height: 110, // 🔧 Reducido de 120 a 110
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
                    child: image != null && image.toString().isNotEmpty
                        ? Image.network(
                            image,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (_, __, ___) =>
                                _buildPlaceholderImage(),
                          )
                        : _buildPlaceholderImage(),
                  ),
                ),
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
                        '-${widget.product["descuento"]}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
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
            ),

            // Contenido de la tarjeta
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10), // 🔧 Reducido de 12 a 10
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Nombre y descripción
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13, // 🔧 Reducido de 14 a 13
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2), // 🔧 Reducido de 4 a 2
                        Text(
                          descripcion,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10, // 🔧 Reducido de 11 a 10
                            color: Colors.grey[600],
                            height: 1.2, // 🔧 Reducido de 1.3 a 1.2
                          ),
                        ),
                      ],
                    ),

                    // Precio
                    Text(
                      "\$$precio",
                      style: const TextStyle(
                        fontSize: 15, // 🔧 Reducido de 16 a 15
                        color: Colors.deepOrange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    // Controles de cantidad y botón
                    Column(
                      children: [
                        // Selector de cantidad
                        Container(
                          height: 32, // 🔧 Altura fija
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, size: 16),
                                onPressed: _quantity > 1
                                    ? () => setState(() => _quantity--)
                                    : null,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                              ),
                              Text(
                                '$_quantity',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add, size: 16),
                                onPressed: () => setState(() => _quantity++),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 6), // 🔧 Reducido de 8 a 6
                        // Botón añadir al carrito
                        SizedBox(
                          height: 32, // 🔧 Reducido de 36 a 32
                          child: ElevatedButton(
                            onPressed: _isAddingToCart ? null : _addToCart,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrange,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: _isAddingToCart
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.shopping_cart, size: 13),
                                      SizedBox(width: 4),
                                      Text(
                                        'Añadir',
                                        style: TextStyle(
                                          fontSize:
                                              11, // 🔧 Reducido de 12 a 11
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.image_not_supported, size: 32, color: Colors.grey),
      ),
    );
  }
}
