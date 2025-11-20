import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            // Imagen del logo
            Image.asset(
              'assets/images/logoMms.png',
              height: 40, // ALTURA CORREGIDA
              fit: BoxFit.contain,
            ),

            const SizedBox(width: 12),

            const Text('MSG Repuestos', style: TextStyle(fontSize: 18)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.shopping_cart), onPressed: () {}),
        ],
      ),

      // =============================
      //             BODY
      // =============================
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner promocional
            Container(
              height: 200,
              width: double.infinity,
              color: Colors.grey[300],
              child: const Center(child: Text('Banner Promocional (Mock)')),
            ),

            const SizedBox(height: 20),

            // Categorías
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Categorías',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

            Container(
              height: 100,
              width: double.infinity,
              color: Colors.blue[50],
              child: const Center(child: Text('Lista de Categorías')),
            ),

            const SizedBox(height: 20),

            // Novedades
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Novedades',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

            Container(
              height: 300,
              width: double.infinity,
              color: Colors.green[50],
              child: const Center(child: Text('Grid de Productos Destacados')),
            ),
          ],
        ),
      ),
    );
  }
}
