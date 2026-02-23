import 'dart:convert';

class UserResponse {
  final String uuid;
  final String fullName;
  final String email;
  final String profile;

  UserResponse({
    required this.uuid,
    required this.fullName,
    required this.email,
    required this.profile,
  });

  Map<String, dynamic> toMap() {
    final result = <String, dynamic>{};

    result.addAll({'uuid': uuid});
    result.addAll({'fullName': fullName});
    result.addAll({'email': email});
    result.addAll({'profile': profile});

    return result;
  }

  factory UserResponse.fromMap(Map<String, dynamic> map) {
    return UserResponse(
      uuid: map['id'] ?? map['uuid'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      profile: map['profile'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory UserResponse.fromJson(String source) =>
      UserResponse.fromMap(json.decode(source));
}
