class AuthResponse {
  final String token;
  final String role;
  final String fullName;
  final String email;
  final int userId;

  AuthResponse({
    required this.token,
    required this.role,
    required this.fullName,
    required this.email,
    required this.userId,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] as String,
      role: json['role'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      userId: json['userId'] as int,
    );
  }
}
