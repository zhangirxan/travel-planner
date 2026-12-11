import '../destinations/destination.dart';
import 'trip_extras.dart';
import 'trip_status.dart';

// one trip of mine, stored on MockAPI
class Trip {
  const Trip({
    this.id,
    required this.cityId,
    required this.cityName,
    required this.country,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.startDate,
    required this.endDate,
    required this.budget,
    this.notes,
    this.rating,
    this.status = TripStatus.planned,
    this.checklist = const [],
    this.expenses = const [],
  });

  // a new trip for a city found in the search
  factory Trip.draft(Destination d, {required DateTime start}) => Trip(
    cityId: d.id,
    cityName: d.name,
    country: d.country ?? '',
    countryCode: d.countryCode ?? '',
    latitude: d.latitude,
    longitude: d.longitude,
    startDate: start,
    endDate: start.add(const Duration(days: 3)),
    budget: 0,
  );

  final String? id; // null until the server gives one
  final int cityId;
  final String cityName;
  final String country;
  final String countryCode;
  final double latitude;
  final double longitude;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final String? notes;
  final int? rating; // 1..5, only after the trip
  final TripStatus status;
  final List<ChecklistItem> checklist;
  final List<Expense> expenses;

  double get spent => expenses.fold(0, (sum, e) => sum + e.amount);

  int get nights => endDate.difference(startDate).inDays;

  // the city of this trip as a catalogue item, to ask for its weather
  Destination get place => Destination(
    id: cityId,
    name: cityName,
    latitude: latitude,
    longitude: longitude,
    country: country,
    countryCode: countryCode,
  );

  // negative = already started
  int daysUntil(DateTime today) => DateTime(
    startDate.year,
    startDate.month,
    startDate.day,
  ).difference(DateTime(today.year, today.month, today.day)).inDays;

  bool isUpcoming(DateTime today) =>
      status != TripStatus.done && daysUntil(today) >= 0;

  // not done and not over yet: the countdown on Explore shows these
  bool isAhead(DateTime now) =>
      status != TripStatus.done &&
      !DateTime(
        endDate.year,
        endDate.month,
        endDate.day,
      ).isBefore(DateTime(now.year, now.month, now.day));

  // the days of the trip the weather API can forecast: up to 16 days ahead.
  // null = the trip is over or too far away, show the weather now
  ({DateTime from, DateTime to})? forecastWindow(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final last = today.add(const Duration(days: 15));
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    final from = start.isBefore(today) ? today : start;
    final to = end.isAfter(last) ? last : end;
    if (end.isBefore(today) || from.isAfter(last)) return null;
    return (from: from, to: to);
  }

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    // MockAPI sends the id as a string
    id: json['id']?.toString(),
    cityId: (json['cityId'] as num).toInt(),
    cityName: json['cityName'] as String,
    country: json['country'] as String? ?? '',
    countryCode: json['countryCode'] as String? ?? '',
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: DateTime.parse(json['endDate'] as String),
    budget: (json['budget'] as num).toDouble(),
    notes: json['notes'] as String?,
    rating: (json['rating'] as num?)?.toInt(),
    status: TripStatus.fromName(json['status'] as String?),
    checklist: listFrom(json['checklist'], ChecklistItem.fromJson),
    expenses: listFrom(json['expenses'], Expense.fromJson),
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id, // a new trip has no id yet
    'cityId': cityId,
    'cityName': cityName,
    'country': country,
    'countryCode': countryCode,
    'latitude': latitude,
    'longitude': longitude,
    'startDate': startDate.toUtc().toIso8601String(),
    'endDate': endDate.toUtc().toIso8601String(),
    'budget': budget,
    'notes': notes,
    'rating': rating,
    'status': status.name,
    'checklist': [for (final c in checklist) c.toJson()],
    'expenses': [for (final e in expenses) e.toJson()],
  };

  Trip copyWith({
    String? id,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String? notes,
    int? rating,
    TripStatus? status,
    List<ChecklistItem>? checklist,
    List<Expense>? expenses,
    bool clearId = false,
    bool clearNotes = false,
    bool clearRating = false,
  }) => Trip(
    id: clearId ? null : id ?? this.id,
    cityId: cityId,
    cityName: cityName,
    country: country,
    countryCode: countryCode,
    latitude: latitude,
    longitude: longitude,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    budget: budget ?? this.budget,
    notes: clearNotes ? null : notes ?? this.notes,
    rating: clearRating ? null : rating ?? this.rating,
    status: status ?? this.status,
    checklist: checklist ?? this.checklist,
    expenses: expenses ?? this.expenses,
  );

  @override
  bool operator ==(Object other) =>
      other is Trip && other.id == id && other.cityId == cityId;

  @override
  int get hashCode => Object.hash(id, cityId);

  @override
  String toString() => 'Trip($id, $cityName, $startDate)';
}
