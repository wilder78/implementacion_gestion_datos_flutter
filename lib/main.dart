import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/auth_checker.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';

void main() {
  runApp(const AppState());
}

class AppState extends StatelessWidget {
  const AppState({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 1. AuthProvider: Auto-login automático
        ChangeNotifierProvider(create: (_) => AuthProvider()..autoLogin()),

        // 2. ✅ CORREGIDO: CartProvider SIN ProxyProvider
        ChangeNotifierProvider(create: (_) => CartProvider()),

        // ✅ OPCIONAL: ProxyProvider para sincronización automática
        /*
        ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
          create: (_) => CartProvider(),
          update: (_, auth, cart) {
            if (auth.isAuthenticated && 
                auth.userId != null && 
                auth.userToken != null) {
              cart.update(auth.userId, auth.userToken);
            }
            return cart;
          },
        ),
        */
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
      home: const AuthChecker(),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import 'screens/auth_checker.dart';
// import 'providers/auth_provider.dart';
// import 'providers/cart_provider.dart';
// // import 'services/api_client.dart'; // Mantener comentado

// void main() {
//   runApp(const AppState());
// }

// class AppState extends StatelessWidget {
//   const AppState({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         // 1. AuthProvider: Inicializa y llama a autoLogin.
//         ChangeNotifierProvider(create: (_) => AuthProvider()..autoLogin()),

//         // 2. CartProvider (Dependiente de AuthProvider).
//         ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
//           // Inicialización: El CartProvider comienza sin user/token.
//           create: (_) => CartProvider(null, null), // Corregido: Si el constructor no es const
          
//           // Lógica de actualización: Sincronización al cambiar el estado del usuario.
//           update: (_, authProvider, cartProvider) {
//             // Utilizamos el método update del CartProvider.
//             cartProvider!.update(
//               authProvider.userId,
//               authProvider.userToken,
//             );
//             return cartProvider;
//           },
//         ),

//         // OPCIONAL: Si implementaste el ApiClient
//         /*
//         ProxyProvider<AuthProvider, ApiClient>(
//           update: (_, authProvider, __) => ApiClient(authProvider),
//         ),
//         */
//       ],
//       child: const MyApp(),
//     );
//   }
// }

// class MyApp extends StatelessWidget {
// // ... (Resto de la clase MyApp sin cambios)
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'E-Commerce App',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
//         useMaterial3: true,
//       ),
//       home: const AuthChecker(),
//     );
//   }
// }
