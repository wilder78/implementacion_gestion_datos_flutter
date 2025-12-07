import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../widgets/cart/empty_cart_message.dart';
import '../widgets/cart/cart_summary.dart';
import '../widgets/cart/cart_item_widget.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  // Método para confirmar y vaciar el carrito
  void _confirmClearCart(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Vaciar Carrito"),
        content: const Text(
          "¿Estás seguro de que deseas eliminar todos los productos?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<CartProvider>(context, listen: false).clearCart();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Vaciar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("🛒 Mi Carrito"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        actions: [
          if (cart.items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () => _confirmClearCart(context),
              tooltip: 'Vaciar carrito',
            ),
        ],
      ),
      body: cart.items.isEmpty
          ? const EmptyCartMessage()
          : Column(
              children: [
                // === HEADER ===
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Productos (${cart.totalItems})",
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Chip(
                        label: Text(
                          "Total: \$${cart.finalTotal.toStringAsFixed(0)}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        backgroundColor: Colors.orange,
                        labelStyle: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                // === LISTA DE ÍTEMS ===
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      return CartItemWidget(item: cart.items[index]);
                    },
                  ),
                ),
                // === RESUMEN Y BOTÓN DE CHECKOUT ===
                const CartSummary(),

                // === BOTÓN CONFIRMAR PEDIDO ===
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle, color: Colors.white),
                    label: const Text(
                      "Confirmar Pedido",
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: () async {
                      await cart.confirmarPedido();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("✅ Pedido confirmado y registrado"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}


// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import '../providers/cart_provider.dart';
// import '../widgets/cart/empty_cart_message.dart';
// import '../widgets/cart/cart_summary.dart';
// import '../widgets/cart/cart_item_widget.dart'; // Asumimos que acepta un Map 'item'

// class CartScreen extends StatelessWidget {
//   const CartScreen({super.key});

//   // Método para confirmar y vaciar el carrito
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
//               // Llamada al método clearCart del CartProvider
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

//   @override
//   Widget build(BuildContext context) {
//     // 🎯 Se usa Provider.of sin listen: false para que la pantalla reaccione a notifyListeners()
//     final cart = Provider.of<CartProvider>(context);

//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       appBar: AppBar(
//         title: const Text("🛒 Mi Carrito"),
//         backgroundColor: Colors.orange,
//         foregroundColor: Colors.white, // Color de iconos y texto
//         shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.vertical(
//             bottom: Radius.circular(20),
//           ),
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
//       // 🎯 Estructura condicional para mostrar el contenido o el mensaje vacío
//       body: cart.items.isEmpty
//           ? const EmptyCartMessage()
//           : Column(
//               children: [
//                 // === HEADER: Contador y Total ===
//                 Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         "Productos (${cart.totalItems})", // Usamos totalItems que cuenta la suma de cantidades
//                         style: const TextStyle(
//                           fontSize: 17,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Chip(
//                         label: Text(
//                           "Total: \$${cart.finalTotal.toStringAsFixed(0)}",
//                           style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         backgroundColor: Colors.orange,
//                         labelStyle: const TextStyle(
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 // === LISTA DE ÍTEMS ===
//                 Expanded(
//                   child: ListView.builder(
//                     itemCount: cart.items.length,
//                     itemBuilder: (context, index) {
//                       // 🎯 Asume que CartItemWidget tiene un constructor que acepta un Map:
//                       // const CartItemWidget({required this.item, ...})
//                       return CartItemWidget(
//                         item: cart.items[index], 
//                       );
//                     },
//                   ),
//                 ),
//                 // === RESUMEN Y BOTÓN DE CHECKOUT ===
//                 const CartSummary(),
//               ],
//             ),
//     );
//   }
// }
