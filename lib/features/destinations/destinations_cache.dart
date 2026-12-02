import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'destination.dart';

typedef CachedSearch = ({List<Destination> items, DateTime savedAt});

// last good result per search query, in Documents (Temporary can be wiped)
class DestinationsCache {
  const DestinationsCache();

  static const _maxQueries = 20;

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}destinations.json');
  }

  Future<Map<String, dynamic>> _readAll() async {
    final file = await _file();
    if (!await file.exists()) return {};
    try {
      return jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    } on FormatException {
      return {}; // broken file: act like there is no cache
    } on TypeError {
      return {};
    }
  }

  Future<void> save(String query, List<Destination> items) async {
    final all = await _readAll();
    all.remove(query); // re-insert so it becomes the newest
    all[query] = {
      'savedAt': DateTime.now().toIso8601String(),
      'items': [for (final d in items) d.toJson()],
    };
    while (all.length > _maxQueries) {
      all.remove(all.keys.first);
    }
    await (await _file()).writeAsString(jsonEncode(all));
  }

  // null = this query was never answered online
  Future<CachedSearch?> load(String query) async {
    final entry = (await _readAll())[query];
    if (entry is! Map<String, dynamic>) return null;
    try {
      return (
        items: [
          for (final d in entry['items'] as List<dynamic>)
            Destination.fromJson(d as Map<String, dynamic>),
        ],
        savedAt: DateTime.parse(entry['savedAt'] as String),
      );
    } on TypeError {
      return null;
    } on FormatException {
      return null;
    }
  }
}
