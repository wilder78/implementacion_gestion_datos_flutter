import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';

void _showConfirmClearCartDialog(BuildContext context) {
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
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          child: const Text(
            "Vaciar",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    ),
  );
}

class CartAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CartAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return AppBar(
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
            onPressed: () => _showConfirmClearCartDialog(context),
            tooltip: 'Vaciar carrito',
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}


// // lib/widgets/cart/cart_app_bar.dart

// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../providers/cart_provider.dart';

// // 💡 Diálogo para confirmar el vaciado del carrito
// void _showConfirmClearCartDialog(BuildContext context) {
//   showDialog(
//     context: context,
//     builder: (_) => AlertDialog(
//       title: const Text("Vaciar Carrito"),
//       content: const Text(
//         "¿Estás seguro de que deseas eliminar todos los productos?",
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: const Text("Cancelar"),
//         ),
//         ElevatedButton(
//           onPressed: () {
//             // Utilizamos root context para asegurarnos de encontrar el CartProvider
//             Provider.of<CartProvider>(context, listen: false).clearCart();
//             Navigator.pop(context);
//           },
//           style: ElevatedButton.styleFrom(
//             backgroundColor: Colors.red,
//           ),
//           child: const Text(
//             "Vaciar",
//             style: TextStyle(color: Colors.white),
//           ),
//         ),
//       ],
//     ),
//   );
// }

// class CartAppBar extends StatelessWidget implements PreferredSizeWidget {
//   const CartAppBar({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final cart = Provider.of<CartProvider>(context);

//     return AppBar(
//       title: const Text("🛒 Mi Carrito"),
//       backgroundColor: Colors.orange,
//       foregroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
//       ),
//       actions: [
//         if (cart.items.isNotEmpty)
//           IconButton(
//             icon: const Icon(Icons.delete_sweep),
//             onPressed: () => _showConfirmClearCartDialog(context),
//             tooltip: 'Vaciar carrito',
//           ),
//       ],
//     );
//   }

//   @override
//   Size get preferredSize => const Size.fromHeight(kToolbarHeight);
// }