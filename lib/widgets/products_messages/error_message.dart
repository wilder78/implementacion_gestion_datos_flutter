// widgets/products_messages/error_message.dart

import 'package:flutter/material.dart';

class ErrorMessage extends StatelessWidget {
  final String message;

  const ErrorMessage(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        "❌ Error: $message",
        style: const TextStyle(fontSize: 16, color: Colors.redAccent),
      ),
    );
  }
}
