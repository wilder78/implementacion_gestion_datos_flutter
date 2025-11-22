import 'package:flutter/material.dart';

// Implementamos PreferredSizeWidget para que este Widget pueda actuar
// como un AppBar dentro del Scaffold.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        children: [
          // Logo mejorado con contenedor circular
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/logoMms.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MSG Repuestos',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Todo para tu moto',
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
      backgroundColor: Colors.orange[700],
      elevation: 2,
      actions: [
        // Botón de notificaciones
        IconButton(
          // Aseguramos que los widgets internos sean const
          icon: const Badge(child: Icon(Icons.notifications_outlined)), 
          onPressed: () {},
        ),
        // Botón de perfil
        IconButton(icon: const Icon(Icons.person_outline), onPressed: () {}),
        // Botón del carrito con badge
        IconButton(
          icon: const Badge(
            label: Text('3'),
            child: Icon(Icons.shopping_cart_outlined),
          ),
          onPressed: () {},
        ),
      ],
    );
  }

  // Definimos la altura estándar para que Scaffold lo posicione correctamente
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}