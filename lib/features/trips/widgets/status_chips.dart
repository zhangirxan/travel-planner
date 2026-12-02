import 'package:flutter/material.dart';

import '../trip_status.dart';

// All / Planned / Booked / Done; the filtering itself is in TripsModel
class StatusChips extends StatelessWidget {
  const StatusChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final TripStatus? selected;
  final ValueChanged<TripStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final s in TripStatus.values) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(s.label),
              selected: selected == s,
              onSelected: (_) => onSelected(s),
            ),
          ],
        ],
      ),
    );
  }
}
