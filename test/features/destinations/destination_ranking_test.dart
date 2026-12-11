import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/destinations/destination.dart';
import 'package:travel_planner/features/destinations/destination_ranking.dart';

Destination _d(int id, String name, {int? population, String code = 'PPL'}) =>
    Destination(
      id: id,
      name: name,
      latitude: 0,
      longitude: 0,
      population: population,
      featureCode: code,
    );

// what the real API answered for "istan" (shortened)
final _istan = [
  _d(1, 'Istanbul', population: 15701602, code: 'PPLA'),
  _d(2, 'Istán', population: 1461, code: 'PPLA3'),
  _d(3, 'Istaña'),
  _d(4, 'Korkuteli', population: 20465, code: 'PPLA2'), // alt-name match
  _d(5, 'Istanbul Airport', code: 'AIRP'),
  _d(6, 'İstanbulboğazı'),
];

void main() {
  test('istan: only Istanbul — no airport, villages or alt-name matches', () {
    final shown = rankDestinations('istan', _istan);

    expect(shown.map((d) => d.name), ['Istanbul']);
  });

  test('only small towns match: show them instead of nothing', () {
    final shown = rankDestinations('istan', [
      _d(2, 'Istán', population: 1461),
      _d(3, 'Istaña'),
    ]);

    expect(shown.map((d) => d.name), ['Istán', 'Istaña']); // by population
  });

  test('bigger city first', () {
    final shown = rankDestinations('almaty', [
      _d(1, 'Almaty', population: 800),
      _d(2, 'Almaty', population: 1977011, code: 'PPLA'),
      _d(3, 'Almaty Alagir peak', code: 'MT'),
    ]);

    expect(shown.single.population, 1977011);
  });

  test('case and accents do not matter', () {
    expect(foldName('İstanbul'), 'istanbul');
    expect(foldName('Istán'), 'istan');
    expect(foldName('Tōkyō'), 'tokyo');
  });

  test('saint petersburg: the big city by another name beats a village', () {
    final shown = rankDestinations('saint petersburg', [
      _d(1, 'St Petersburg', population: 5351935, code: 'PPLA'),
      _d(2, 'Saint Petersburg', population: 400),
    ]);

    expect(shown.map((d) => d.name), ['St Petersburg']);
  });
}
