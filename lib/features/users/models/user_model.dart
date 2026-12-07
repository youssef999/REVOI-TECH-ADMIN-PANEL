import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/formatters.dart';

/// 100% compatible with `revoi_tech/lib/core/shared_models/user_model.dart`.
class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String city;
  final String deviceToken;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.city = '',
    this.deviceToken = '',
    this.createdAt,
  });

  factory UserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return UserModel(
      id: doc.id,
      name: data['name']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      city: (data['city'] ?? data['city_id'] ?? '').toString(),
      deviceToken: (data['user_device_token'] ??
              data['device_token'] ??
              data['deviceToken'] ??
              '')
          .toString(),
      createdAt: AppFormatters.parseTimestamp(data['created_at']),
    );
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'name': name.trim(),
      'phone': phone.trim(),
      'city': city.trim(),
    };
  }

  UserModel copyWith({
    String? name,
    String? phone,
    String? city,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      deviceToken: deviceToken,
      createdAt: createdAt,
    );
  }
}
