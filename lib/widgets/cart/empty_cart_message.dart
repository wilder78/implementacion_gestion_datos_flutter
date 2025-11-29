import 'package:flutter/material.dart';

/// Widget que muestra un mensaje cuando el carrito está vacío
/// Incluye un ícono, texto descriptivo y botón para comenzar a comprar
class EmptyCartMessage extends StatelessWidget {
  const EmptyCartMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ícono circular con fondo naranja claro
            CircleAvatar(
              radius: 55,
              backgroundColor: Colors.orange[50],
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 60,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 20),
            
            // Título principal
            const Text(
              "Tu carrito está vacío",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            
            // Mensaje descriptivo
            const Text(
              "¡Explora nuestros productos y añade algunos artículos increíbles!",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 25),
            
            // Botón para volver a la pantalla anterior
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              child: const Text(
                "Comenzar a Comprar",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}