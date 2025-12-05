import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../screens/login_screen.dart';
import '../../screens/cart_screen.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String userName;

  const HomeAppBar({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final cart = Provider.of<CartProvider>(context);

    return AppBar(
      backgroundColor: Colors.orange[700],
      elevation: 2,
      title: Row(
        children: [
          // LOGO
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

          // TITULO + NOMBRE
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'MSG Repuestos',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Hola, $userName',
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
        ],
      ),

      actions: [
        // NOTIFICACIONES
        IconButton(
          icon: const Badge(child: Icon(Icons.notifications_outlined)),
          onPressed: () {},
        ),

        // LOGOUT
        IconButton(
          icon: const Icon(Icons.logout_outlined),
          tooltip: 'Cerrar Sesión',
          onPressed: () async {
            final shouldLogout = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Cerrar Sesión'),
                content: const Text(
                  '¿Estás seguro de que quieres cerrar sesión?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancelar'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text('Cerrar Sesión'),
                  ),
                ],
              ),
            );

            if (shouldLogout == true && context.mounted) {
              authProvider.logout();

              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => LoginScreen(),
                ), // <-- SIN const
                (route) => false,
              );
            }
          },
        ),

        // CARRITO
        IconButton(
          icon: Badge(
            label: Text('${cart.totalItems}'),
            child: const Icon(Icons.shopping_cart_outlined),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CartScreen(), // <-- SIN const
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}


// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import '../../providers/auth_provider.dart';
// import '../../providers/cart_provider.dart';
// import '../../screens/login_screen.dart';
// import '../../screens/cart_screen.dart';

// class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
//   final String userName;

//   const HomeAppBar({super.key, required this.userName});

//   @override
//   Widget build(BuildContext context) {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     final cart = Provider.of<CartProvider>(context);

//     return AppBar(
//       backgroundColor: Colors.orange[700],
//       elevation: 2,
//       title: Row(
//         children: [
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(20),
//               boxShadow: const [
//                 BoxShadow(
//                   color: Colors.black12,
//                   blurRadius: 4,
//                   offset: Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(20),
//               child: Image.asset(
//                 'assets/images/logoMms.png',
//                 fit: BoxFit.cover,
//               ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 'MSG Repuestos',
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               Text(
//                 'Hola, $userName',
//                 style: const TextStyle(fontSize: 12, color: Colors.white70),
//               ),
//             ],
//           ),
//         ],
//       ),
//       actions: [
//         IconButton(
//           icon: const Badge(child: Icon(Icons.notifications_outlined)),
//           onPressed: () {},
//         ),
//         IconButton(
//           icon: const Icon(Icons.logout_outlined),
//           tooltip: 'Cerrar Sesión',
//           onPressed: () async {
//             final shouldLogout = await showDialog<bool>(
//               context: context,
//               builder: (context) => AlertDialog(
//                 title: const Text('Cerrar Sesión'),
//                 content: const Text(
//                   '¿Estás seguro de que quieres cerrar sesión?',
//                 ),
//                 actions: [
//                   TextButton(
//                     onPressed: () => Navigator.pop(context, false),
//                     child: const Text('Cancelar'),
//                   ),
//                   ElevatedButton(
//                     onPressed: () => Navigator.pop(context, true),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.red,
//                     ),
//                     child: const Text('Cerrar Sesión'),
//                   ),
//                 ],
//               ),
//             );

//             if (shouldLogout == true && context.mounted) {
//               authProvider.logout();
//               Navigator.of(context).pushAndRemoveUntil(
//                 MaterialPageRoute(builder: (_) => const LoginScreen()),
//                 (route) => false,
//               );
//             }
//           },
//         ),
//         IconButton(
//           icon: Badge(
//             label: Text('${cart.totalItems}'),
//             child: const Icon(Icons.shopping_cart_outlined),
//           ),
//           onPressed: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(builder: (context) => const CartScreen()),
//             );
//           },
//         ),
//       ],
//     );
//   }

//   @override
//   Size get preferredSize => const Size.fromHeight(kToolbarHeight);
// }

