import 'package:flutter/material.dart';

import '../../trips/trip.dart';
import '../../trips/widgets/trip_tile.dart';

// my trips to the city on this screen (the join from TripsModel.tripsFor)
class TripsHere extends StatelessWidget {
  const TripsHere(this.trips, {super.key});

  final List<Trip> trips;

  @override
  Widget build(BuildContext context) {
    if (trips.isEmpty) {
      return const ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 4),
        leading: Icon(Icons.luggage_outlined),
        title: Text('No trips here yet'),
        subtitle: Text('Tap “Plan a trip” to add one'),
      );
    }
    // the same cards as on the Trips tab
    return Column(children: [for (final t in trips) TripTile(t)]);
  }
}
