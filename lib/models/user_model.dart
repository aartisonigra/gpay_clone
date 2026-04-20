class UserModel {
  final String name;
  final String phoneNumber;
  final String? imageUrl;

  // 🔹 Constructor
  UserModel({
    required this.name,
    required this.phoneNumber,
    this.imageUrl,
  });

  // 🔹 JSON → UserModel
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      imageUrl: json['imageUrl'],
    );
  }

  // 🔹 UserModel → JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
      'imageUrl': imageUrl,
    };
  }
}
