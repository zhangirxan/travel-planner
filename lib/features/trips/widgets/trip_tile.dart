import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/routes.dart';
import '../trip.dart';

class TripTile extends StatelessWidget {
  const TripTile(this.trip, {super.key});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(child: Text(trip.place.flag)),
      title: Text('${trip.cityName}, ${trip.country}'),
      subtitle: Text(
        '${ymd(trip.startDate)} · ${trip.nights} nights · ${money(trip.budget)}',
      ),
      trailing: Text(trip.status.label),
      onTap: () =>
          Navigator.of(context).pushNamed(Routes.trip, arguments: trip),
    );
  }
}
