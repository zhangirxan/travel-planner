import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/destinations/destination.dart';
import 'package:travel_planner/features/destinations/photo_repository.dart';
import 'package:travel_planner/features/destinations/widgets/city_photo.dart';

// remembers which cities were asked, has no photos
class _AskedPhotos implements PhotoRepository {
  final asked = <String>[];

  @override
  Future<String?> photoFor(Destination place) async {
    asked.add(place.name);
    return null;
  }
}

Destination _city(int id, String name) =>
    Destination(id: id, name: name, latitude: 0, longitude: 0);

void main() {
  testWidgets('a reused tile asks for the new city, not the old photo', (
    tester,
  ) async {
    final photos = _AskedPhotos();
    Widget tile(Destination d) => Provider<PhotoRepository?>.value(
      value: photos,
      child: MaterialApp(home: CityPhoto.avatar(d)),
    );

    await tester.pumpWidget(tile(_city(1, 'Almaty')));
    // same place in the tree, another city: what a new search or filter does
    await tester.pumpWidget(tile(_city(2, 'Tokyo')));

    expect(photos.asked, ['Almaty', 'Tokyo']);
  });
}
