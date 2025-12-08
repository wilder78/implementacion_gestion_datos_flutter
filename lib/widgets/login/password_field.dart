// lib/widgets/login/password_field.dart
import 'package:flutter/material.dart';

class PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final bool obscureText;
  final VoidCallback onToggle;
  final InputDecoration decoration;

  const PasswordField({
    super.key,
    required this.controller,
    required this.obscureText,
    required this.onToggle,
    required this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      decoration: decoration.copyWith(
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_rounded : Icons.visibility_off_rounded,
          ),
          onPressed: onToggle,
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
    );
  }
}
