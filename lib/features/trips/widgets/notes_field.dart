import 'package:flutter/material.dart';

import '../trip_validators.dart';

class NotesField extends StatelessWidget {
  const NotesField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(labelText: 'Notes'),
      maxLines: 3,
      textInputAction: TextInputAction.done,
      validator: validateNotes,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    );
  }
}
