// lib/models/auth_model.dart

class AuthUser {
  final int userId;
  final String username;
  final String role;
  final String fullName;
  final String? studentId;

  AuthUser({
    required this.userId,
    required this.username,
    required this.role,
    required this.fullName,
    this.studentId,
  });

  bool get isLibrarian => role == 'librarian';
  bool get isStudent => role == 'student';

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      userId: json['user_id'] ?? 0,
      username: json['username'] ?? '',
      role: json['role'] ?? 'student',
      fullName: json['full_name'] ?? '',
      studentId: json['student_id'],
    );
  }
}

class LoginResponse {
  final String accessToken;
  final String tokenType;
  final AuthUser user;

  LoginResponse({
    required this.accessToken,
    required this.tokenType,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      accessToken: json['access_token'] ?? '',
      tokenType: json['token_type'] ?? 'bearer',
      user: AuthUser.fromJson(json['user'] ?? {}),
    );
  }
}
