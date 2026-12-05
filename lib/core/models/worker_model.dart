import 'dart:convert';

import 'package:khedma/core/enums/worker_status.dart';
import 'package:khedma/core/models/service_request_model.dart';

class WorkerModel {
  final String id;
  final String userId;
  final String name;
  final String profession;
  final String specialty;
  final int experience;
  final String area;

  final String phone;
  final String bio;
  final double rating;
  final WorkerStatus status;
  final String avatar;
  final bool isAvailable;
  final List<String> portfolioImages;
  final List<Map<String, dynamic>> reviews;
  final List<ServiceRequestModel> serviceRequests;

  WorkerModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.profession,
    required this.specialty,
    required this.experience,
    required this.area,

    required this.phone,
    required this.bio,
    required this.rating,
    required this.status,
    required this.avatar,
    required this.isAvailable,
    required this.portfolioImages,
    required this.reviews,
    this.serviceRequests = const [],
  });

  factory WorkerModel.fromJson(Map<String, dynamic> json) {
    return WorkerModel(
      id: _stringValue(json['id']),
      userId: _stringValue(json['userId']),
      name: _stringValue(json['name']),
      profession: _stringValue(json['job']),
      specialty: _stringValue(json['specialty']),
      experience: _intValue(json['experience']),
      area: _stringValue(json['area']),

      phone: _stringValue(json['phone']),
      bio: _stringValue(json['bio']),
      rating: _doubleValue(json['rating']),
      avatar: _stringValue(json['avatar']),
      isAvailable: _boolValue(json['available']),
      serviceRequests: _parseServiceRequests(json['serviceRequests']),
      status: WorkerStatus.values.firstWhere(
        (s) => s.name == _stringValue(json['status']).toLowerCase(),
        orElse: () => WorkerStatus.pending,
      ),
      portfolioImages: _parseImages(json['portfolioImages']),
      reviews: _parseReviews(json['reviews']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'job': profession,
      'specialty': specialty,
      'experience': experience,
      'area': area,

      'phone': phone,
      'bio': bio,
      'rating': rating,
      'status': status.name,
      'avatar': avatar,
      'available': isAvailable,
      'portfolioImages': portfolioImages,
      'reviews': reviews,
      'serviceRequests': serviceRequests
          .map((request) => request.toJson())
          .toList(),
    };
  }

  static List<String> _parseImages(dynamic value) {
    if (value == null) return [];
    final decoded = _decodeList(value);
    return decoded?.map(_stringValue).toList() ?? const [];
  }

  static List<Map<String, dynamic>> _parseReviews(dynamic value) {
    if (value == null) return [];
    final decoded = _decodeList(value);
    if (decoded == null) return const [];
    return decoded
        .whereType<Map>()
        .map((review) => Map<String, dynamic>.from(review))
        .toList();
  }

  static List<ServiceRequestModel> _parseServiceRequests(dynamic value) {
    if (value == null) return [];

    final decoded = _decodeList(value);

    if (decoded == null) return [];

    return decoded
        .whereType<Map>()
        .map(
          (request) =>
              ServiceRequestModel.fromJson(Map<String, dynamic>.from(request)),
        )
        .toList();
  }

  static List<dynamic>? _decodeList(dynamic value) {
    if (value is List) return value;
    if (value is! String || value.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(value);
      return decoded is List ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  static String _stringValue(dynamic value) => value?.toString() ?? '';

  static int _intValue(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(_stringValue(value)) ?? 0;
  }

  static double _doubleValue(dynamic value) {
    if (value is num) return value.toDouble();
    final parsed = double.tryParse(_stringValue(value));
    return parsed != null && parsed.isFinite ? parsed : 0;
  }

  static bool _boolValue(dynamic value) {
    if (value is bool) return value;
    return _stringValue(value).toLowerCase() == 'true';
  }
}
