import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

Future<String> saveOrderPdf(List<Map<String, dynamic>> items) async {
  final pdf = pw.Document();
  
  pdf.addPage(
    pw.Page(
      build: (context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
              child: pw.Text(
                "Resumen de Pedido",
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex("#FF6B35"),
                ),
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Center(
              child: pw.Text(
                "Fecha: ${DateTime.now().toString().split(' ')[0]}",
                style: pw.TextStyle(fontSize: 12, color: PdfColors.grey),
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(
                color: PdfColor.fromHex("#FF6B35"),
                width: 1,
              ),
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex("#FFF3E0"),
                  ),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(10),
                      child: pw.Text(
                        "Producto",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(10),
                      child: pw.Text(
                        "Cantidad",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(10),
                      child: pw.Text(
                        "Precio Unit.",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(10),
                      child: pw.Text(
                        "Total",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                ...items.map(
                  (item) {
                    final precio = (item["precio"] ?? 0.0).toDouble();
                    final cantidad = (item["cantidad"] ?? 1).toInt();
                    final total = precio * cantidad;
                    
                    return pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(item["nombre"] ?? "Producto"),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(cantidad.toString()),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text("\$${precio.toStringAsFixed(0)}"),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text("\$${total.toStringAsFixed(0)}"),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            
            // Resumen de totales
            pw.Divider(color: PdfColor.fromHex("#FF6B35")),
            pw.SizedBox(height: 10),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      "Subtotal: \$${_calculateSubtotal(items).toStringAsFixed(0)}",
                      style: pw.TextStyle(fontSize: 12),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      "Impuesto (19%): \$${_calculateTax(items).toStringAsFixed(0)}",
                      style: pw.TextStyle(fontSize: 12),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      "Total: \$${_calculateTotal(items).toStringAsFixed(0)}",
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex("#FF6B35"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            pw.SizedBox(height: 20),
            pw.Center(
              child: pw.Text(
                "Gracias por tu compra",
                style: pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey700,
                  fontStyle: pw.FontStyle.italic,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
  
  final dir = await getApplicationDocumentsDirectory();
  final fileName = "pedido_${DateTime.now().millisecondsSinceEpoch}.pdf";
  final path = "${dir.path}/$fileName";
  final file = File(path);
  await file.writeAsBytes(await pdf.save());
  
  print('✅ PDF guardado en: $path');
  return path;
}

// Funciones auxiliares para calcular totales
double _calculateSubtotal(List<Map<String, dynamic>> items) {
  return items.fold(0.0, (sum, item) {
    final precio = (item["precio"] ?? 0.0).toDouble();
    final cantidad = (item["cantidad"] ?? 1).toInt();
    return sum + (precio * cantidad);
  });
}

double _calculateTax(List<Map<String, dynamic>> items) {
  return _calculateSubtotal(items) * 0.19;
}

double _calculateTotal(List<Map<String, dynamic>> items) {
  return _calculateSubtotal(items) + _calculateTax(items);
}


// import 'dart:io';
// import 'package:path_provider/path_provider.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;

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
//                 "Resumen de Pedido",
//                 style: pw.TextStyle(
//                   fontSize: 24,
//                   fontWeight: pw.FontWeight.bold,
//                   color: PdfColor.fromHex("#FF6B35"),
//                 ),
//               ),
//             ),
//             pw.SizedBox(height: 10),
//             pw.Center(
//               child: pw.Text(
//                 "Fecha: ${DateTime.now().toString().split(' ')[0]}",
//                 style: pw.TextStyle(fontSize: 12, color: PdfColors.grey),
//               ),
//             ),
//             pw.SizedBox(height: 20),
//             pw.Table(
//               border: pw.TableBorder.all(
//                 color: PdfColor.fromHex("#FF6B35"),
//                 width: 1,
//               ),
//               children: [
//                 pw.TableRow(
//                   decoration: pw.BoxDecoration(
//                     color: PdfColor.fromHex("#FFF3E0"),
//                   ),
//                   children: [
//                     pw.Padding(
//                       padding: const pw.EdgeInsets.all(10),
//                       child: pw.Text(
//                         "Producto",
//                         style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//                       ),
//                     ),
//                     pw.Padding(
//                       padding: const pw.EdgeInsets.all(10),
//                       child: pw.Text(
//                         "Cantidad",
//                         style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//                       ),
//                     ),
//                     pw.Padding(
//                       padding: const pw.EdgeInsets.all(10),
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
//                         padding: const pw.EdgeInsets.all(8),
//                         child: pw.Text(item["nombre"] ?? "Producto"),
//                       ),
//                       pw.Padding(
//                         padding: const pw.EdgeInsets.all(8),
//                         child: pw.Text((item["cantidad"] ?? 1).toString()),
//                       ),
//                       pw.Padding(
//                         padding: const pw.EdgeInsets.all(8),
//                         child:
//                             pw.Text("\$${(item["precio"] ?? 0).toString()}"),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             pw.SizedBox(height: 20),
//             pw.Center(
//               child: pw.Text(
//                 "Gracias por tu compra",
//                 style: pw.TextStyle(
//                   fontSize: 12,
//                   color: PdfColors.grey700,
//                   fontStyle: pw.FontStyle.italic,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     ),
//   );

//   final dir = await getApplicationDocumentsDirectory();
//   final fileName = "pedido_${DateTime.now().millisecondsSinceEpoch}.pdf";
//   final path = "${dir.path}/$fileName";

//   final file = File(path);
//   await file.writeAsBytes(await pdf.save());

//   return path;
// }
