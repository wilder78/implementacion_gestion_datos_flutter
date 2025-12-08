// lib/widgets/login/email_field.dart
import 'package:flutter/material.dart';

class EmailField extends StatelessWidget {
  final TextEditingController controller;
  final InputDecoration decoration;
  const EmailField({super.key, required this.controller, required this.decoration});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      decoration: decoration,
      validator: (value) {
        if (value == null || value.isEmpty || !value.contains('@')) {
          return "Ingresa un correo válido";
        }
        return null;
      },
    );
  }
}
