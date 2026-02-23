class User {
  final String id;
  final String fullName;
  final String emailOrPhone;
  final String role;
  final String? profileImage;

  User({
    required this.id,
    required this.fullName,
    required this.emailOrPhone,
    required this.role,
    this.profileImage,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'] ?? '',
      fullName: json['fullName'] ?? '',
      emailOrPhone: json['emailOrPhone'] ?? json['email'] ?? json['phone'] ?? '',
      role: json['role'] ?? 'patient',
      profileImage: json['profileImage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'emailOrPhone': emailOrPhone,
      'role': role,
      'profileImage': profileImage,
    };
  }
}
