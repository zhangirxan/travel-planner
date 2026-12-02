import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';
import 'trip_status.dart';

// in-memory trips that behave like the server: ids, 404s, failures on demand
class FakeTripRepository implements TripRepository {
  FakeTripRepository({
    this.fail = false,
    this.delay = Duration.zero,
    List<Trip>? seed,
  }) : _trips = [...(seed ?? _seed)];

  final bool fail;
  final Duration delay;
  final List<Trip> _trips;
  int _nextId = 100;

  static final _seed = [
    Trip(
      id: '1',
      cityId: 745044,
      cityName: 'Istanbul',
      country: 'Turkey',
      countryCode: 'TR',
      latitude: 41.01384,
      longitude: 28.94966,
      startDate: DateTime(2027, 3, 20),
      endDate: DateTime(2027, 3, 26),
      budget: 450000,
      notes: 'Nauryz holidays',
    ),
    Trip(
      id: '2',
      cityId: 1526273,
      cityName: 'Astana',
      country: 'Kazakhstan',
      countryCode: 'KZ',
      latitude: 51.1801,
      longitude: 71.44598,
      startDate: DateTime(2026, 9, 1),
      endDate: DateTime(2026, 9, 4),
      budget: 120000,
      rating: 4,
      status: TripStatus.done,
    ),
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<List<Trip>> getAll() async {
    await _wait();
    return List.unmodifiable(_trips);
  }

  @override
  Future<Trip> getById(String id) async {
    await _wait();
    return _trips.firstWhere(
      (t) => t.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<Trip> create(Trip draft) async {
    await _wait();
    final saved = draft.copyWith(id: '${_nextId++}');
    _trips.add(saved);
    return saved;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await _wait();
    final i = _trips.indexWhere((t) => t.id == trip.id);
    if (i < 0) throw const NotFoundException();
    _trips[i] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    final before = _trips.length;
    _trips.removeWhere((t) => t.id == id);
    if (_trips.length == before) throw const NotFoundException();
  }
}
