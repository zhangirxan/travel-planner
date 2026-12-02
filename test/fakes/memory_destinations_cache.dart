import 'package:travel_planner/features/destinations/destination.dart';
import 'package:travel_planner/features/destinations/destinations_cache.dart';

// no disk in unit tests: the "file" is a map
class MemoryDestinationsCache extends DestinationsCache {
  MemoryDestinationsCache();

  final saved = <String, CachedSearch>{};

  @override
  Future<void> save(String query, List<Destination> items) async =>
      saved[query] = (items: items, savedAt: DateTime(2026, 12, 1, 10));

  @override
  Future<CachedSearch?> load(String query) async => saved[query];
}
