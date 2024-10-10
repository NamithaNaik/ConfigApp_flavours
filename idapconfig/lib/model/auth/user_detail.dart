// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class UserDetail {
  final int userId;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String email;
  final String language;

  UserDetail({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.email,
    required this.language,
  });

  

  UserDetail copyWith({
    int? userId,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? email,
    String? language,
  }) {
    return UserDetail(
      userId: userId ?? this.userId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      language: language ?? this.language,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
      'email': email,
      'language': language,
    };
  }

  factory UserDetail.fromMap(Map<String, dynamic> map) {
    return UserDetail(
      userId: map['userId'] as int,
      firstName: map['firstName'] as String,
      lastName: map['lastName'] as String,
      phoneNumber: map['phoneNumber'] as String,
      email: map['email'] as String,
      language: map['language'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory UserDetail.fromJson(String source) => UserDetail.fromMap((json.decode(source) as Map<String, dynamic>)["data"]);

  @override
  String toString() {
    return 'UserDetail(userId: $userId, firstName: $firstName, lastName: $lastName, phoneNumber: $phoneNumber, email: $email, language: $language)';
  }

  @override
  bool operator ==(covariant UserDetail other) {
    if (identical(this, other)) return true;
  
    return 
      other.userId == userId &&
      other.firstName == firstName &&
      other.lastName == lastName &&
      other.phoneNumber == phoneNumber &&
      other.email == email &&
      other.language == language;
  }

  @override
  int get hashCode {
    return userId.hashCode ^
      firstName.hashCode ^
      lastName.hashCode ^
      phoneNumber.hashCode ^
      email.hashCode ^
      language.hashCode;
  }
}
