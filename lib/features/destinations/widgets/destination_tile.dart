import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../destination.dart';
import 'city_photo.dart';

class DestinationTile extends StatelessWidget {
  const DestinationTile(this.destination, {super.key});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CityPhoto.avatar(destination),
      title: Text(destination.name),
      subtitle: Text(destination.subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () =>
          Navigator.of(context)
              .pushNamed(Routes.destination, arguments: destination),
    );
  }
}
