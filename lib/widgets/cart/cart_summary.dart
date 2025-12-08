import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';

import '../../providers/cart_provider.dart';
import '../../utils/pdf_generator.dart';

class CartSummary extends StatelessWidget {
  const CartSummary({super.key});

  Future<void> _onCheckout(BuildContext context, CartProvider cart) async {
    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("❌ El carrito está vacío"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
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
      final itemsParaPdf = List<Map<String, dynamic>>.from(cart.items);

      await cart.confirmarPedido();
      final pdfPath = await saveOrderPdf(itemsParaPdf);

      navigator.pop();
      await Future.delayed(const Duration(milliseconds: 300));

      try {
        await Printing.layoutPdf(
          onLayout: (_) async => File(pdfPath).readAsBytes(),
        );
      } catch (_) {}

      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text("✅ Pedido confirmado y registrado"),
            ],
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
    } catch (e) {
      try {
        navigator.pop();
      } catch (_) {}

      await Future.delayed(const Duration(milliseconds: 100));

      final errorMessage = e.toString();
      final isAuthError = errorMessage.contains('Token inválido') ||
          errorMessage.contains('expirado') ||
          errorMessage.contains('Sesión expirada');

      if (isAuthError) {
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      "Sesión expirada",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text("Por favor inicia sesión nuevamente"),
              ],
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Ir a Login',
              textColor: Colors.white,
              onPressed: () {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                );
              },
            ),
          ),
        );
      } else {
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "❌ Error al procesar pedido",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(errorMessage),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Reintentar',
              textColor: Colors.white,
              onPressed: () => _onCheckout(context, cart),
            ),
          ),
        );
      }
    }
  }

  Widget _summaryRow(
    String title,
    double amount, {
    bool isTotal = false,
    double? rate,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: isTotal
          ? BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(8),
            )
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            rate != null ? "$title (${(rate * 100).toInt()}%)" : title,
            style: TextStyle(
              fontSize: isTotal ? 18 : 15,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          Text(
            "\$${amount.toStringAsFixed(0)}",
            style: TextStyle(
              fontSize: isTotal ? 20 : 16,
              fontWeight: FontWeight.bold,
              color: isTotal ? Colors.green : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (_, cart, __) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(
                children: [
                  Icon(Icons.receipt_long, color: Colors.orange, size: 20),
                  SizedBox(width: 8),
                  Text(
                    "Resumen del Pedido",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _summaryRow("Subtotal", cart.subtotal),
              _summaryRow("Impuesto", cart.taxAmount, rate: 0.19),
              const Divider(),
              _summaryRow("Total a Pagar", cart.finalTotal, isTotal: true),
              const SizedBox(height: 20),
              if (cart.finalTotal > 0)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle, color: Colors.white),
                      label: const Text(
                        "Confirmar Pedido",
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        minimumSize: const Size.fromHeight(50),
                      ),
                      onPressed: () => _onCheckout(context, cart),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Se registrará el pedido y se generará un PDF",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}


// // lib/widgets/cart/cart_summary.dart
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:printing/printing.dart';

// import '../../providers/cart_provider.dart';
// import '../../utils/pdf_generator.dart';

// class CartSummary extends StatelessWidget {
//   const CartSummary({super.key});

//   Future<void> _onCheckout(BuildContext context, CartProvider cart) async {
//     if (cart.items.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("❌ El carrito está vacío"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }

//     final navigator = Navigator.of(context);
//     final scaffoldMessenger = ScaffoldMessenger.of(context);

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) {
//         return const Center(
//           child: Card(
//             child: Padding(
//               padding: EdgeInsets.all(24),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   CircularProgressIndicator(),
//                   SizedBox(height: 16),
//                   Text('Procesando pedido...'),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );

//     try {
//       final itemsParaPdf = List<Map<String, dynamic>>.from(cart.items);

//       await cart.confirmarPedido();

//       final pdfPath = await saveOrderPdf(itemsParaPdf);

//       navigator.pop();

//       await Future.delayed(const Duration(milliseconds: 300));

//       try {
//         await Printing.layoutPdf(
//           onLayout: (_) async {
//             final bytes = await File(pdfPath).readAsBytes();
//             return bytes;
//           },
//         );
//       } catch (_) {}

//       scaffoldMessenger.showSnackBar(
//         const SnackBar(
//           content: Row(
//             children: [
//               Icon(Icons.check_circle, color: Colors.white),
//               SizedBox(width: 8),
//               Text("✅ Pedido confirmado y registrado"),
//             ],
//           ),
//           backgroundColor: Colors.green,
//           duration: Duration(seconds: 3),
//         ),
//       );
//     } catch (e) {
//       try {
//         navigator.pop();
//       } catch (_) {}

//       await Future.delayed(const Duration(milliseconds: 100));

//       final errorMessage = e.toString();
//       final isAuthError = errorMessage.contains('Token inválido') ||
//           errorMessage.contains('expirado') ||
//           errorMessage.contains('Sesión expirada');

//       if (isAuthError) {
//         scaffoldMessenger.showSnackBar(
//           SnackBar(
//             content: const Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Icon(Icons.warning, color: Colors.white),
//                     SizedBox(width: 8),
//                     Text(
//                       "Sesión expirada",
//                       style: TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 4),
//                 Text("Por favor inicia sesión nuevamente"),
//               ],
//             ),
//             backgroundColor: Colors.orange,
//             duration: Duration(seconds: 4),
//             action: SnackBarAction(
//               label: 'Ir a Login',
//               textColor: Colors.white,
//               onPressed: () {
//                 Navigator.of(context).pushNamedAndRemoveUntil(
//                   '/login',
//                   (route) => false,
//                 );
//               },
//             ),
//           ),
//         );
//       } else {
//         scaffoldMessenger.showSnackBar(
//           SnackBar(
//             content: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   "❌ Error al procesar pedido",
//                   style: TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(errorMessage),
//               ],
//             ),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 5),
//             action: SnackBarAction(
//               label: 'Reintentar',
//               textColor: Colors.white,
//               onPressed: () => _onCheckout(context, cart),
//             ),
//           ),
//         );
//       }
//     }
//   }

//   Widget _summaryRow(
//     String title,
//     double amount, {
//     bool isTotal = false,
//     double? rate,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
//       decoration: isTotal
//           ? BoxDecoration(
//               color: Colors.orange[50],
//               borderRadius: BorderRadius.circular(8),
//             )
//           : null,
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             rate != null ? "$title (${(rate * 100).toInt()}%)" : title,
//             style: TextStyle(
//               fontSize: isTotal ? 18 : 15,
//               fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
//             ),
//           ),
//           Text(
//             "\$${amount.toStringAsFixed(0)}",
//             style: TextStyle(
//               fontSize: isTotal ? 20 : 16,
//               fontWeight: FontWeight.bold,
//               color: isTotal ? Colors.green : Colors.black87,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<CartProvider>(
//       builder: (_, cart, __) {
//         return Container(
//           padding: const EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: const BorderRadius.only(
//               topLeft: Radius.circular(25),
//               topRight: Radius.circular(25),
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.1),
//                 blurRadius: 10,
//                 offset: const Offset(0, -3),
//               ),
//             ],
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Row(
//                 children: [
//                   Icon(Icons.receipt_long, color: Colors.orange, size: 20),
//                   SizedBox(width: 8),
//                   Text(
//                     "Resumen del Pedido",
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               _summaryRow("Subtotal", cart.subtotal),
//               _summaryRow("Impuesto", cart.taxAmount, rate: 0.19),
//               const Divider(),
//               _summaryRow("Total a Pagar", cart.finalTotal, isTotal: true),
//               const SizedBox(height: 20),
//               if (cart.finalTotal > 0)
//                 Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     ElevatedButton.icon(
//                       icon: const Icon(Icons.check_circle, color: Colors.white),
//                       label: const Text(
//                         "Confirmar Pedido",
//                         style: TextStyle(color: Colors.white),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.green,
//                         minimumSize: const Size.fromHeight(50),
//                       ),
//                       onPressed: () => _onCheckout(context, cart),
//                     ),
//                     const SizedBox(height: 8),
//                     const Text(
//                       "Se registrará el pedido y se generará un PDF",
//                       style: TextStyle(fontSize: 12, color: Colors.grey),
//                     ),
//                     const SizedBox(height: 8),
//                   ],
//                 ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }

