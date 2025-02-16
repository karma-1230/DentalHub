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
    return UserModel(
      id: json['id'] ?? '', // Default to empty string if null
      fName: json['fName'] ?? '', // Default to empty string if null
      lName: json['lName'] ?? '', // Default to empty string if null
      email: json['email'] ?? '', // Default to empty string if null
      gender: json['gender'] ?? 'Not Specified',
      phoneNumber: json['phoneNumber'] ?? '', // Default to empty string if null
      isDoctor: json['isDoctor'] ?? false,
      isAdmin: json['isDoctor'] ?? false, // Default to false if null
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(), // Default to current time if null
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(), // Default to current time if null
      address: json['address'] ?? '', // Default to empty string if null
    );
  }

  // Getter for full name
  String get fullName => '$fName $lName';
}
