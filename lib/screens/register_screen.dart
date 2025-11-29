import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  // ✅ FUNCIÓN CORREGIDA: Obtiene el archivo users.json
  Future<File> _getLocalFile() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = directory.path;
    final File localFile = File('$path/users.json');

    // Copia inicial desde assets si no existe
    if (!await localFile.exists()) {
      try {
        // ✅ CORRECCIÓN: Usar rootBundle en lugar de DefaultAssetBundle.of(context)
        final String data = await rootBundle.loadString('assets/data/users.json');
        await localFile.writeAsString(data);
        print('✅ Archivo users.json creado desde assets');
      } catch (e) {
        // Si no existe el archivo en assets, crear uno vacío
        print('⚠️ No se encontró assets/data/users.json, creando archivo vacío');
        await localFile.writeAsString('[]');
      }
    }

    return localFile;
  }

  // ✅ FUNCIÓN MEJORADA: Registrar nuevo usuario
  Future<void> _registerUser() async {
    // Validar formulario
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Mostrar indicador de carga
    setState(() => _isLoading = true);

    try {
      final String name = nameController.text.trim();
      final String email = emailController.text.trim();
      final String password = passwordController.text.trim();

      // Obtener archivo
      final File file = await _getLocalFile();

      // Leer usuarios existentes
      List<dynamic> users = [];
      try {
        final String contents = await file.readAsString();
        if (contents.isNotEmpty) {
          users = json.decode(contents);
        }
      } catch (e) {
        print('⚠️ Error al leer archivo: $e');
        users = [];
      }

      // Validar si el email ya existe
      if (users.any((u) => u['email'] == email)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("❌ El correo ya está registrado"),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Crear id automático
      final String newId = "user_${(users.length + 1).toString().padLeft(3, '0')}";

      // Nuevo usuario
      final newUser = {
        "id": newId,
        "nombre": name,
        "email": email,
        "password": password,
      };

      users.add(newUser);

      // Guardar archivo con formato bonito
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(users),
      );

      print('✅ Usuario registrado: $newId - $email');

      // Mostrar mensaje de éxito
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Registro exitoso"),
            backgroundColor: Colors.green,
          ),
        );

        // Volver a la pantalla anterior
        Navigator.pop(context);
      }
    } catch (e) {
      print('❌ Error al registrar usuario: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Error al registrar: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      // Ocultar indicador de carga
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Regístrate",
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Nombre
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Nombre completo",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Ingresa tu nombre" : null,
              ),
              const SizedBox(height: 15),

              // Email
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Correo electrónico",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Ingresa un correo válido";
                  }
                  if (!value.contains("@")) {
                    return "Correo inválido";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              // Contraseña
              TextFormField(
                controller: passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: "Contraseña",
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                validator: (value) =>
                    value!.length < 4 ? "Debe tener al menos 4 caracteres" : null,
              ),
              const SizedBox(height: 15),

              // Confirmar contraseña
              TextFormField(
                controller: confirmPasswordController,
                obscureText: _obscureConfirm,
                decoration: InputDecoration(
                  labelText: "Confirmar contraseña",
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() => _obscureConfirm = !_obscureConfirm);
                    },
                  ),
                ),
                validator: (value) {
                  if (value != passwordController.text) {
                    return "Las contraseñas no coinciden";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 25),

              // Botón registrar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _registerUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    disabledBackgroundColor: Colors.grey,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          "Crear cuenta",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}