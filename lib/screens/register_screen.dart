import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:implementacion_gestion_datos_flutter/widgets/register_users/register_header.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/register_users/register_text_field.dart';
import 'package:implementacion_gestion_datos_flutter/widgets/register_users/register_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  // URL de tu API
  final String _baseUrl = 'http://10.0.2.2:8080/api/users';

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final String nombre = nameController.text.trim();
      final String email = emailController.text.trim();
      final String password = passwordController.text.trim();

      final body = jsonEncode({
        "nombre": nombre,
        "email": email,
        "password": password,
        "idEstado": 1,
      });

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: body,
      );

      if (!mounted) return;

      if (response.statusCode == 201) {
        // Usuario creado
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Registro exitoso"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else if (response.statusCode == 409) {
        // Email ya registrado
        final data = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['error'] ?? "El email ya está registrado."),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        final data = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Error: ${data['error'] ?? 'No se pudo registrar.'}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Error al registrar: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Crear cuenta"),
        backgroundColor: Colors.deepOrange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const RegisterHeader(),
              const SizedBox(height: 20),
              RegisterTextField(
                controller: nameController,
                label: "Nombre completo",
                icon: Icons.person,
                validator: (value) =>
                    value == null || value.isEmpty ? "Ingresa tu nombre" : null,
              ),
              const SizedBox(height: 15),
              RegisterTextField(
                controller: emailController,
                label: "Correo electrónico",
                icon: Icons.email,
                validator: (value) {
                  if (value == null || value.isEmpty) return "Ingresa un correo válido";
                  if (!value.contains("@")) return "Correo inválido";
                  return null;
                },
              ),
              const SizedBox(height: 15),
              RegisterTextField(
                controller: passwordController,
                label: "Contraseña",
                icon: Icons.lock,
                obscure: _obscurePassword,
                validator: (value) =>
                    value != null && value.length < 4 ? "Debe tener al menos 4 caracteres" : null,
                toggleVisibility: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
              const SizedBox(height: 15),
              RegisterTextField(
                controller: confirmPasswordController,
                label: "Confirmar contraseña",
                icon: Icons.lock_outline,
                obscure: _obscureConfirm,
                validator: (value) {
                  if (value != passwordController.text) return "Las contraseñas no coinciden";
                  return null;
                },
                toggleVisibility: () {
                  setState(() => _obscureConfirm = !_obscureConfirm);
                },
              ),
              const SizedBox(height: 25),
              RegisterButton(
                isLoading: _isLoading,
                onPressed: _registerUser,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// class RegisterScreen extends StatefulWidget {
//   const RegisterScreen({super.key});

//   @override
//   State<RegisterScreen> createState() => _RegisterScreenState();
// }

// class _RegisterScreenState extends State<RegisterScreen> {
//   final _formKey = GlobalKey<FormState>();

//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   final TextEditingController confirmPasswordController =
//       TextEditingController();

//   bool _obscurePassword = true;
//   bool _obscureConfirm = true;
//   bool _isLoading = false;

//   // URL de tu API
//   final String _baseUrl = 'http://10.0.2.2:8080/api/users'; // para emulador Android

//   Future<void> _registerUser() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _isLoading = true);

//     try {
//       final String nombre = nameController.text.trim();
//       final String email = emailController.text.trim();
//       final String password = passwordController.text.trim();

//       final body = jsonEncode({
//         "nombre": nombre,
//         "email": email,
//         "password": password,
//         "idEstado": 1,   // igual que en Postman
//         // "idRol": 4,    // opcional si tu backend pone valor por defecto
//       });

//       final response = await http.post(
//         Uri.parse(_baseUrl),
//         headers: {
//           "Content-Type": "application/json",
//           "Accept": "application/json",
//         },
//         body: body,
//       );

//       if (!mounted) return;

//       if (response.statusCode == 201) {
//         // Usuario creado
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("✅ Registro exitoso"),
//             backgroundColor: Colors.green,
//           ),
//         );
//         Navigator.pop(context);
//       } else if (response.statusCode == 409) {
//         // Email ya registrado (según tu controlador)
//         final data = jsonDecode(response.body);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(data['error'] ?? "El email ya está registrado."),
//             backgroundColor: Colors.red,
//           ),
//         );
//       } else {
//         final data = jsonDecode(response.body);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text("❌ Error: ${data['error'] ?? 'No se pudo registrar.'}"),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("❌ Error al registrar: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   @override
//   void dispose() {
//     nameController.dispose();
//     emailController.dispose();
//     passwordController.dispose();
//     confirmPasswordController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Crear cuenta"),
//         backgroundColor: Colors.deepOrange,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20.0),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 "Regístrate",
//                 style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 20),
//               TextFormField(
//                 controller: nameController,
//                 decoration: const InputDecoration(
//                   labelText: "Nombre completo",
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.person),
//                 ),
//                 validator: (value) =>
//                     value == null || value.isEmpty ? "Ingresa tu nombre" : null,
//               ),
//               const SizedBox(height: 15),
//               TextFormField(
//                 controller: emailController,
//                 keyboardType: TextInputType.emailAddress,
//                 decoration: const InputDecoration(
//                   labelText: "Correo electrónico",
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.email),
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return "Ingresa un correo válido";
//                   }
//                   if (!value.contains("@")) {
//                     return "Correo inválido";
//                   }
//                   return null;
//                 },
//               ),
//               const SizedBox(height: 15),
//               TextFormField(
//                 controller: passwordController,
//                 obscureText: _obscurePassword,
//                 decoration: InputDecoration(
//                   labelText: "Contraseña",
//                   border: const OutlineInputBorder(),
//                   prefixIcon: const Icon(Icons.lock),
//                   suffixIcon: IconButton(
//                     icon: Icon(
//                       _obscurePassword
//                           ? Icons.visibility_outlined
//                           : Icons.visibility_off_outlined,
//                     ),
//                     onPressed: () {
//                       setState(() => _obscurePassword = !_obscurePassword);
//                     },
//                   ),
//                 ),
//                 validator: (value) => value != null && value.length < 4
//                     ? "Debe tener al menos 4 caracteres"
//                     : null,
//               ),
//               const SizedBox(height: 15),
//               TextFormField(
//                 controller: confirmPasswordController,
//                 obscureText: _obscureConfirm,
//                 decoration: InputDecoration(
//                   labelText: "Confirmar contraseña",
//                   border: const OutlineInputBorder(),
//                   prefixIcon: const Icon(Icons.lock_outline),
//                   suffixIcon: IconButton(
//                     icon: Icon(
//                       _obscureConfirm
//                           ? Icons.visibility_outlined
//                           : Icons.visibility_off_outlined,
//                     ),
//                     onPressed: () {
//                       setState(() => _obscureConfirm = !_obscureConfirm);
//                     },
//                   ),
//                 ),
//                 validator: (value) {
//                   if (value != passwordController.text) {
//                     return "Las contraseñas no coinciden";
//                   }
//                   return null;
//                 },
//               ),
//               const SizedBox(height: 25),
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _isLoading ? null : _registerUser,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.deepOrange,
//                     padding: const EdgeInsets.symmetric(vertical: 15),
//                     disabledBackgroundColor: Colors.grey,
//                   ),
//                   child: _isLoading
//                       ? const SizedBox(
//                           height: 20,
//                           width: 20,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor:
//                                 AlwaysStoppedAnimation<Color>(Colors.white),
//                           ),
//                         )
//                       : const Text(
//                           "Crear cuenta",
//                           style: TextStyle(fontSize: 18, color: Colors.white),
//                         ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

