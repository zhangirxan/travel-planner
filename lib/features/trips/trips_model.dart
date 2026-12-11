import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';
import 'trip_status.dart';

class TripsModel extends ChangeNotifier {
  TripsModel(
    this._repo, {
    DateTime Function()? clock,
    this.filter,
    this.onFilterChanged,
  }) : _clock = clock ?? DateTime.now;

  final TripRepository _repo;
  final DateTime Function() _clock; // tests pass a fixed date

  List<Trip> items = const [];
  ApiException? error;
  bool loading = false;
  TripStatus? filter; // null = all
  // main.dart saves it to prefs: the next launch opens with the same chip
  final void Function(TripStatus?)? onFilterChanged;

  // what the list shows: filtered, sorted by start date, a new list each time
  List<Trip> get visible {
    final list = [
      for (final t in items)
        if (filter == null || t.status == filter) t,
    ];
    list.sort((a, b) => a.startDate.compareTo(b.startDate));
    return list;
  }

  // for the badge on the "My trips" tab
  int get upcomingCount => items.where((t) => t.isUpcoming(_clock())).length;

  // the nearest trip that isn't over: the countdown card on Explore
  Trip? get next {
    final ahead = [
      for (final t in items)
        if (t.isAhead(_clock())) t,
    ]..sort((a, b) => a.startDate.compareTo(b.startDate));
    return ahead.firstOrNull;
  }

  // the join: trips of mine for one city from the catalogue
  List<Trip> tripsFor(int cityId) => [
    for (final t in items)
      if (t.cityId == cityId) t,
  ];

  void setFilter(TripStatus? status) {
    filter = status;
    notifyListeners();
    onFilterChanged?.call(status);
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repo.getAll();
    } on ApiException catch (e) {
      error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // create or update; the list takes the server's answer, not my draft.
  // errors go up to the form, it shows the message
  Future<Trip> save(Trip trip) async {
    final saved = trip.id == null
        ? await _repo.create(trip)
        : await _repo.update(trip);
    items = [
      for (final t in items)
        if (t.id != saved.id) t,
      saved,
    ];
    notifyListeners();
    return saved;
  }

  Future<void> remove(Trip trip) async {
    final id = trip.id;
    if (id == null) return;
    await _repo.delete(id);
    items = [
      for (final t in items)
        if (t.id != id) t,
    ];
    notifyListeners();
  }
}
