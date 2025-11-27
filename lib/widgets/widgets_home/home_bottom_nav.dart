import 'package:flutter/material.dart';

// RUTAS
import '../../screens/product_list_screen.dart';
import '../../screens/home_screen.dart';

// MODELO DEL ÍTEM
class CategoryLinkItem {
  final String title;
  final String filterType;
  final String filterValue;
  final IconData icon;

  CategoryLinkItem({
    required this.title,
    required this.filterType,
    required this.filterValue,
    required this.icon,
  });
}

class HomeBottomNav extends StatefulWidget {
  const HomeBottomNav({super.key});

  @override
  State<HomeBottomNav> createState() => _HomeBottomNavState();
}

class _HomeBottomNavState extends State<HomeBottomNav> {
  int _currentIndex = 0;

  final List<CategoryLinkItem> _categoriesLinks = [
    CategoryLinkItem(
      title: 'Repuestos',
      filterType: 'tipoProducto',
      filterValue: 'repuesto',
      icon: Icons.store,
    ),
    CategoryLinkItem(
      title: 'Frenos',
      filterType: 'modeloMoto',
      filterValue: 'Frenos',
      icon: Icons.disc_full,
    ),
    CategoryLinkItem(
      title: 'Transmisión',
      filterType: 'modeloMoto',
      filterValue: 'Transmisión',
      icon: Icons.settings,
    ),
    CategoryLinkItem(
      title: 'Eléctrico',
      filterType: 'modeloMoto',
      filterValue: 'Eléctrico',
      icon: Icons.electric_bolt,
    ),
    CategoryLinkItem(
      title: 'Lubricantes',
      filterType: 'modeloMoto',
      filterValue: 'Lubricantes',
      icon: Icons.oil_barrel,
    ),
    CategoryLinkItem(
      title: 'Accesorios',
      filterType: 'modeloMoto',
      filterValue: 'Accesorios',
      icon: Icons.directions_bike,
    ),
  ];

  void _showCategoryMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).canvasColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Explorar por Categoría',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[700],
                  ),
                ),
              ),
              ..._categoriesLinks.map((category) {
                return ListTile(
                  leading: Icon(category.icon, color: Colors.orange[700]),
                  title: Text(category.title),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductListScreen(
                          filterType: category.filterType,
                          filterValue: category.filterValue,
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: _currentIndex,   // 🔥 NECESARIO
      selectedItemColor: Colors.orange[700],
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed, // 🔥 IMPORTANTE

      onTap: (index) {
        // INICIO
        if (index == 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const HomeScreen(userName: "Invitado"),
            ),
          );
        }
        // CATEGORÍAS
        else if (index == 1) {
          _showCategoryMenu(context);
        }

        // Cambio visual
        setState(() {
          _currentIndex = index;
        });
      },

      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        BottomNavigationBarItem(icon: Icon(Icons.category), label: 'Categorías'),
        BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Favoritos'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Perfil'),
      ],
    );
  }
}
