import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/widgets/info_row.dart';
import '../trip.dart';
import '../trip_status.dart';
import 'status_badge.dart';

// the top card of a trip: when, how long, money, status, rating
class TripFacts extends StatelessWidget {
  const TripFacts(this.trip, {super.key});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final t = trip;
    final perNight = t.nights > 0
        ? ' · ${money(t.budget / t.nights)} a night'
        : '';
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            InfoRow(
              icon: Icons.date_range,
              title: dateRange(t.startDate, t.endDate),
              caption:
                  '${nightsText(t.nights)} · ${whenText(t.startDate, t.endDate, DateTime.now())}',
            ),
            InfoRow(
              icon: Icons.account_balance_wallet_outlined,
              title: money(t.budget),
              caption: 'Budget$perNight',
            ),
            InfoRow(
              icon: Icons.flag_outlined,
              title: t.country,
              caption: 'Status',
              trailing: StatusBadge(t.status),
            ),
            if ((t.status, t.rating) case (TripStatus.done, final r?))
              InfoRow(
                icon: Icons.star_outline,
                title: '★' * r + '☆' * (5 - r),
                caption: 'How it was',
              ),
          ],
        ),
      ),
    );
  }
}

// the notes, on a card of their own
class TripNotes extends StatelessWidget {
  const TripNotes(this.notes, {super.key});

  final String notes;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.sticky_note_2_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(notes, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    ),
  );
}
