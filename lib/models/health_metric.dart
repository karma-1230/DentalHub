class HealthMetric {
  final String patientId;
  final DateTime date;
  final double weight;
  final double glucose;

  HealthMetric({
    required this.patientId,
    required this.date,
    required this.weight,
    required this.glucose,
  });

  Map<String, dynamic> toJson() {
    return {
      'patientId': patientId,
      'date': date.toIso8601String(),
      'weight': weight,
      'glucose': glucose,
    };
  }

  factory HealthMetric.fromJson(Map<String, dynamic> json) {
    return HealthMetric(
      patientId: json['patientId'],
      date: DateTime.parse(json['date']),
      weight: json['weight'].toDouble(),
      glucose: json['glucose'].toDouble(),
    );
  }
}
