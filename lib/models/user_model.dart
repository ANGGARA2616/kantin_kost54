class AppUser {
  final String id;
  final String email;
  final String? name;
  final String role;
  final DateTime? createdAt;

  AppUser({
    required this.id,
    required this.email,
    this.name,
    required this.role,
    this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String?,
      role: json['role'] as String? ?? 'user',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  bool get isAdmin => role == 'admin';
  bool get isUser => role == 'user';
}