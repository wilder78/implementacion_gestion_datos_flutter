import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../screens/login_screen.dart';
import '../../screens/cart_screen.dart'; // ← AGREGAR ESTA IMPORTACIÓN

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String userName;

  const HomeAppBar({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Escucha en tiempo real del carrito
    final cart = Provider.of<CartProvider>(context);

    return AppBar(
      backgroundColor: Colors.orange[700],
      elevation: 2,

      title: Row(
        children: [
          // Logo circular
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

          // Título + nombre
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
        // Notificaciones
        IconButton(
          icon: const Badge(child: Icon(Icons.notifications_outlined)),
          onPressed: () {},
        ),

        // Logout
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
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            }
          },
        ),

        // Carrito con contador REAL
        IconButton(
          icon: Badge(
            label: Text('${cart.totalItems}'), // ← contador dinámico
            child: const Icon(Icons.shopping_cart_outlined),
          ),
          onPressed: () {
            // ← NAVEGAR A PANTALLA DEL CARRITO
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CartScreen()),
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
// import '../../screens/login_screen.dart';

// class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
//   final String userName;

//   const HomeAppBar({
//     super.key,
//     required this.userName,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);

//     return AppBar(
//       title: Row(
//         children: [
//           // Logo dentro de un contenedor circular con sombreado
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

//           // Título + nombre del usuario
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
//       backgroundColor: Colors.orange[700],
//       elevation: 2,

//       actions: [
//         // Notificaciones
//         IconButton(
//           icon: const Badge(child: Icon(Icons.notifications_outlined)),
//           onPressed: () {},
//         ),

//         // CAMBIO: Ícono de logout con funcionalidad
//         IconButton(
//           icon: const Icon(Icons.logout_outlined),
//           tooltip: 'Cerrar Sesión',
//           onPressed: () async {
//             // Mostrar diálogo de confirmación
//             final shouldLogout = await showDialog<bool>(
//               context: context,
//               builder: (context) => AlertDialog(
//                 title: const Text('Cerrar Sesión'),
//                 content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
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

//             // Si confirmó, hacer logout y navegar
//             if (shouldLogout == true && context.mounted) {
//               authProvider.logout();
              
//               if (context.mounted) {
//                 Navigator.of(context).pushAndRemoveUntil(
//                   MaterialPageRoute(builder: (context) => const LoginScreen()),
//                   (route) => false,
//                 );
//               }
//             }
//           },
//         ),

//         // Carrito
//         IconButton(
//           icon: const Badge(
//             label: Text('3'),
//             child: Icon(Icons.shopping_cart_outlined),
//           ),
//           onPressed: () {},
//         ),
//       ],
//     );
//   }

//   @override
//   Size get preferredSize => const Size.fromHeight(kToolbarHeight);
// }


// import 'package:flutter/material.dart';

// class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
//   final String userName;

//   const HomeAppBar({
//     super.key,
//     required this.userName,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       title: Row(
//         children: [
//           // Logo dentro de un contenedor circular con sombreado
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

//           // Título + nombre del usuario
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
//       backgroundColor: Colors.orange[700],
//       elevation: 2,

//       actions: [
//         // Notificaciones
//         IconButton(
//           icon: const Badge(child: Icon(Icons.notifications_outlined)),
//           onPressed: () {},
//         ),

//         // Ícono de perfil → aquí luego puedes poner logout o perfil
//         IconButton(
//           icon: const Icon(Icons.person_outline),
//           onPressed: () {},
//         ),

//         // Carrito
//         IconButton(
//           icon: const Badge(
//             label: Text('3'),
//             child: Icon(Icons.shopping_cart_outlined),
//           ),
//           onPressed: () {},
//         ),
//       ],
//     );
//   }

//   @override
//   Size get preferredSize => const Size.fromHeight(kToolbarHeight);
// }
