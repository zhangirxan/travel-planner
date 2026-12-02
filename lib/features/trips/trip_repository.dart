import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';

abstract interface class TripRepository {
  Future<List<Trip>> getAll();
  Future<Trip> getById(String id);
  Future<Trip> create(Trip draft);
  Future<Trip> update(Trip trip);
  Future<void> delete(String id);
}

// my trips on MockAPI: real GET / POST / PUT / DELETE with real 404s
class HttpTripRepository implements TripRepository {
  HttpTripRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Trip>> getAll() async {
    final json = await _api.get(_api.uri('/trips'));
    return _parse('trips', () {
      return [
        for (final t in json as List<dynamic>)
          Trip.fromJson(t as Map<String, dynamic>),
      ];
    });
  }

  @override
  Future<Trip> getById(String id) async {
    final json = await _api.get(_api.uri('/trips/$id'));
    return _parse(
      'trips/$id',
      () => Trip.fromJson(json as Map<String, dynamic>),
    );
  }

  // 201, the answer has the id the server gave
  @override
  Future<Trip> create(Trip draft) async {
    final json = await _api.post(_api.uri('/trips'), draft.toJson());
    return _parse(
      'POST trips',
      () => Trip.fromJson(json as Map<String, dynamic>),
    );
  }

  @override
  Future<Trip> update(Trip trip) async {
    final id = trip.id;
    if (id == null) throw const BadResponseException('update: trip has no id');
    final json = await _api.put(_api.uri('/trips/$id'), trip.toJson());
    return _parse(
      'PUT trips/$id',
      () => Trip.fromJson(json as Map<String, dynamic>),
    );
  }

  @override
  Future<void> delete(String id) => _api.delete(_api.uri('/trips/$id'));

  T _parse<T>(String what, T Function() read) {
    try {
      return read();
    } on TypeError catch (e) {
      throw BadResponseException('$what: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$what: ${e.message}');
    }
  }
}
