import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String fName;
  final String lName;
  final String email;
  final String gender;
  final bool isDoctor;
  final bool isAdmin;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String address;
  final String phoneNumber;

  UserModel({
    required this.id,
    required this.fName,
    required this.lName,
    required this.email,
    required this.gender,
    required this.isDoctor,
    required this.isAdmin,
    required this.createdAt,
    required this.updatedAt,
    required this.address,
    required this.phoneNumber,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fName': fName,
      'lName': lName,
      'email': email,
      'gender': gender,
      'isDoctor': isDoctor,
      'isAdmin': isAdmin,
      'createdAt': createdAt.toIso8601String(), // Convert DateTime to String
      'updatedAt': updatedAt.toIso8601String(), // Convert DateTime to String
      'address': address,
      'phoneNumber': phoneNumber,
    };
  }

  static UserModel fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
      return DateTime.now();
    }

    return UserModel(
      id: json['id'] as String? ?? '',
      fName: json['fName'] as String? ?? '',
      lName: json['lName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      gender: json['gender'] as String? ?? 'Not Specified',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      isDoctor: json['isDoctor'] == true,
      isAdmin: json['isAdmin'] == true,
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
      address: json['address'] as String? ?? '',
    );
  }

  // Getter for full name
  String get fullName => '$fName $lName';
}
