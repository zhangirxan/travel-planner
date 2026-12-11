import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../confirm_delete.dart';
import '../trip.dart';
import '../trips_model.dart';
import 'trip_tile.dart';

// swipe to delete (asks first); two columns from 600 px
class TripsList extends StatelessWidget {
  const TripsList(this.trips, {super.key});

  final List<Trip> trips;

  Future<bool> _delete(BuildContext context, Trip trip) async {
    if (!await confirmDelete(context, trip)) return false;
    if (!context.mounted) return false;
    try {
      await context.read<TripsModel>().remove(trip);
      return true;
    } on ApiException {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete, try again')),
        );
      }
      return false; // the tile stays, the list follows the server
    }
  }

  Widget _item(BuildContext context, Trip trip) => Dismissible(
    key: ValueKey(trip.id),
    direction: DismissDirection.endToStart,
    background: Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: const Icon(Icons.delete_outline),
    ),
    confirmDismiss: (_) => _delete(context, trip),
    child: TripTile(trip),
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 150, // a TripTile card: 3 lines + padding
            ),
            itemCount: trips.length,
            itemBuilder: (context, i) => _item(context, trips[i]),
          );
        }
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 6),
          itemCount: trips.length,
          itemBuilder: (context, i) => _item(context, trips[i]),
        );
      },
    );
  }
}
