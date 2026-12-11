import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'destination.dart';

// a picture of the city: the photo from its Wikipedia article. null = no photo
abstract interface class PhotoRepository {
  Future<String?> photoFor(Destination place);
}

// en.wikipedia.org/api/rest_v1/page/summary/<title>, public, no key
class WikipediaPhotoRepository implements PhotoRepository {
  WikipediaPhotoRepository(this._wiki);

  final ApiClient _wiki;
  // one request per city per app run, the tile and the detail screen share it
  final _found = <int, Future<String?>>{};

  @override
  Future<String?> photoFor(Destination place) =>
      _found.putIfAbsent(place.id, () => _find(place));

  Future<String?> _find(Destination place) async {
    for (final title in photoTitles(place)) {
      try {
        final json = await _wiki.get(_wiki.uri('/page/summary/$title'));
        if (photoUrl(json) case final url?) return url;
      } on NotFoundException {
        continue; // no such article, try a plainer title
      } on ApiException {
        _found.remove(place.id)?.ignore(); // offline: ask again next time
        return null;
      }
    }
    return null;
  }
}

// "Moscow, Idaho" before "Moscow": a plain name is the most famous city with it
List<String> photoTitles(Destination d) => {
  if (d.region case final r? when r.isNotEmpty && r != d.name) '${d.name}, $r',
  if (d.country case final c? when c.isNotEmpty) '${d.name}, $c',
  d.name,
}.toList();

// "disambiguation" = a list of places with this name, its picture is random
String? photoUrl(Object? json) {
  if (json is! Map<String, dynamic> || json['type'] != 'standard') return null;
  final thumb = json['thumbnail'];
  return thumb is Map<String, dynamic> ? thumb['source'] as String? : null;
}

// the API gives a 330 px thumbnail; Wikimedia also keeps a 960 px one
String largePhoto(String url) => url.replaceFirst('/330px-', '/960px-');

// fakes and tests: no network, the flag stays
class NoPhotoRepository implements PhotoRepository {
  const NoPhotoRepository();

  @override
  Future<String?> photoFor(Destination place) async => null;
}
