enum TripStatus {
  planned('Planned'),
  booked('Booked'),
  done('Done');

  const TripStatus(this.label);

  final String label;

  // unknown values from the server become "planned" instead of crashing
  static TripStatus fromName(String? name) =>
      TripStatus.values.where((s) => s.name == name).firstOrNull ??
      TripStatus.planned;
}
