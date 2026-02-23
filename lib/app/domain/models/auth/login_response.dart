import 'dart:convert';

import '../user/user_response.dart';

class LoginResponse {
  final String token;
  final UserResponse user;

  LoginResponse({required this.token, required this.user});

  Map<String, dynamic> toMap() {
    final result = <String, dynamic>{};

    result.addAll({'token': token});
    result.addAll({'user': user.toMap()});

    return result;
  }

  factory LoginResponse.fromMap(Map<String, dynamic> map) {
    return LoginResponse(
      token: map['token'] ?? '',
      user: UserResponse.fromMap(map['user']),
    );
  }

  String toJson() => json.encode(toMap());

  factory LoginResponse.fromJson(String source) =>
      LoginResponse.fromMap(json.decode(source));
}
