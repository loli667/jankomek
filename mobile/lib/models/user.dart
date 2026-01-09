class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.age,
    this.emergencyPhone,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      age: json['age'] as int?,
      emergencyPhone: json['emergency_phone'] as String?,
    );
  }

  final int id;
  final String email;
  final String? fullName;
  final int? age;
  final String? emergencyPhone;
}
