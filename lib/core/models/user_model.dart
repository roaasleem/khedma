import 'dart:convert';

import 'package:khedma/core/enums/user_role.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String area;
  final String avatar;
  final String password;
  final UserRole role;
  final List<String> favorites;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.area,
    required this.avatar,
    required this.password,
    required this.role,
    required this.favorites,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: _stringValue(json['id']),
      name: _stringValue(json['name']),
      email: _stringValue(json['email']),
      phone: _stringValue(json['phone']),
      area: _stringValue(json['area']),
      avatar: _stringValue(json['avatar']),
      password: _stringValue(json['password']),
      role: UserRole.values.firstWhere(
        (role) => role.name == _stringValue(json['role']).toLowerCase(),
        orElse: () => UserRole.customer,
      ),
      favorites: _parseFavorites(json['favorites']),
    );
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? area,
    String? avatar,
    List<String>? favorites,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      area: area ?? this.area,
      avatar: avatar ?? this.avatar,
      password: password,
      role: role,
      favorites: favorites ?? this.favorites,
    );
  }

  static String _stringValue(dynamic value) => value?.toString() ?? '';

  static List<String> _parseFavorites(dynamic value) {
    if (value is List) return value.map(_stringValue).toList();
    if (value is! String || value.trim().isEmpty) return const [];

    try {
      final decoded = jsonDecode(value);
      if (decoded is List) return decoded.map(_stringValue).toList();
    } on FormatException {
      return const [];
    }

    return const [];
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'area': area,
      'avatar': avatar,
      'password': password,
      'role': role.name,
      'favorites': favorites,
    };
  }
}
