// lib/screens/auth_checker.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class AuthChecker extends StatelessWidget {
  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isAuthenticated) {
          return HomeScreen(userName: auth.userName);
        }
        return const LoginScreen();
      },
    );
  }
}


// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/auth_provider.dart';
// import 'login_screen.dart';
// import 'home_screen.dart';

// class AuthChecker extends StatelessWidget {
//   const AuthChecker({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<AuthProvider>(
//       builder: (context, auth, _) {
//         // 🔍 LOG: Estado de autenticación
//         debugPrint('═══════════════════════════════════════');
//         debugPrint('🔐 AUTH CHECKER');
//         debugPrint('✓ isAuthenticated: ${auth.isAuthenticated}');
//         debugPrint('✓ userName: ${auth.userName}');
//         debugPrint('✓ userRole: ${auth.userRole}');
//         debugPrint('═══════════════════════════════════════');

//         // Si está autenticado, ir al home usando el userName del Provider
//         if (auth.isAuthenticated) {
//           debugPrint('✅ Usuario autenticado, navegando a HomeScreen');
//           return HomeScreen(userName: auth.userName);
//         }
        
//         // Si no está autenticado, ir al login
//         debugPrint('🔓 Usuario NO autenticado, mostrando LoginScreen');
//         return const LoginScreen();
//       },
//     );
//   }
// }
