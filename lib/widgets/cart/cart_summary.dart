import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';

import '../../providers/cart_provider.dart';
import '../../utils/pdf_generator.dart';

/// Widget que muestra el resumen financiero del carrito
/// Incluye: subtotal, impuestos, total y botón de confirmar pedido
class CartSummary extends StatelessWidget {
  const CartSummary({super.key});

  /// Maneja el proceso de checkout: genera PDF y vacía el carrito
  Future<void> _onCheckout(BuildContext context, CartProvider cart) async {
    try {
      // Generar PDF del pedido
      final pdfPath = await saveOrderPdf(cart.items);

      // Mostrar el PDF para imprimir o guardar
      await Printing.layoutPdf(
        onLayout: (_) async => File(pdfPath).readAsBytes(),
      );

      // Vaciar carrito después de confirmar
      cart.clearCart();

      // Mostrar mensaje de éxito
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text("Pedido confirmado y PDF generado"),
              ],
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // Mostrar mensaje de error
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Ocurrió un error: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Crea una fila del resumen (subtotal, impuesto o total)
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
          // Título con porcentaje si aplica
          Text(
            rate != null ? "$title (${(rate * 100).toInt()}%)" : title,
            style: TextStyle(
              fontSize: isTotal ? 18 : 15,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          // Monto
          Text(
            "\$${amount.toStringAsFixed(0)}",
            style: TextStyle(
              fontSize: isTotal ? 20 : 16,
              fontWeight: FontWeight.bold,
              color: isTotal ? Colors.orange : Colors.black87,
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
              // Encabezado del resumen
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

              // Filas del resumen
              _summaryRow("Subtotal", cart.subtotal),
              _summaryRow("Impuesto", cart.taxAmount, rate: 0.19),
              const Divider(),
              _summaryRow("Total a Pagar", cart.finalTotal, isTotal: true),
              const SizedBox(height: 20),

              // Botón de confirmar pedido
              ElevatedButton.icon(
                icon: const Icon(Icons.shopping_bag),
                label: const Text(
                  "Confirmar Pedido",
                  style: TextStyle(fontSize: 18),
                ),
                onPressed: cart.finalTotal > 0
                    ? () => _onCheckout(context, cart)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),

              // Mensaje informativo
              if (cart.finalTotal > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    "Se generará un PDF con tu pedido",
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
