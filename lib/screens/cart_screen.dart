import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../widgets/cart/empty_cart_message.dart';
import '../widgets/cart/cart_summary.dart';
import '../widgets/cart/cart_item_widget.dart';

/// Pantalla principal del carrito de compras
/// Muestra los productos agregados, resumen y opciones de pago
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  /// Muestra un diálogo de confirmación antes de vaciar el carrito
  void _confirmClearCart(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Vaciar Carrito"),
        content: const Text(
          "¿Estás seguro de que deseas eliminar todos los productos?",
        ),
        actions: [
          // Botón cancelar
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          
          // Botón confirmar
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

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      
      // AppBar con diseño redondeado
      appBar: AppBar(
        title: const Text("🛒 Mi Carrito"),
        backgroundColor: Colors.orange,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
        actions: [
          // Botón para vaciar carrito (solo visible si hay items)
          if (cart.items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () => _confirmClearCart(context),
              tooltip: 'Vaciar carrito',
            ),
        ],
      ),
      
      // Contenido principal
      body: cart.items.isEmpty
          ? const EmptyCartMessage()
          : Column(
              children: [
                // Header con contador de productos y total
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Contador de productos
                      Text(
                        "Productos (${cart.items.length})",
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      
                      // Chip con total
                      Chip(
                        label: Text(
                          "Total: \$${cart.finalTotal.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        backgroundColor: Colors.orange,
                        labelStyle: const TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                // Lista de productos en el carrito
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      return CartItemWidget(
                        item: cart.items[index],
                      );
                    },
                  ),
                ),

                // Resumen del pedido (pegado en la parte inferior)
                const CartSummary(),
              ],
            ),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'dart:io';
// import 'package:path_provider/path_provider.dart';
// import 'package:pdf/pdf.dart';  // ← AGREGAR ESTA LÍNEA
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';

// import '../providers/cart_provider.dart';

// // ---------------------------------------------------------------
// // 1. GENERADOR DE PDF (MEJORADO Y DEPURADO)
// // ---------------------------------------------------------------
// Future<String> saveOrderPdf(List<Map<String, dynamic>> items) async {
//   final pdf = pw.Document();

//   pdf.addPage(
//     pw.Page(
//       build: (context) {
//         return pw.Column(
//           crossAxisAlignment: pw.CrossAxisAlignment.start,
//           children: [
//             pw.Center(
//               child: pw.Text(
//                 "📋 Resumen de Pedido",
//                 style: pw.TextStyle(
//                   fontSize: 24,
//                   fontWeight: pw.FontWeight.bold,
//                   color: PdfColor.fromHex("#FF6B35"),  // ← SIN 'pw.'
//                 ),
//               ),
//             ),
//             pw.SizedBox(height: 10),
//             pw.Center(
//               child: pw.Text(
//                 "Fecha: ${DateTime.now().toString().split(' ')[0]}",
//                 style: pw.TextStyle(fontSize: 12, color: PdfColors.grey),  // ← SIN 'pw.'
//               ),
//             ),
//             pw.SizedBox(height: 20),

//             /// TABLA DEL PEDIDO
//             pw.Table(
//               border: pw.TableBorder.all(
//                 color: PdfColor.fromHex("#FF6B35"),  // ← SIN 'pw.'
//                 width: 1,
//               ),
//               children: [
//                 pw.TableRow(
//                   decoration: pw.BoxDecoration(
//                     color: PdfColor.fromHex("#FFF3E0"),  // ← SIN 'pw.'
//                   ),
//                   children: [
//                     pw.Padding(
//                       padding: pw.EdgeInsets.all(10),
//                       child: pw.Text(
//                         "Producto",
//                         style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//                       ),
//                     ),
//                     pw.Padding(
//                       padding: pw.EdgeInsets.all(10),
//                       child: pw.Text(
//                         "Cantidad",
//                         style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//                       ),
//                     ),
//                     pw.Padding(
//                       padding: pw.EdgeInsets.all(10),
//                       child: pw.Text(
//                         "Precio",
//                         style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//                       ),
//                     ),
//                   ],
//                 ),
//                 ...items.map(
//                   (item) => pw.TableRow(
//                     children: [
//                       pw.Padding(
//                         padding: pw.EdgeInsets.all(8),
//                         child: pw.Text(item["nombre"] ?? "Producto"),
//                       ),
//                       pw.Padding(
//                         padding: pw.EdgeInsets.all(8),
//                         child: pw.Text((item["cantidad"] ?? 1).toString()),
//                       ),
//                       pw.Padding(
//                         padding: pw.EdgeInsets.all(8),
//                         child: pw.Text("\$${(item["precio"] ?? 0).toString()}"),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         );
//       },
//     ),
//   );

//   final dir = await getApplicationDocumentsDirectory();
//   final path =
//       "${dir.path}/pedido_${DateTime.now().millisecondsSinceEpoch}.pdf";

//   final file = File(path);
//   await file.writeAsBytes(await pdf.save());

//   return path;
// }

// // ---------------------------------------------------------------
// // 2. MENSAJE DE CARRITO VACÍO
// // ---------------------------------------------------------------
// class EmptyCartMessage extends StatelessWidget {
//   const EmptyCartMessage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(20),
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircleAvatar(
//               radius: 55,
//               backgroundColor: Colors.orange[50],
//               child: const Icon(
//                 Icons.shopping_bag_outlined,
//                 size: 60,
//                 color: Colors.orange,
//               ),
//             ),
//             const SizedBox(height: 20),
//             const Text(
//               "Tu carrito está vacío",
//               style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
//             ),
//             const SizedBox(height: 10),
//             const Text(
//               "¡Explora nuestros productos y añade algunos artículos increíbles!",
//               textAlign: TextAlign.center,
//               style: TextStyle(fontSize: 15, color: Colors.black54),
//             ),
//             const SizedBox(height: 25),
//             ElevatedButton(
//               onPressed: () => Navigator.pop(context),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.orange,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 32,
//                   vertical: 12,
//                 ),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(22),
//                 ),
//               ),
//               child: const Text(
//                 "Comenzar a Comprar",
//                 style: TextStyle(fontSize: 15, color: Colors.white),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ---------------------------------------------------------------
// // 3. RESUMEN DEL CARRITO (MEJORADO)
// // ---------------------------------------------------------------
// class CartSummary extends StatelessWidget {
//   const CartSummary({super.key});

//   Future<void> _onCheckout(BuildContext context, CartProvider cart) async {
//     try {
//       final pdfPath = await saveOrderPdf(cart.items);

//       await Printing.layoutPdf(
//         onLayout: (_) async => File(pdfPath).readAsBytes(),
//       );

//       /// 🟠 Vaciar carrito después de confirmar
//       cart.clearCart();

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Row(
//             children: [
//               Icon(Icons.check_circle, color: Colors.white),
//               SizedBox(width: 8),
//               Text("Pedido confirmado y PDF generado"),
//             ],
//           ),
//           backgroundColor: Colors.green,
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Ocurrió un error: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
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
//               color: isTotal ? Colors.orange : Colors.black87,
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

//               ElevatedButton.icon(
//                 icon: const Icon(Icons.shopping_bag),
//                 label: const Text(
//                   "Confirmar Pedido",
//                   style: TextStyle(fontSize: 18),
//                 ),
//                 onPressed: cart.finalTotal > 0
//                     ? () => _onCheckout(context, cart)
//                     : null,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.orange,
//                   foregroundColor: Colors.white,
//                   minimumSize: const Size(double.infinity, 55),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(15),
//                   ),
//                 ),
//               ),

//               if (cart.finalTotal > 0)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 8),
//                   child: Text(
//                     "Se generará un PDF con tu pedido",
//                     style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//                   ),
//                 ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }

// // ---------------------------------------------------------------
// // 4. ITEM DEL CARRITO (MEJORADO)
// // ---------------------------------------------------------------
// class CartItemWidget extends StatelessWidget {
//   final Map<String, dynamic> item;

//   const CartItemWidget({super.key, required this.item});

//   @override
//   Widget build(BuildContext context) {
//     final cart = Provider.of<CartProvider>(context, listen: false);
//     final int quantity = item["cantidad"] ?? 1;
//     final double price = (item["precio"] ?? 0).toDouble();
//     final total = price * quantity;

//     return Card(
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//       elevation: 3,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
//       child: ListTile(
//         contentPadding: const EdgeInsets.all(16),
//         leading: ClipRRect(
//           borderRadius: BorderRadius.circular(12),
//           child: Image.network(
//             item["imagen"] ?? "",
//             width: 65,
//             height: 65,
//             fit: BoxFit.cover,
//             errorBuilder: (_, __, ___) => Container(
//               width: 65,
//               height: 65,
//               color: Colors.grey[200],
//               child: Icon(
//                 Icons.image_not_supported,
//                 size: 30,
//                 color: Colors.grey[400],
//               ),
//             ),
//           ),
//         ),
//         title: Text(
//           item["nombre"] ?? "Producto",
//           style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         subtitle: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text("\$${price.toStringAsFixed(0)} c/u"),
//             Text(
//               "Total: \$${total.toStringAsFixed(0)}",
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 color: Colors.orange,
//               ),
//             ),
//           ],
//         ),
//         trailing: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             IconButton(
//               icon: Icon(
//                 Icons.remove,
//                 color: quantity > 1 ? Colors.orange : Colors.grey,
//               ),
//               onPressed: quantity > 1
//                   ? () => cart.updateQuantity(item["id"], quantity - 1)
//                   : null,
//             ),
//             Text(
//               "$quantity",
//               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//             ),
//             IconButton(
//               icon: const Icon(Icons.add, color: Colors.orange),
//               onPressed: () => cart.updateQuantity(item["id"], quantity + 1),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ---------------------------------------------------------------
// // 5. PANTALLA PRINCIPAL DEL CARRITO
// // ---------------------------------------------------------------
// class CartScreen extends StatelessWidget {
//   const CartScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final cart = Provider.of<CartProvider>(context);

//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       appBar: AppBar(
//         title: const Text("🛒 Mi Carrito"),
//         backgroundColor: Colors.orange,
//         shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
//         ),
//         actions: [
//           if (cart.items.isNotEmpty)
//             IconButton(
//               icon: const Icon(Icons.delete_sweep),
//               onPressed: () => _confirmClearCart(context),
//             ),
//         ],
//       ),
//       body: cart.items.isEmpty
//           ? const EmptyCartMessage()
//           : Column(
//               children: [
//                 /// Header
//                 Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         "Productos (${cart.items.length})",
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

//                 /// Lista de productos
//                 Expanded(
//                   child: ListView.builder(
//                     itemCount: cart.items.length,
//                     itemBuilder: (_, i) => CartItemWidget(item: cart.items[i]),
//                   ),
//                 ),

//                 /// Resumen
//                 const CartSummary(),
//               ],
//             ),
//     );
//   }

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
// }

