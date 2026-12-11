import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/features/destinations/destination.dart';
import 'package:travel_planner/features/destinations/photo_repository.dart';

import '../../fakes/memory_secure_store.dart';

const _idaho = Destination(
  id: 5601538,
  name: 'Moscow',
  latitude: 46.73,
  longitude: -117,
  country: 'United States',
  region: 'Idaho',
);

String _summary(String type, [String? thumb]) =>
    '{"type":"$type"${thumb == null ? '' : ',"thumbnail":{"source":"$thumb"}'}}';

void main() {
  test('titles: "name, region" first, the plain name last', () {
    expect(photoTitles(_idaho), [
      'Moscow, Idaho',
      'Moscow, United States',
      'Moscow',
    ]);
  });

  test(
    '404 for the first title -> the next one; no token to Wikipedia',
    () async {
      final asked = <String>[];
      String? auth;
      final repo = WikipediaPhotoRepository(
        ApiClient(
          MemorySecureStore('secret'),
          host: 'wiki.test',
          basePath: '/api/rest_v1',
          client: MockClient((req) async {
            asked.add(Uri.decodeComponent(req.url.pathSegments.last));
            auth = req.headers['Authorization'];
            return asked.length == 1
                ? http.Response('{}', 404)
                : http.Response(
                    _summary('standard', 'https://img/330px-a.jpg'),
                    200,
                  );
          }),
        ),
      );

      expect(await repo.photoFor(_idaho), 'https://img/330px-a.jpg');
      expect(asked, ['Moscow, Idaho', 'Moscow, United States']);
      expect(auth, isNull);
    },
  );

  test('a disambiguation page or no thumbnail -> no photo', () {
    expect(photoUrl(_summary('disambiguation', 'https://img/x.jpg')), isNull);
    expect(photoUrl(_summary('standard')), isNull);
  });

  test('the 330 px thumbnail -> the 960 px one', () {
    expect(
      largePhoto('https://t/a/330px-City.jpg'),
      'https://t/a/960px-City.jpg',
    );
  });
}
