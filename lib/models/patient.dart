// patient_model.dart

import 'user.dart'; // Importing UserModel

class PatientModel extends UserModel {
  final String assignedDoctorId;

  PatientModel({
    required super.id,
    required super.fName,
    required super.lName,
    required super.email,
    required super.gender,
    required super.isDoctor,
    required super.isAdmin,
    required super.createdAt,
    required super.updatedAt,
    required super.address,
    required super.phoneNumber,
    required this.assignedDoctorId,
  });

  @override
  Map<String, dynamic> toJson() {
    final data = super.toJson();
    data['assignedDoctorId'] = assignedDoctorId;
    return data;
  }

  static PatientModel fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: json['id'] ?? '',
      fName: json['fName'] ?? '',
      lName: json['lName'] ?? '',
      email: json['email'] ?? '',
      gender: json['gender'] ?? 'Not Specified',
      phoneNumber: json['phoneNumber'] ?? '',
      isDoctor: false,
      isAdmin: false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      address: json['address'] ?? '',
      assignedDoctorId:
          json['assignedDoctorId'] ?? '', // Handling assigned doctor ID
    );
  }
}
