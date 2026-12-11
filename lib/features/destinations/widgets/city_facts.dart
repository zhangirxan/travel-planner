import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/widgets/info_row.dart';
import '../destination.dart';

// the top card of a city: where, how many people, time zone, the map
class CityFacts extends StatelessWidget {
  const CityFacts(this.city, {super.key, required this.onOpenMap});

  final Destination city;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final d = city;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            InfoRow(
              icon: Icons.place_outlined,
              title: d.subtitle,
              caption: 'Region, country',
            ),
            if (d.population case final p?)
              InfoRow(
                icon: Icons.groups_outlined,
                title: people(p),
                caption: 'People live here',
              ),
            if (d.timezone case final tz?)
              InfoRow(icon: Icons.schedule, title: tz, caption: 'Time zone'),
            InfoRow(
              icon: Icons.map_outlined,
              title: 'Open the map',
              caption: 'OpenStreetMap',
              trailing: IconButton(
                tooltip: 'Open the map',
                icon: const Icon(Icons.open_in_new),
                onPressed: onOpenMap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
