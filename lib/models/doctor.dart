// doctor_model.dart

import 'user.dart';  // Importing UserModel

class DoctorModel extends UserModel {
  final List<String> services;  // List of services the doctor provides

  DoctorModel({
    required super.id,
    required super.fName,
    required super.lName,
    required super.email,
    required super.isDoctor,
    required super.createdAt,
    required super.updatedAt,
    required super.address,
    required super.phoneNumber,
    required this.services,  // Additional field for services
  });

  @override
  Map<String, dynamic> toJson() {
    final data = super.toJson();
    data['services'] = services;  // Adding the services list
    return data;
  }

  static DoctorModel fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['id'] ?? '',
      fName: json['fName'] ?? '',
      lName: json['lName'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      isDoctor: true,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
      address: json['address'] ?? '',
      services: List<String>.from(json['services'] ?? []),  // Handling the list of services
    );
  }
}
