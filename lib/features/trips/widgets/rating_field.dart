import 'package:flutter/material.dart';

// 1..5 stars or none, shown only for a Done trip
class RatingField extends StatelessWidget {
  const RatingField({super.key, required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int?>(
      initialValue: value,
      decoration: const InputDecoration(labelText: 'How was it?'),
      items: [
        const DropdownMenuItem(value: null, child: Text('No rating')),
        for (var r = 1; r <= 5; r++)
          DropdownMenuItem(value: r, child: Text('★' * r)),
      ],
      onChanged: onChanged,
    );
  }
}
