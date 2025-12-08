import 'package:flutter/material.dart';

class RegisterHeader extends StatelessWidget {
  const RegisterHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      "Regístrate",
      style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
    );
  }
}
