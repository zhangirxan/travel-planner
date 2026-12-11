import 'destination.dart';

// Open-Meteo matches loosely: "istan" also brings villages, airports, mountains,
// parks and places that only match by an alternative name. This keeps what a
// traveller means.
List<Destination> rankDestinations(String query, List<Destination> found) {
  final q = foldName(query.trim());
  final towns = [
    for (final d in found)
      if (d.isTown && foldName(d.name).startsWith(q)) d,
  ];
  final big = [
    for (final d in towns)
      if ((d.population ?? 0) >= minPopulation) d,
  ];
  // only small places match (a resort, a village): show them rather than nothing
  final shown = big.isNotEmpty ? big : towns;
  return shown
    ..sort((a, b) => (b.population ?? 0).compareTo(a.population ?? 0));
}

const minPopulation = 5000;

// "İstanbul" and "istanbul", "Istán" and "istan" compare equal
String foldName(String s) {
  final out = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    out.write(_plain[ch] ?? ch);
  }
  return out.toString();
}

const _plain = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', 'ā': 'a',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i', 'ı': 'i',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ō': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u',
  'ç': 'c', 'ş': 's', 'ș': 's', 'ţ': 't', 'ț': 't', 'ğ': 'g', 'ñ': 'n',
  '̇': '', // the dot that "İ".toLowerCase() leaves behind
};
