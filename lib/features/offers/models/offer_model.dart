import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/formatters.dart';

/// 100% compatible with `revoi_tech/lib/core/shared_models/task_offer_model.dart`.
class OfferModel {
  final String id;
  final String taskId;
  final double price;
  final String description;
  final String providerEmail;
  final String status;
  final String installationType; // 'store' | 'home' | ''
  final DateTime? createdAt;

  const OfferModel({
    required this.id,
    required this.taskId,
    required this.price,
    required this.description,
    required this.providerEmail,
    required this.status,
    this.installationType = '',
    this.createdAt,
  });

  static const List<String> validStatuses = [
    'pending',
    'accepted',
    'done',
    'declined',
    'cancelled',
  ];

  factory OfferModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return OfferModel(
      id: doc.id,
      taskId: data['task_id']?.toString() ?? '',
      price: AppFormatters.parseDouble(data['price']),
      description: data['description']?.toString() ?? '',
      providerEmail: data['provider_email']?.toString() ?? '',
      status: (data['status'] ?? 'pending').toString().trim().toLowerCase(),
      installationType: data['installation_type']?.toString().trim() ?? '',
      createdAt: AppFormatters.parseTimestamp(data['created_at']),
    );
  }
}
