class UserModel {
  final String id;
  final String email;
  final String? name;
  final String? address;
  final String? role;

  UserModel({
    required this.id,
    required this.email,
    this.name,
    this.address,
    this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      if (name != null) 'name': name,
      if (address != null) 'address': address,
      if (role != null) 'role': role,
    };
  }

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      email: map['email'] ?? '',
      name: map['name'],
      address: map['address'],
      role: map['role'],
    );
  }
}
