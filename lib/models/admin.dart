// admin.dart

import 'user.dart'; // Importing UserModel

class AdminModel extends UserModel {
  AdminModel({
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
  });

  @override
  Map<String, dynamic> toJson() {
    final data = super.toJson();
    return data;
  }

  static AdminModel fromJson(Map<String, dynamic> json) {
    return AdminModel(
      id: json['id'] ?? '',
      fName: json['fName'] ?? '',
      lName: json['lName'] ?? '',
      email: json['email'] ?? '',
      gender: json['gender'] ?? 'Not Specified',
      phoneNumber: json['phoneNumber'] ?? '',
      isDoctor: true,
      isAdmin: false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      address: json['address'] ?? '', // Handling the list of services
    );
  }
}
