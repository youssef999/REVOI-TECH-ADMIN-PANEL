import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/formatters.dart';

/// 100% compatible with `revoi_tech/lib/core/shared_models/provider_model.dart`.
class ProviderModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String city;
  final String description;
  final String image;
  final double rate;
  final String deviceToken;
  final DateTime? createdAt;

  const ProviderModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    this.description = '',
    required this.image,
    required this.rate,
    this.deviceToken = '',
    this.createdAt,
  });

  factory ProviderModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return ProviderModel(
      id: doc.id,
      name: data['name']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      city: data['city']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      image: data['image']?.toString() ?? '',
      rate: AppFormatters.parseDouble(data['rate']),
      deviceToken: data['device_token']?.toString() ?? '',
      createdAt: AppFormatters.parseTimestamp(data['created_at']),
    );
  }

  Map<String, dynamic> toFirestore({bool isNew = false}) {
    return {
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'city': city.trim(),
      'description': description.trim(),
      'image': image.trim(),
      'rate': rate,
      if (deviceToken.isNotEmpty) 'device_token': deviceToken,
      if (isNew) 'created_at': FieldValue.serverTimestamp(),
    };
  }

  ProviderModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? city,
    String? description,
    String? image,
    double? rate,
    String? deviceToken,
    DateTime? createdAt,
  }) {
    return ProviderModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      description: description ?? this.description,
      image: image ?? this.image,
      rate: rate ?? this.rate,
      deviceToken: deviceToken ?? this.deviceToken,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
