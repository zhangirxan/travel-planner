import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/routes.dart';
import '../../destinations/widgets/city_photo.dart';
import '../trip.dart';

// the countdown on Explore: the nearest trip over its city photo
class NextTripCard extends StatelessWidget {
  const NextTripCard(this.trip, {super.key});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final when = whenText(trip.startDate, trip.endDate, DateTime.now());
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context).pushNamed(Routes.trip, arguments: trip),
        child: SizedBox(
          height: 170,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CityPhoto.cover(trip.place),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black87],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'NEXT TRIP',
                      style: text.labelSmall?.copyWith(
                        color: Colors.white70,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      '${trip.place.flag} ${trip.cityName}',
                      style: text.headlineSmall?.copyWith(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$when · ${dateRange(trip.startDate, trip.endDate)}',
                      style: text.bodyMedium?.copyWith(color: Colors.white),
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
