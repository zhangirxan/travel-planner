import 'package:flutter/material.dart';

import '../trip_status.dart';

// a coloured pill: Planned / Booked / Done
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final TripStatus status;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (status) {
      TripStatus.planned => (
        c.surfaceContainerHighest,
        c.onSurfaceVariant,
        Icons.edit_calendar,
      ),
      TripStatus.booked => (
        c.primaryContainer,
        c.onPrimaryContainer,
        Icons.confirmation_number_outlined,
      ),
      TripStatus.done => (
        c.tertiaryContainer,
        c.onTertiaryContainer,
        Icons.check_circle_outline,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}
