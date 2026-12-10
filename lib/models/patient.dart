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
    final user = UserModel.fromJson(json);
    return PatientModel(
      id: user.id,
      fName: user.fName,
      lName: user.lName,
      email: user.email,
      gender: user.gender,
      phoneNumber: user.phoneNumber,
      isDoctor: false,
      isAdmin: false,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
      address: user.address,
      assignedDoctorId: json['assignedDoctorId'] as String? ?? '',
    );
  }
}
