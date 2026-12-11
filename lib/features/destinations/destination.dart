// one city from the Open-Meteo geocoding search
class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.country,
    this.countryCode,
    this.region,
    this.population,
    this.timezone,
    this.featureCode,
  });

  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String? country; // missing for some places (seas, disputed areas)
  final String? countryCode;
  final String? region; // admin1
  final int? population; // missing for small towns
  final String? timezone;
  // GeoNames kind of place: PPL* = a town or city, AIRP = airport, MT = mountain…
  final String? featureCode;

  // null (my fakes, old cache) counts as a town
  bool get isTown => featureCode?.startsWith('PPL') ?? true;

  // "KZ" -> 🇰🇿, two regional indicator letters
  String get flag {
    final code = countryCode;
    if (code == null || code.length != 2) return '🏳';
    return String.fromCharCodes(
      code.toUpperCase().codeUnits.map((c) => 0x1F1E6 + c - 0x41),
    );
  }

  String get subtitle => [
    region,
    country,
  ].whereType<String>().where((s) => s.isNotEmpty).join(', ');

  factory Destination.fromJson(Map<String, dynamic> json) => Destination(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    country: json['country'] as String?,
    countryCode: json['country_code'] as String?,
    region: json['admin1'] as String?,
    population: (json['population'] as num?)?.toInt(),
    timezone: json['timezone'] as String?,
    featureCode: json['feature_code'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
    'country': country,
    'country_code': countryCode,
    'admin1': region,
    'population': population,
    'timezone': timezone,
    'feature_code': featureCode,
  };

  @override
  bool operator ==(Object other) => other is Destination && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Destination($id, $name)';
}
