enum EntryKind {
  fuel('Fuel'),
  service('Service'),
  odometer('Odometer');

  const EntryKind(this.label);
  final String label;
}

class LogEntry {
  const LogEntry({
    required this.id,
    required this.kind,
    required this.date,
    required this.odometer,
    required this.category,
    required this.details,
    this.cost,
    this.liters,
  });

  final String id;
  final EntryKind kind;
  final DateTime date;
  final int odometer;
  final String category;
  final String details;
  final double? cost;
  final double? liters;

  double? get pricePerLiter => liters == null ? null : cost! / liters!;

  String get day => date.toIso8601String().split('T').first;
}
