import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/routes.dart';
import '../../trips/trip.dart';

// my trips to the city on this screen (the join from TripsModel.tripsFor)
class TripsHere extends StatelessWidget {
  const TripsHere(this.trips, {super.key});

  final List<Trip> trips;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          trips.isEmpty
              ? 'No trips here yet'
              : 'Your trips here: ${trips.length}',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        for (final t in trips)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.luggage_outlined),
            title: Text('${t.nights} nights · ${t.status.label}'),
            subtitle: Text(ymd(t.startDate)),
            onTap: () =>
                Navigator.of(context).pushNamed(Routes.trip, arguments: t),
          ),
      ],
    );
  }
}
