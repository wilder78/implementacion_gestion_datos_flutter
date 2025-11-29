import 'package:flutter/material.dart';
import 'custom_input_container.dart';

class LoginForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl;
  final TextEditingController passwordCtrl;
  final bool isLoading;
  final bool obscurePassword;
  final VoidCallback onLogin;
  final VoidCallback onTogglePassword;

  const LoginForm({
    super.key,
    required this.formKey,
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.isLoading,
    required this.obscurePassword,
    required this.onLogin,
    required this.onTogglePassword,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Form(
      key: formKey,
      child: Column(
        children: [
          // Campo de email
          CustomInputContainer(
            child: TextFormField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.grey.shade900,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                labelText: "Correo electrónico",
                prefixIcon: Icon(Icons.email_rounded, color: Colors.blue.shade600),
                border: InputBorder.none,
              ),
              validator: (value) {
                if (value == null || value.isEmpty || !value.contains('@')) {
                  return "Ingresa un correo válido";
                }
                return null;
              },
            ),
          ),

          const SizedBox(height: 20),

          // Campo de contraseña
          CustomInputContainer(
            child: TextFormField(
              controller: passwordCtrl,
              obscureText: obscurePassword,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.grey.shade900,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                labelText: "Contraseña",
                prefixIcon: Icon(Icons.lock_rounded, color: Colors.blue.shade600),
                suffixIcon: IconButton(
                  icon: Icon(
                    obscurePassword ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                    color: Colors.grey.shade500,
                  ),
                  onPressed: onTogglePassword,
                ),
                border: InputBorder.none,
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

          const SizedBox(height: 32),

          // Botón de login
          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              onPressed: isLoading ? null : onLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Ingresar"),
            ),
          ),
        ],
      ),
    );
  }
}
