import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'providers/auth_provider.dart'; // <--- 1. IMPORTAR ESTO

void main() {
  runApp(const AppState());
}

class AppState extends StatelessWidget {
  const AppState({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 2. AGREGAR EL PROVIDER AQUÍ
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const MyApp(),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Commerce App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}


// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'screens/home_screen.dart';

// void main() {
//   runApp(const AppState());
// }

// // Widget intermedio para manejar los Estados (Providers)
// class AppState extends StatelessWidget {
//   const AppState({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         // Aquí iremos agregando los providers a medida que los creemos
//         // Ejemplo: ChangeNotifierProvider(create: (_) => AuthProvider()),
//         // Ejemplo: ChangeNotifierProvider(create: (_) => ProductsProvider()),
//       ],
//       child: const MyApp(),
//     );
//   }
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'E-Commerce App',
//       theme: ThemeData(
//         // Aquí usaremos luego app_theme.dart
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
//         useMaterial3: true,
//       ),
//       // Definimos HomeScreen como la página inicial temporalmente
//       // Luego, esto dependerá del estado de autenticación [cite: 6]
//       home: const HomeScreen(),
//     );
//   }
// }