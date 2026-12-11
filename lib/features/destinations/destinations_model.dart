import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'destination.dart';
import 'destination_ranking.dart';
import 'destination_repository.dart';
import 'forecast.dart';

// search-as-you-type against the API's own query, with a debounce
class DestinationsModel extends ChangeNotifier {
  DestinationsModel(
    this._repo, {
    this.debounce = const Duration(milliseconds: 400),
  });

  final DestinationRepository _repo;
  final Duration debounce;

  String query = '';
  List<Destination> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;
  DateTime? savedAt;

  Timer? _timer;
  int _request = 0; // only the newest answer is allowed to land

  // called on every keystroke; the request goes out when typing stops
  void onQueryChanged(String text) {
    _timer?.cancel();
    _timer = Timer(debounce, () => search(text));
  }

  Future<void> search(String text) async {
    _timer?.cancel();
    query = text.trim();
    final id = ++_request;
    if (query.isEmpty) {
      items = const [];
      error = null;
      loading = false;
      fromCache = false;
      notifyListeners();
      return;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      final r = await _repo.search(query);
      if (id != _request) return; // a newer search started meanwhile
      // the API's raw matches are noisy; keep towns that start with the query
      items = rankDestinations(query, r.items);
      fromCache = r.fromCache;
      savedAt = r.savedAt;
    } on ApiException catch (e) {
      if (id != _request) return;
      error = e;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> retry() => search(query);

  // the detail screen keeps this Future in a field, not in build
  Future<Forecast> forecastFor(
    Destination d, {
    bool fahrenheit = false,
    ({DateTime from, DateTime to})? days,
  }) => _repo.forecast(d, fahrenheit: fahrenheit, days: days);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
