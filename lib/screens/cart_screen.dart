// lib/screens/cart_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../widgets/cart/empty_cart_message.dart';
import '../widgets/cart/cart_summary.dart';
import '../widgets/cart/cart_item_widget.dart';
// import '../widgets/cart/cart_item_widget.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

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

  // 🆕 NUEVO MÉTODO para confirmar pedido
  Future<void> _confirmarPedido(BuildContext context, CartProvider cart) async {
    // Mostrar loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Procesando pedido...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      await cart.confirmarPedido();
      
      // Cerrar loading
      Navigator.pop(context);

      // Mostrar éxito
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.green, size: 32),
              SizedBox(width: 8),
              Text('¡Pedido confirmado!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Tu pedido ha sido registrado exitosamente.'),
              SizedBox(height: 8),
              Text(
                'Se generará un PDF con tu pedido.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
    } catch (e) {
      // Cerrar loading
      Navigator.pop(context);

      // Mostrar error
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.error, color: Colors.red, size: 32),
              SizedBox(width: 8),
              Text('Error'),
            ],
          ),
          content: Text('No se pudo confirmar el pedido:\n\n$e'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ],
        ),
      );
    }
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
                    onPressed: () => _confirmarPedido(context, cart),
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
// import '../widgets/cart/cart_item_widget.dart';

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
//               Provider.of<CartProvider>(context, listen: false).clearCart();
//               Navigator.pop(context);
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: const Text("Vaciar", style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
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
//                 // === HEADER ===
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
//                 // === LISTA DE ÍTEMS ===
//                 Expanded(
//                   child: ListView.builder(
//                     itemCount: cart.items.length,
//                     itemBuilder: (context, index) {
//                       return CartItemWidget(item: cart.items[index]);
//                     },
//                   ),
//                 ),
//                 // === RESUMEN Y BOTÓN DE CHECKOUT ===
//                 const CartSummary(),

//                 // === BOTÓN CONFIRMAR PEDIDO ===
//                 Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: ElevatedButton.icon(
//                     icon: const Icon(Icons.check_circle, color: Colors.white),
//                     label: const Text(
//                       "Confirmar Pedido",
//                       style: TextStyle(color: Colors.white),
//                     ),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       minimumSize: const Size.fromHeight(50),
//                     ),
//                     onPressed: () async {
//                       await cart.confirmarPedido();
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text("✅ Pedido confirmado y registrado"),
//                           backgroundColor: Colors.green,
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//     );
//   }
// }
