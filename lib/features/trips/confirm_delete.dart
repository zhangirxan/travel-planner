import 'package:flutter/material.dart';

import 'trip.dart';

// every destructive action asks first; Back / tap outside = no
Future<bool> confirmDelete(BuildContext context, Trip trip) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete trip?'),
      content: Text(
        '${trip.cityName}, ${trip.nights} nights. This can\'t be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return yes ?? false;
}
