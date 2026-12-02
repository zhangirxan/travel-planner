import 'package:flutter/material.dart';

import '../destination.dart';
import 'destination_card.dart';
import 'destination_tile.dart';

// a list on a phone, a grid from 600 px (tablet, landscape)
class DestinationsList extends StatelessWidget {
  const DestinationsList(this.items, {super.key});

  final List<Destination> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.3,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) => DestinationCard(items[i]),
          );
        }
        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (_, i) => DestinationTile(items[i]),
        );
      },
    );
  }
}
