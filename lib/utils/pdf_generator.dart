import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Genera y guarda un PDF con el resumen del pedido
///
/// Recibe una lista de items del carrito y crea un documento PDF
/// profesional con todos los detalles del pedido.
///
/// Returns: La ruta completa del archivo PDF guardado
Future<String> saveOrderPdf(List<Map<String, dynamic>> items) async {
  // Crear documento PDF
  final pdf = pw.Document();

  // Agregar página al documento
  pdf.addPage(
    pw.Page(
      build: (context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // ═══════════════════════════════════════
            // ENCABEZADO DEL DOCUMENTO
            // ═══════════════════════════════════════
            pw.Center(
              child: pw.Text(
                "📋 Resumen de Pedido",
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex("#FF6B35"),
                ),
              ),
            ),
            pw.SizedBox(height: 10),

            // Fecha del pedido
            pw.Center(
              child: pw.Text(
                "Fecha: ${DateTime.now().toString().split(' ')[0]}",
                style: pw.TextStyle(fontSize: 12, color: PdfColors.grey),
              ),
            ),
            pw.SizedBox(height: 20),

            // ═══════════════════════════════════════
            // TABLA DE PRODUCTOS
            // ═══════════════════════════════════════
            pw.Table(
              border: pw.TableBorder.all(
                color: PdfColor.fromHex("#FF6B35"),
                width: 1,
              ),
              children: [
                // Encabezado de la tabla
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
                        "Precio",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  ],
                ),

                // Filas de productos
                ...items.map(
                  (item) => pw.TableRow(
                    children: [
                      // Nombre del producto
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(item["nombre"] ?? "Producto"),
                      ),

                      // Cantidad
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text((item["cantidad"] ?? 1).toString()),
                      ),

                      // Precio
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text("\$${(item["precio"] ?? 0).toString()}"),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Espacio al final
            pw.SizedBox(height: 20),

            // ═══════════════════════════════════════
            // PIE DE PÁGINA (OPCIONAL)
            // ═══════════════════════════════════════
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

  // ═══════════════════════════════════════
  // GUARDAR EL PDF EN EL DISPOSITIVO
  // ═══════════════════════════════════════

  // Obtener directorio de documentos del dispositivo
  final dir = await getApplicationDocumentsDirectory();

  // Crear nombre único usando timestamp
  final fileName = "pedido_${DateTime.now().millisecondsSinceEpoch}.pdf";
  final path = "${dir.path}/$fileName";

  // Crear y guardar el archivo
  final file = File(path);
  await file.writeAsBytes(await pdf.save());

  // Retornar la ruta del archivo guardado
  return path;
}
