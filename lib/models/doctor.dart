// doctor_model.dart

import 'dart:developer';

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
    log("Selected Services before saving: $services");
    data['services'] = services;
    log(
        "Selected Services before saving: $services"); // No need for extra mapping
    return data;
  }

  static DoctorModel fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['id'] ?? '',
      fName: json['fName'] ?? '',
      lName: json['lName'] ?? '',
      email: json['email'] ?? '',
      gender: json['gender'] ?? 'not specified',
      phoneNumber: json['phoneNumber'] ?? '',
      isDoctor: json['isDoctor'] ?? true,
      isAdmin: json['isAdmin'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      address: json['address'] ?? '',
      services: List<String>.from(json['services']), // Proper conversion
    );
  }
}
