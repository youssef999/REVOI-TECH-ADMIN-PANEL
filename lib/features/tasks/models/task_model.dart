import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/formatters.dart';

class TaskMediaRef {
  final String url;
  final String kind; // 'image' | 'video'

  const TaskMediaRef({required this.url, required this.kind});

  bool get isVideo => kind.toLowerCase() == 'video';
}

/// 100% compatible with `revoi_tech/lib/core/shared_models/task_model.dart`.
class TaskModel {
  final String id;
  final String taskName;
  final String taskDescription;
  final String taskImage;
  final String userEmail;
  final String status;
  final String city;
  final String requestKind;
  final String vehicleType;
  final String vehicleModel;
  final int? vehicleYear;
  final String dashcamTypeModel;
  final int cameraCount;
  final String cameraSetup;
  final String powerMethod;
  final List<String> offerIds;
  final List<TaskMediaRef> taskMedia;
  final Map<String, String>? installationAddress;
  final int? rating;
  final String ratingComment;
  final DateTime? createdAt;

  const TaskModel({
    required this.id,
    required this.taskName,
    required this.taskDescription,
    required this.taskImage,
    required this.userEmail,
    required this.status,
    this.city = '',
    this.requestKind = '',
    this.vehicleType = '',
    this.vehicleModel = '',
    this.vehicleYear,
    this.dashcamTypeModel = '',
    this.cameraCount = 0,
    this.cameraSetup = '',
    this.powerMethod = '',
    this.offerIds = const [],
    this.taskMedia = const [],
    this.installationAddress,
    this.rating,
    this.ratingComment = '',
    this.createdAt,
  });

  static const List<String> validStatuses = [
    'pending',
    'accepted',
    'done',
    'cancelled',
  ];

  String get vehicleSummary {
    final parts = [
      if (vehicleType.isNotEmpty) vehicleType,
      if (vehicleModel.isNotEmpty) vehicleModel,
      if (vehicleYear != null && vehicleYear! > 0) '$vehicleYear',
    ];
    return parts.isEmpty ? '—' : parts.join(' • ');
  }

  factory TaskModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};

    final vMap = data['vehicle'] is Map
        ? Map<String, dynamic>.from(data['vehicle'] as Map)
        : null;
    final dMap = data['dashcam'] is Map
        ? Map<String, dynamic>.from(data['dashcam'] as Map)
        : null;

    final rawMedia = data['task_media'];
    final media = <TaskMediaRef>[];
    if (rawMedia is List) {
      for (final e in rawMedia) {
        if (e is Map) {
          final url = (e['url'] ?? e['value'] ?? '').toString().trim();
          final kind = (e['kind'] ?? e['type'] ?? 'image').toString().trim();
          if (url.isNotEmpty) {
            media.add(TaskMediaRef(url: url, kind: kind));
          }
        }
      }
    }

    final legacyImage = data['task_image']?.toString().trim() ?? '';
    if (media.isEmpty && legacyImage.isNotEmpty) {
      media.add(TaskMediaRef(url: legacyImage, kind: 'image'));
    }

    String thumb = legacyImage;
    if (thumb.isEmpty) {
      for (final m in media) {
        if (!m.isVideo) {
          thumb = m.url;
          break;
        }
      }
    }

    Map<String, String>? address;
    final rawAddr = data['installation_address'];
    if (rawAddr is Map) {
      address = {
        'street': rawAddr['street']?.toString().trim() ?? '',
        'apartment': rawAddr['apartment']?.toString().trim() ?? '',
        'floor': rawAddr['floor']?.toString().trim() ?? '',
        'phone': rawAddr['phone']?.toString().trim() ?? '',
        'national_address_short':
            rawAddr['national_address_short']?.toString().trim() ?? '',
        'notes': rawAddr['notes']?.toString().trim() ?? '',
        'lat': rawAddr['lat']?.toString().trim() ?? '',
        'lng': rawAddr['lng']?.toString().trim() ?? '',
      };
    }

    final rawOffers = data['offer_ids'];
    final offerIds = rawOffers is List
        ? rawOffers.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
        : <String>[];

    final rawYear = data['vehicle_year'] ?? vMap?['year'];
    final parsedYear = rawYear != null ? AppFormatters.parseInt(rawYear) : null;

    final rawRating = data['rating'];
    final parsedRating =
        rawRating != null ? AppFormatters.parseInt(rawRating) : null;

    return TaskModel(
      id: doc.id,
      taskName: data['task_name']?.toString() ?? '',
      taskDescription: data['task_description']?.toString() ?? '',
      taskImage: thumb,
      userEmail: data['user_email']?.toString() ?? '',
      status: (data['status'] ?? 'pending').toString().trim().toLowerCase(),
      city: data['city']?.toString() ?? '',
      requestKind: data['request_kind']?.toString() ?? '',
      vehicleType:
          (data['vehicle_type'] ?? vMap?['type'] ?? '').toString().trim(),
      vehicleModel:
          (data['vehicle_model'] ?? vMap?['model'] ?? '').toString().trim(),
      vehicleYear: (parsedYear != null && parsedYear > 0) ? parsedYear : null,
      dashcamTypeModel: (data['dashcam_type_model'] ??
              dMap?['type_model'] ??
              data['type_model'] ??
              '')
          .toString()
          .trim(),
      cameraCount: AppFormatters.parseInt(
        data['camera_count'] ?? dMap?['camera_count'],
      ),
      cameraSetup:
          (data['camera_setup'] ?? dMap?['camera_setup'] ?? '').toString(),
      powerMethod:
          (data['power_method'] ?? dMap?['power_method'] ?? '').toString(),
      offerIds: offerIds,
      taskMedia: media,
      installationAddress: address,
      rating: (parsedRating != null && parsedRating > 0) ? parsedRating : null,
      ratingComment: data['rating_comment']?.toString().trim() ?? '',
      createdAt: AppFormatters.parseTimestamp(data['created_at']),
    );
  }
}
