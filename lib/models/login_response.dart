import 'user.dart';

class LoginResponse {
  final String token;
  final String role;
  final User user;

  LoginResponse({
    required this.token,
    required this.role,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] ?? '',
      role: json['role'] ?? '',
      user: User.fromJson(json['user'] ?? {}),
    );
  }
}
