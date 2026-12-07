import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/formatters.dart';

/// 100% compatible with `revoi_tech/lib/features/user_locations/user_location_model.dart`.
class UserLocationModel {
  final String id;
  final String userEmail;
  final String street;
  final String apartment;
  final String floor;
  final String phone;
  final String nationalAddressShort;
  final String notes;
  final double? lat;
  final double? lng;
  final DateTime? createdAt;

  const UserLocationModel({
    required this.id,
    required this.userEmail,
    required this.street,
    required this.apartment,
    required this.floor,
    required this.phone,
    this.nationalAddressShort = '',
    this.notes = '',
    this.lat,
    this.lng,
    this.createdAt,
  });

  factory UserLocationModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return UserLocationModel(
      id: doc.id,
      userEmail: data['user_email']?.toString() ?? '',
      street: data['street']?.toString() ?? '',
      apartment: data['apartment']?.toString() ?? '',
      floor: data['floor']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      nationalAddressShort: data['national_address_short']?.toString() ?? '',
      notes: data['notes']?.toString() ?? '',
      lat: data['lat'] is num ? (data['lat'] as num).toDouble() : double.tryParse('${data['lat'] ?? ''}'),
      lng: data['lng'] is num ? (data['lng'] as num).toDouble() : double.tryParse('${data['lng'] ?? ''}'),
      createdAt: AppFormatters.parseTimestamp(data['created_at']),
    );
  }
}
