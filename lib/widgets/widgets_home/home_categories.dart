import 'package:flutter/material.dart';
import '../../../screens/product_list_screen.dart';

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

  // 🔹 Lista de categorías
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
      color: Color(0xFF0D47A1),
    ),
    CategoryModel(
      title: 'Accesorios',
      icon: Icons.directions_bike,
      color: Colors.purple,
    ),
  ];

  // 🔹 Encabezado con botón "Ver todos"
  Widget _buildSectionHeader(BuildContext context, String title) {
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
            onPressed: () {
              // ✅ Navega a ProductListScreen mostrando todos los productos
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ProductListScreen(
                    filterType: 'all',
                    filterValue: '', // vacío = sin filtro → muestra todo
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
    );
  }

  // 🔹 Item de categoría individual
  Widget _buildCategoryItem(BuildContext context, CategoryModel category) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductListScreen(
              filterType: 'category',
              filterValue: category.title,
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

  // 🔹 Construcción del widget principal
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Categorías'),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              return _buildCategoryItem(context, _categories[index]);
            },
          ),
        ),
      ],
    );
  }
}

// import 'package:flutter/material.dart';
// import '../../../screens/product_list_screen.dart';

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

//   static const List<CategoryModel> _categories = [
//     CategoryModel(title: 'Repuestos', icon: Icons.engineering, color: Colors.blue),
//     CategoryModel(title: 'Frenos', icon: Icons.disc_full, color: Colors.red),
//     CategoryModel(title: 'Transmisión', icon: Icons.settings, color: Colors.green),
//     CategoryModel(title: 'Eléctrico', icon: Icons.electric_bolt, color: Colors.amber),
//     CategoryModel(title: 'Lubricantes', icon: Icons.oil_barrel, color: Color(0xFF0D47A1)),
//     CategoryModel(title: 'Accesorios', icon: Icons.directions_bike, color: Colors.purple),
//   ];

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

//   Widget _buildCategoryItem(BuildContext context, CategoryModel category) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.of(context).push(
//           MaterialPageRoute(
//             builder: (ctx) => ProductListScreen(
//               filterType: 'category',
//               filterValue: category.title,
//             ),
//           ),
//         );
//       },
//       child: Container(
//         width: 80,
//         margin: const EdgeInsets.only(right: 12),
//         child: Column(
//           children: [
//             Container(
//               width: 70,
//               height: 70,
//               decoration: BoxDecoration(
//                 color: category.color.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(16),
//                 border: Border.all(color: category.color.withOpacity(0.3)),
//               ),
//               child: Icon(category.icon, color: category.color, size: 30),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               category.title,
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w500,
//                 color: Colors.grey[700],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildSectionHeader(
//           'Categorías',
//           onPressed: () {
//             Navigator.of(context).push(
//               MaterialPageRoute(
//                 builder: (ctx) => const ProductListScreen(
//                   filterType: 'all',
//                   filterValue: 'Productos',
//                 ),
//               ),
//             );
//           },
//         ),
//         const SizedBox(height: 16),
//         SizedBox(
//           height: 120,
//           child: ListView.builder(
//             scrollDirection: Axis.horizontal,
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             itemCount: _categories.length,
//             itemBuilder: (context, index) {
//               return _buildCategoryItem(context, _categories[index]);
//             },
//           ),
//         ),
//       ],
//     );
//   }
// }
