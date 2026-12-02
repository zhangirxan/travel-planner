import 'package:flutter/material.dart';

// disabled with a small spinner while the request is out:
// a double tap sends one request
class SaveButton extends StatelessWidget {
  const SaveButton({
    super.key,
    required this.busy,
    required this.onPressed,
    this.label = 'Save',
  });

  final bool busy;
  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    );
  }
}
