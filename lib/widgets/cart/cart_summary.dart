// lib/widgets/cart/cart_summary.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';

import '../../providers/cart_provider.dart';
import '../../utils/pdf_generator.dart';

class CartSummary extends StatelessWidget {
  const CartSummary({super.key});

  Future<void> _onCheckout(BuildContext context, CartProvider cart) async {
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

      // Si luego quieres reactivar el PDF, descomenta esto:
      // final pdfPath = await saveOrderPdf(cart.items);
      // await Printing.layoutPdf(
      //   onLayout: (_) async => File(pdfPath).readAsBytes(),
      // );

      if (context.mounted) {
        Navigator.pop(context);
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text("✅ Pedido confirmado y registrado"),
              ],
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Error: $e"),
            backgroundColor: Colors.red,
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
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => Center(
//         child: Card(
//           child: Padding(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: const [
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

//       final pdfPath = await saveOrderPdf(cart.items);
//       await Printing.layoutPdf(
//         onLayout: (_) async => File(pdfPath).readAsBytes(),
//       );

//       if (context.mounted) {
//         Navigator.pop(context);
//       }

//       if (context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Row(
//               children: [
//                 Icon(Icons.check_circle, color: Colors.white),
//                 SizedBox(width: 8),
//                 Text("✅ Pedido confirmado y registrado"),
//               ],
//             ),
//             backgroundColor: Colors.green,
//           ),
//         );
//       }
//     } catch (e) {
//       if (context.mounted) {
//         Navigator.pop(context);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("❌ Error: $e"), backgroundColor: Colors.red),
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

//               // ✅ BOTÓN VERDE (reemplaza el naranja)
//               // ElevatedButton.icon(
//               //   icon: const Icon(Icons.check_circle),
//               //   label: const Text(
//               //     "Finalizar Compra",
//               //     style: TextStyle(fontSize: 18),
//               //   ),
//               //   onPressed: cart.finalTotal > 0
//               //       ? () => _onCheckout(context, cart)
//               //       : null,
//               //   style: ElevatedButton.styleFrom(
//               //     backgroundColor: Colors.green,
//               //     foregroundColor: Colors.white,
//               //     minimumSize: const Size(double.infinity, 55),
//               //     shape: RoundedRectangleBorder(
//               //       borderRadius: BorderRadius.circular(15),
//               //     ),
//               //   ),
//               // ),
//               if (cart.finalTotal > 0)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 8),
//                   child: Text(
//                     "Se registrará el pedido y se generará un PDF",
//                     style: TextStyle(fontSize: 12, color: Colors.grey),
//                   ),
//                 ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
