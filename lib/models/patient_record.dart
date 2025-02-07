class PatientRecord {
  final String patientId;
  final String doctorId;
  final String? medicalHistory;
  final List<String>? allergies;
  final List<String>? medications;
  final List<String>? prescriptions;

  PatientRecord({
    required this.patientId,
    required this.doctorId,
    this.medicalHistory,
    this.allergies,
    this.medications,
    this.prescriptions,
  });

  Map<String, dynamic> toJson() {
    return {
      'patientId': patientId,
      'doctorId': doctorId,
      'medicalHistory': medicalHistory,
      'allergies': allergies,
      'medications': medications,
      'prescriptions': prescriptions,
    };
  }

  factory PatientRecord.fromJson(Map<String, dynamic> json) {
    return PatientRecord(
      patientId: json['patientId'],
      doctorId: json['doctorId'],
      medicalHistory: json['medicalHistory'],
      allergies: List<String>.from(json['allergies'] ?? []),
      medications: List<String>.from(json['medications'] ?? []),
      prescriptions: List<String>.from(json['prescriptions'] ?? []),
    );
  }
}
