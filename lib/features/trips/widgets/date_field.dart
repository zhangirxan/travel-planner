import 'package:flutter/material.dart';

// a readOnly field that opens a date picker; the form owns the date
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    required this.onTap,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final String? Function() validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(labelText: label, suffixIcon: Icon(icon)),
      onTap: onTap,
      validator: (_) => validator(),
    );
  }
}
