import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../destination.dart';

class DestinationTile extends StatelessWidget {
  const DestinationTile(this.destination, {super.key});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text(destination.flag, style: const TextStyle(fontSize: 28)),
      title: Text(destination.name),
      subtitle: Text(destination.subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () =>
          Navigator.of(context)
              .pushNamed(Routes.destination, arguments: destination),
    );
  }
}
