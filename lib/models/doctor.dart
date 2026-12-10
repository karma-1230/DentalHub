// doctor_model.dart

import 'user.dart'; // Importing UserModel

class DoctorModel extends UserModel {
  final List<String> services; // List of services the doctor provides

  DoctorModel({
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
    required this.services, // Additional field for services
  });
  @override
  Map<String, dynamic> toJson() {
    final data = super.toJson();
    data['services'] = services;
    return data;
  }

  static DoctorModel fromJson(Map<String, dynamic> json) {
    final user = UserModel.fromJson(json);
    return DoctorModel(
      id: user.id,
      fName: user.fName,
      lName: user.lName,
      email: user.email,
      gender: user.gender,
      phoneNumber: user.phoneNumber,
      isDoctor: user.isDoctor,
      isAdmin: user.isAdmin,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
      address: user.address,
      services: (json['services'] as List<dynamic>? ?? [])
          .whereType<String>()
          .toList(),
    );
  }
}
