import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../destination.dart';

// the grid version of DestinationTile, for wide screens
class DestinationCard extends StatelessWidget {
  const DestinationCard(this.destination, {super.key});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context)
                .pushNamed(Routes.destination, arguments: destination),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(destination.flag, style: const TextStyle(fontSize: 32)),
              const SizedBox(height: 8),
              Text(destination.name, style: text.titleMedium, maxLines: 1),
              Text(
                destination.subtitle,
                style: text.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
