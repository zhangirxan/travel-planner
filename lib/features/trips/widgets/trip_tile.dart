import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/routes.dart';
import '../../destinations/widgets/city_photo.dart';
import '../trip.dart';
import 'status_badge.dart';

// one trip as a card: photo, city, dates, budget, a coloured status
class TripTile extends StatelessWidget {
  const TripTile(this.trip, {super.key});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context).pushNamed(Routes.trip, arguments: trip),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CityPhoto.avatar(trip.place),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${trip.place.flag} ${trip.cityName}',
                      style: text.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${dateRange(trip.startDate, trip.endDate)} · '
                      '${nightsText(trip.nights)}',
                      style: muted,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(child: Text(money(trip.budget), style: muted)),
                        StatusBadge(trip.status),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
