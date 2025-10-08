class User {
  final int id;
  final String name;
  final String email;
  final String role;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      // Handle different possible field names and null cases
      id: json['user_id'] ?? json['id'] ?? 0, // Provide default value if null
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user', // Default role if null
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
    };
  }
}