// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import '../providers/auth_provider.dart';
// import '../providers/cart_provider.dart'; // 🔧 IMPORTANTE: Agregar este import
// import 'home_screen.dart';
// import 'register_screen.dart';

// class LoginScreen extends StatefulWidget {
//   static const String routeName = '/login';
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _emailCtrl = TextEditingController();
//   final TextEditingController _passwordCtrl = TextEditingController();
//   bool _isLoading = false;
//   bool _obscurePassword = true;

//   // 🔧 AGREGADO: initState para sincronizar si ya está autenticado
//   @override
//   void initState() {
//     super.initState();
    
//     // Si ya está autenticado al cargar la pantalla, sincronizar cart
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final auth = Provider.of<AuthProvider>(context, listen: false);
//       final cart = Provider.of<CartProvider>(context, listen: false);
      
//       if (auth.isAuthenticated && auth.userId != null && auth.userToken != null) {
//         debugPrint("🔄 Usuario ya autenticado en LoginScreen, sincronizando cart");
//         cart.update(auth.userId, auth.userToken);
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _emailCtrl.dispose();
//     _passwordCtrl.dispose();
//     super.dispose();
//   }

//   // 🔧 CORREGIDO: Método _handleLogin con sincronización de CartProvider
//   Future<void> _handleLogin() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _isLoading = true);

//     try {
//       final authProvider = Provider.of<AuthProvider>(context, listen: false);
//       final cartProvider = Provider.of<CartProvider>(context, listen: false);

//       final success = await authProvider.login(
//         _emailCtrl.text.trim(),
//         _passwordCtrl.text.trim(),
//       );

//       if (!mounted) return;

//       if (success) {
//         debugPrint("═══════════════════════════════════════");
//         debugPrint("✅ LOGIN EXITOSO");
//         debugPrint("═══════════════════════════════════════");
        
//         // 🔧 SINCRONIZACIÓN MANUAL CRÍTICA
//         final userId = authProvider.userId;
//         final token = authProvider.userToken;
        
//         debugPrint("🔐 Sincronizando CartProvider con credenciales:");
//         debugPrint("   userId: $userId");
//         debugPrint("   token presente: ${token != null && token.isNotEmpty}");
        
//         if (userId != null && token != null) {
//           // Actualizar CartProvider con las credenciales
//           cartProvider.update(userId, token);
//           debugPrint("✅ CartProvider sincronizado correctamente");
//         } else {
//           debugPrint("⚠️ ADVERTENCIA: userId o token son null después del login");
//         }
//         debugPrint("═══════════════════════════════════════");

//         // Navegar a la pantalla principal
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (_) => HomeScreen(userName: authProvider.userName),
//           ),
//         );
//       } else {
//         _showSnackBar(authProvider.errorMessage ?? "Credenciales incorrectas");
//       }
//     } catch (e) {
//       debugPrint("💥 Error en _handleLogin: $e");
//       if (!mounted) return;
//       _showSnackBar("Error al iniciar sesión: $e");
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   void _showSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             const Icon(Icons.error_outline, color: Colors.white, size: 20),
//             const SizedBox(width: 8),
//             Expanded(child: Text(message)),
//           ],
//         ),
//         backgroundColor: Colors.red.shade400,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       ),
//     );
//   }

//   Widget _buildInputContainer({required Widget child}) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.blue.shade100.withOpacity(0.3),
//             blurRadius: 15,
//             offset: const Offset(0, 5),
//           ),
//         ],
//         border: Border.all(color: Colors.grey.shade200, width: 1),
//       ),
//       child: child,
//     );
//   }

//   InputDecoration _inputDecoration({
//     required String label,
//     required IconData icon,
//     Widget? suffixIcon,
//   }) {
//     return InputDecoration(
//       labelText: label,
//       labelStyle: TextStyle(
//         color: Colors.grey.shade600,
//         fontWeight: FontWeight.w500,
//       ),
//       prefixIcon: Container(
//         margin: const EdgeInsets.only(right: 12, left: 16),
//         decoration: BoxDecoration(
//           border: Border(
//             right: BorderSide(color: Colors.grey.shade300, width: 1),
//           ),
//         ),
//         child: Icon(icon, color: Colors.blue.shade600, size: 22),
//       ),
//       suffixIcon: suffixIcon,
//       border: InputBorder.none,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
//       enabledBorder: InputBorder.none,
//       focusedBorder: InputBorder.none,
//       floatingLabelBehavior: FloatingLabelBehavior.never,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return Scaffold(
//       backgroundColor: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 32),
//           child: ConstrainedBox(
//             constraints: BoxConstraints(
//               minHeight: size.height - MediaQuery.of(context).padding.top,
//             ),
//             child: Column(
//               children: [
//                 SizedBox(height: size.height * 0.06),

//                 Container(
//                   width: 100,
//                   height: 100,
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                       colors: [Colors.blue.shade600, Colors.purple.shade600],
//                     ),
//                     shape: BoxShape.circle,
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.blue.shade300.withOpacity(0.4),
//                         blurRadius: 20,
//                         offset: const Offset(0, 10),
//                       ),
//                     ],
//                   ),
//                   child: ClipOval(
//                     child: Image.asset(
//                       'assets/images/logoMms.png',
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 32),

//                 Column(
//                   children: [
//                     Text(
//                       "Bienvenido de nuevo",
//                       style: TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.bold,
//                         color: isDark ? Colors.white : Colors.grey.shade900,
//                         height: 1.2,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       "Inicia sesión para continuar",
//                       style: TextStyle(
//                         color: isDark
//                             ? Colors.grey.shade400
//                             : Colors.grey.shade600,
//                         fontSize: 16,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ),

//                 const SizedBox(height: 48),

//                 Form(
//                   key: _formKey,
//                   child: Column(
//                     children: [
//                       _buildInputContainer(
//                         child: TextFormField(
//                           controller: _emailCtrl,
//                           keyboardType: TextInputType.emailAddress,
//                           style: TextStyle(
//                             color: isDark ? Colors.white : Colors.grey.shade900,
//                             fontWeight: FontWeight.w500,
//                           ),
//                           decoration: _inputDecoration(
//                             label: "Correo electrónico",
//                             icon: Icons.email_rounded,
//                           ),
//                           validator: (value) {
//                             if (value == null ||
//                                 value.isEmpty ||
//                                 !value.contains('@')) {
//                               return "Ingresa un correo válido";
//                             }
//                             return null;
//                           },
//                         ),
//                       ),

//                       const SizedBox(height: 20),

//                       _buildInputContainer(
//                         child: TextFormField(
//                           controller: _passwordCtrl,
//                           obscureText: _obscurePassword,
//                           style: TextStyle(
//                             color: isDark ? Colors.white : Colors.grey.shade900,
//                             fontWeight: FontWeight.w500,
//                           ),
//                           decoration: _inputDecoration(
//                             label: "Contraseña",
//                             icon: Icons.lock_rounded,
//                             suffixIcon: Padding(
//                               padding: const EdgeInsets.only(right: 12),
//                               child: IconButton(
//                                 icon: Icon(
//                                   _obscurePassword
//                                       ? Icons.visibility_rounded
//                                       : Icons.visibility_off_rounded,
//                                   color: Colors.grey.shade500,
//                                   size: 22,
//                                 ),
//                                 onPressed: () {
//                                   setState(() {
//                                     _obscurePassword = !_obscurePassword;
//                                   });
//                                 },
//                               ),
//                             ),
//                           ),
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return "Ingresa tu contraseña";
//                             }
//                             if (value.length < 6) {
//                               return "Mínimo 6 caracteres";
//                             }
//                             return null;
//                           },
//                         ),
//                       ),

//                       const SizedBox(height: 16),

//                       Align(
//                         alignment: Alignment.centerRight,
//                         child: TextButton(
//                           onPressed: () {},
//                           style: TextButton.styleFrom(
//                             foregroundColor: Colors.blue.shade600,
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 8,
//                               vertical: 4,
//                             ),
//                           ),
//                           child: Text(
//                             "¿Olvidaste tu contraseña?",
//                             style: TextStyle(
//                               color: Colors.blue.shade600,
//                               fontWeight: FontWeight.w600,
//                               fontSize: 14,
//                             ),
//                           ),
//                         ),
//                       ),

//                       const SizedBox(height: 32),

//                       SizedBox(
//                         width: double.infinity,
//                         height: 58,
//                         child: ElevatedButton(
//                           onPressed: _isLoading ? null : _handleLogin,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.blue.shade600,
//                             foregroundColor: Colors.white,
//                             elevation: 4,
//                             shadowColor: Colors.blue.shade300.withOpacity(0.5),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(16),
//                             ),
//                             disabledBackgroundColor: Colors.grey.shade400,
//                           ),
//                           child: _isLoading
//                               ? const SizedBox(
//                                   width: 24,
//                                   height: 24,
//                                   child: CircularProgressIndicator(
//                                     color: Colors.white,
//                                     strokeWidth: 3,
//                                   ),
//                                 )
//                               : Row(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: const [
//                                     Text(
//                                       "Ingresar",
//                                       style: TextStyle(
//                                         fontSize: 18,
//                                         fontWeight: FontWeight.w700,
//                                         letterSpacing: 0.5,
//                                       ),
//                                     ),
//                                     SizedBox(width: 8),
//                                     Icon(Icons.arrow_forward_rounded, size: 20),
//                                   ],
//                                 ),
//                         ),
//                       ),

//                       const SizedBox(height: 24),

//                       Row(
//                         children: [
//                           Expanded(
//                             child: Divider(
//                               color: Colors.grey.shade400,
//                               thickness: 1,
//                             ),
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 16),
//                             child: Text(
//                               "o",
//                               style: TextStyle(
//                                 color: Colors.grey.shade500,
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           ),
//                           Expanded(
//                             child: Divider(
//                               color: Colors.grey.shade400,
//                               thickness: 1,
//                             ),
//                           ),
//                         ],
//                       ),

//                       const SizedBox(height: 24),

//                       SizedBox(
//                         width: double.infinity,
//                         height: 58,
//                         child: OutlinedButton(
//                           onPressed: () {
//                             Navigator.of(context).push(
//                               MaterialPageRoute(
//                                 builder: (_) => const RegisterScreen(),
//                               ),
//                             );
//                           },
//                           style: OutlinedButton.styleFrom(
//                             foregroundColor: Colors.blue.shade600,
//                             side: BorderSide(
//                               color: Colors.blue.shade600,
//                               width: 2,
//                             ),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(16),
//                             ),
//                             backgroundColor: Colors.transparent,
//                           ),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: const [
//                               Icon(Icons.person_add_rounded, size: 20),
//                               SizedBox(width: 8),
//                               Text(
//                                 "Crear cuenta nueva",
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),

//                       const SizedBox(height: 40),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  static const String routeName = '/login';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final success = await authProvider.login(
        _emailCtrl.text.trim(),
        _passwordCtrl.text.trim(),
      );

      if (!mounted) return;

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(userName: authProvider.userName),
          ),
        );
      } else {
        _showSnackBar(authProvider.errorMessage ?? "Credenciales incorrectas");
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar("Error al iniciar sesión: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade400,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildInputContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade100.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: child,
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: Colors.grey.shade600,
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: Container(
        margin: const EdgeInsets.only(right: 12, left: 16),
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
        ),
        child: Icon(icon, color: Colors.blue.shade600, size: 22),
      ),
      suffixIcon: suffixIcon,
      border: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      floatingLabelBehavior: FloatingLabelBehavior.never,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: size.height - MediaQuery.of(context).padding.top,
            ),
            child: Column(
              children: [
                SizedBox(height: size.height * 0.06),

                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.blue.shade600, Colors.purple.shade600],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.shade300.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/logoMms.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                Column(
                  children: [
                    Text(
                      "Bienvenido de nuevo",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.grey.shade900,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Inicia sesión para continuar",
                      style: TextStyle(
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 48),

                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildInputContainer(
                        child: TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.grey.shade900,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: _inputDecoration(
                            label: "Correo electrónico",
                            icon: Icons.email_rounded,
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.isEmpty ||
                                !value.contains('@')) {
                              return "Ingresa un correo válido";
                            }
                            return null;
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      _buildInputContainer(
                        child: TextFormField(
                          controller: _passwordCtrl,
                          obscureText: _obscurePassword,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.grey.shade900,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: _inputDecoration(
                            label: "Contraseña",
                            icon: Icons.lock_rounded,
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_rounded,
                                  color: Colors.grey.shade500,
                                  size: 22,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Ingresa tu contraseña";
                            }
                            if (value.length < 6) {
                              return "Mínimo 6 caracteres";
                            }
                            return null;
                          },
                        ),
                      ),

                      const SizedBox(height: 16),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.blue.shade600,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                          ),
                          child: Text(
                            "¿Olvidaste tu contraseña?",
                            style: TextStyle(
                              color: Colors.blue.shade600,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade600,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: Colors.blue.shade300.withOpacity(0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            disabledBackgroundColor: Colors.grey.shade400,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Text(
                                      "Ingresar",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_forward_rounded, size: 20),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: Colors.grey.shade400,
                              thickness: 1,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              "o",
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: Colors.grey.shade400,
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blue.shade600,
                            side: BorderSide(
                              color: Colors.blue.shade600,
                              width: 2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            backgroundColor: Colors.transparent,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.person_add_rounded, size: 20),
                              SizedBox(width: 8),
                              Text(
                                "Crear cuenta nueva",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
