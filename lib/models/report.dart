class Report {
  final String id;
  final String patientId;
  final String doctorId;
  final String reportType; // e.g., 'CT scan', 'blood test'
  final String description;
  final String fileUrl; // URL of the uploaded file (PDF/image)
  final DateTime createdAt;

  Report({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.reportType,
    required this.description,
    required this.fileUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'doctorId': doctorId,
      'reportType': reportType,
      'description': description,
      'fileUrl': fileUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'],
      patientId: json['patientId'],
      doctorId: json['doctorId'],
      reportType: json['reportType'],
      description: json['description'],
      fileUrl: json['fileUrl'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
