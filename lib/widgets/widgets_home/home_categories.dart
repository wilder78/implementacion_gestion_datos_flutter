import 'package:flutter/material.dart';
// 1. Importar la pantalla de destino (ajusta la ruta según tu estructura)
import '../../../screens/product_list_screen.dart'; 

/// Modelo de datos para una Categoría
class CategoryModel {
  final String title;
  final IconData icon;
  final Color color;

  const CategoryModel({
    required this.title,
    required this.icon,
    required this.color,
  });
}

class HomeCategories extends StatelessWidget {
  const HomeCategories({super.key});

  // Lista de datos mock para las categorías
  static const List<CategoryModel> _categories = [
    CategoryModel(
      title: 'Repuestos',
      icon: Icons.engineering,
      color: Colors.blue,
    ),
    CategoryModel(title: 'Frenos', icon: Icons.disc_full, color: Colors.red),
    CategoryModel(
      title: 'Transmisión',
      icon: Icons.settings,
      color: Colors.green,
    ),
    CategoryModel(
      title: 'Eléctrico',
      icon: Icons.electric_bolt,
      color: Colors.amber,
    ),
    CategoryModel(
      title: 'Lubricantes',
      icon: Icons.oil_barrel,
      color: Color(0xFF0D47A1), // Colors.blue[900]
    ),
    CategoryModel(
      title: 'Accesorios',
      icon: Icons.directions_bike,
      color: Colors.purple,
    ),
  ];

  // Lógica del header (reemplazando _buildSectionHeader)
  Widget _buildSectionHeader(String title, {VoidCallback? onPressed}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          TextButton(
            onPressed: onPressed,
            child: Text(
              'Ver todos',
              style: TextStyle(color: Colors.orange[700]),
            ),
          ),
        ],
      ),
    );
  }

  // 2. Modificación: Recibe el Context para la navegación
  Widget _buildCategoryItem(BuildContext context, CategoryModel category) { 
    return GestureDetector(
      onTap: () {
        // Lógica de navegación: Navegar al ProductListScreen con el filtro de categoría
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (ctx) => ProductListScreen(
              filterType: 'category', 
              filterValue: category.title, // El nombre de la categoría es el valor del filtro
            ),
          ),
        );
      },
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: category.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: category.color.withOpacity(0.3)),
              ),
              child: Icon(category.icon, color: category.color, size: 30),
            ),
            const SizedBox(height: 8),
            Text(
              category.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Categorías', onPressed: () {
          // Si el usuario presiona "Ver todos", lo enviamos a una lista con todas las categorías
          // o a una lista de productos sin filtro inicial (si es el comportamiento deseado)
          // Navigator.of(context).push(
          //   MaterialPageRoute(
          //     builder: (ctx) => const ProductListScreen(
          //       filterType: 'all', 
          //       filterValue: 'Productos',
          //     ),
          //   ),
          // );
        }),
        const SizedBox(height: 16), // Espacio entre el header y la lista
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              // 3. Modificación: Pasamos el 'context' a _buildCategoryItem
              return _buildCategoryItem(context, _categories[index]); 
            },
          ),
        ),
      ],
    );
  }
}

// import 'package:flutter/material.dart';

// /// Modelo de datos para una Categoría
// class CategoryModel {
//   final String title;
//   final IconData icon;
//   final Color color;

//   const CategoryModel({
//     required this.title,
//     required this.icon,
//     required this.color,
//   });
// }

// class HomeCategories extends StatelessWidget {
//   const HomeCategories({super.key});

//   // Lista de datos mock para las categorías
//   static const List<CategoryModel> _categories = [
//     CategoryModel(
//       title: 'Repuestos',
//       icon: Icons.engineering,
//       color: Colors.blue,
//     ),
//     CategoryModel(title: 'Frenos', icon: Icons.disc_full, color: Colors.red),
//     CategoryModel(
//       title: 'Transmisión',
//       icon: Icons.settings,
//       color: Colors.green,
//     ),
//     CategoryModel(
//       title: 'Eléctrico',
//       icon: Icons.electric_bolt,
//       color: Colors.amber,
//     ),
//     CategoryModel(
//       title: 'Lubricantes',
//       icon: Icons.oil_barrel,
//       color: Color(0xFF0D47A1), // Colors.blue[900]
//     ),
//     CategoryModel(
//       title: 'Accesorios',
//       icon: Icons.directions_bike,
//       color: Colors.purple,
//     ),
//   ];

//   // Lógica del header (reemplazando _buildSectionHeader)
//   Widget _buildSectionHeader(String title, {VoidCallback? onPressed}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             title,
//             style: TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Colors.grey[800],
//             ),
//           ),
//           TextButton(
//             onPressed: onPressed,
//             child: Text(
//               'Ver todos',
//               style: TextStyle(color: Colors.orange[700]),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Lógica del ítem individual (reemplazando _buildCategoryItem)
//   Widget _buildCategoryItem(CategoryModel category) {
//     return Container(
//       width: 80,
//       margin: const EdgeInsets.only(right: 12),
//       child: Column(
//         children: [
//           Container(
//             width: 70,
//             height: 70,
//             decoration: BoxDecoration(
//               color: category.color.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(16),
//               border: Border.all(color: category.color.withOpacity(0.3)),
//             ),
//             child: Icon(category.icon, color: category.color, size: 30),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             category.title,
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//               color: Colors.grey[700],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildSectionHeader('Categorías', onPressed: () {
//           // Aquí iría la lógica de navegación a la vista de todas las categorías
//         }),
//         const SizedBox(height: 16), // Espacio entre el header y la lista
//         SizedBox(
//           height: 120,
//           child: ListView.builder(
//             scrollDirection: Axis.horizontal,
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             itemCount: _categories.length,
//             itemBuilder: (context, index) {
//               return _buildCategoryItem(_categories[index]);
//             },
//           ),
//         ),
//       ],
//     );
//   }
// }