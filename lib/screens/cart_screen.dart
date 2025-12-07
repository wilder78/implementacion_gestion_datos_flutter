// lib/screens/cart_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../widgets/cart/empty_cart_message.dart';
import '../widgets/cart/cart_summary.dart';
import '../widgets/cart/cart_item_widget.dart';
import '../widgets/cart/cart_app_bar.dart';
import '../widgets/cart/cart_list_header.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  // Los métodos fueron movidos a otros widgets

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const CartAppBar(),
      body: cart.items.isEmpty
          ? const EmptyCartMessage()
          : Column(
              children: [
                // Ya no usamos const aquí
                CartListHeader(),

                // Lista de ítems
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      return CartItemWidget(item: cart.items[index]);
                    },
                  ),
                ),

                // Resumen con botón verde
                const CartSummary(),
              ],
            ),
    );
  }
}

// // lib/screens/cart_screen.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import '../providers/cart_provider.dart';
// import '../widgets/cart/empty_cart_message.dart';
// import '../widgets/cart/cart_summary.dart';
// import '../widgets/cart/cart_item_widget.dart';

// class CartScreen extends StatelessWidget {
//   const CartScreen({super.key});

//   void _confirmClearCart(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Vaciar Carrito"),
//         content: const Text(
//           "¿Estás seguro de que deseas eliminar todos los productos?",
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancelar"),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Provider.of<CartProvider>(context, listen: false).clearCart();
//               Navigator.pop(context);
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//             ),
//             child: const Text(
//               "Vaciar",
//               style: TextStyle(color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _confirmarPedido(BuildContext context, CartProvider cart) async {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => const Center(
//         child: Card(
//           child: Padding(
//             padding: EdgeInsets.all(24),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 CircularProgressIndicator(),
//                 SizedBox(height: 16),
//                 Text('Procesando pedido...'),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );

//     try {
//       await cart.confirmarPedido();

//       // Cerrar loading
//       Navigator.pop(context);

//       // Mostrar éxito
//       showDialog(
//         context: context,
//         builder: (context) => AlertDialog(
//           title: const Row(
//             children: [
//               Icon(Icons.check_circle, color: Colors.green, size: 32),
//               SizedBox(width: 8),
//               Text('¡Pedido confirmado!'),
//             ],
//           ),
//           content: const Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text('Tu pedido ha sido registrado exitosamente.'),
//               SizedBox(height: 8),
//               Text(
//                 'Se generará un PDF con tu pedido.',
//                 style: TextStyle(fontSize: 12, color: Colors.grey),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('Aceptar'),
//             ),
//           ],
//         ),
//       );
//     } catch (e) {
//       Navigator.pop(context);

//       showDialog(
//         context: context,
//         builder: (context) => AlertDialog(
//           title: const Row(
//             children: [
//               Icon(Icons.error, color: Colors.red, size: 32),
//               SizedBox(width: 8),
//               Text('Error'),
//             ],
//           ),
//           content: Text('No se pudo confirmar el pedido:\n\n$e'),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('Cerrar'),
//             ),
//           ],
//         ),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final cart = Provider.of<CartProvider>(context);

//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       appBar: AppBar(
//         title: const Text("🛒 Mi Carrito"),
//         backgroundColor: Colors.orange,
//         foregroundColor: Colors.white,
//         shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
//         ),
//         actions: [
//           if (cart.items.isNotEmpty)
//             IconButton(
//               icon: const Icon(Icons.delete_sweep),
//               onPressed: () => _confirmClearCart(context),
//               tooltip: 'Vaciar carrito',
//             ),
//         ],
//       ),
//       body: cart.items.isEmpty
//           ? const EmptyCartMessage()
//           : Column(
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         "Productos (${cart.totalItems})",
//                         style: const TextStyle(
//                           fontSize: 17,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Chip(
//                         label: Text(
//                           "Total: \$${cart.finalTotal.toStringAsFixed(0)}",
//                           style: const TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                         backgroundColor: Colors.orange,
//                         labelStyle: const TextStyle(color: Colors.white),
//                       ),
//                     ],
//                   ),
//                 ),

//                 // LISTA DE ÍTEMS
//                 Expanded(
//                   child: ListView.builder(
//                     itemCount: cart.items.length,
//                     itemBuilder: (context, index) {
//                       return CartItemWidget(item: cart.items[index]);
//                     },
//                   ),
//                 ),

//                 // RESUMEN CON BOTÓN VERDE
//                 const CartSummary(),
//               ],
//             ),
//     );
//   }
// }
