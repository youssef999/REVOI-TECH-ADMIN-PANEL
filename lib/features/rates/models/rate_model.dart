import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/formatters.dart';

/// 100% compatible with `revoi_tech/lib/core/shared_models/provider_rate_model.dart`.
class RateModel {
  final String id;
  final String taskId;
  final String providerEmail;
  final String raterEmail;
  final int rate;
  final String comment;
  final DateTime? createdAt;

  const RateModel({
    required this.id,
    required this.taskId,
    required this.providerEmail,
    required this.raterEmail,
    required this.rate,
    this.comment = '',
    this.createdAt,
  });

  factory RateModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return RateModel(
      id: doc.id,
      taskId: data['task_id']?.toString().trim() ?? '',
      providerEmail: data['provider_email']?.toString().trim() ?? '',
      raterEmail: data['rater_email']?.toString().trim() ?? '',
      rate: AppFormatters.parseInt(data['rate']),
      comment: data['comment']?.toString().trim() ?? '',
      createdAt: AppFormatters.parseTimestamp(data['created_at']),
    );
  }
}
