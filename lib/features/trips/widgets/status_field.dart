import 'package:flutter/material.dart';

import '../trip_status.dart';

class StatusField extends StatelessWidget {
  const StatusField({super.key, required this.value, required this.onChanged});

  final TripStatus value;
  final ValueChanged<TripStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<TripStatus>(
      initialValue: value,
      decoration: const InputDecoration(labelText: 'Status'),
      items: [
        for (final s in TripStatus.values)
          DropdownMenuItem(value: s, child: Text(s.label)),
      ],
      onChanged: (s) {
        if (s != null) onChanged(s);
      },
    );
  }
}
