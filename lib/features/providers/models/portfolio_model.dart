import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/formatters.dart';

class PortfolioMediaRef {
  final String url;
  final String kind; // 'profile' | 'cover' | 'image' | 'video'

  const PortfolioMediaRef({required this.url, required this.kind});

  bool get isVideo => kind.toLowerCase() == 'video';
}

/// 100% compatible with `revoi_tech/lib/provider_features/portfolio/portfolio_model.dart`.
class PortfolioModel {
  final String id;
  final String providerEmail;
  final String name;
  final String description;
  final List<PortfolioMediaRef> media;
  final String faceLink;
  final String instaLink;
  final String tikTokLink;
  final DateTime? createdAt;

  const PortfolioModel({
    required this.id,
    required this.providerEmail,
    required this.name,
    required this.description,
    this.media = const [],
    this.faceLink = '',
    this.instaLink = '',
    this.tikTokLink = '',
    this.createdAt,
  });

  String? get thumbnailUrl {
    for (final m in media) {
      if (!m.isVideo && m.url.isNotEmpty) return m.url;
    }
    return null;
  }

  factory PortfolioModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawMedia = data['media'];
    final media = <PortfolioMediaRef>[];
    if (rawMedia is List) {
      for (final e in rawMedia) {
        if (e is Map) {
          final url = e['url']?.toString().trim() ?? '';
          final kind = e['kind']?.toString().trim() ?? 'image';
          if (url.isNotEmpty) {
            media.add(PortfolioMediaRef(url: url, kind: kind));
          }
        }
      }
    }

    return PortfolioModel(
      id: doc.id,
      providerEmail: data['provider_email']?.toString().trim() ?? '',
      name: data['name']?.toString().trim() ?? '',
      description: data['description']?.toString().trim() ?? '',
      media: media,
      faceLink: data['face_link']?.toString().trim() ?? '',
      instaLink: data['insta_link']?.toString().trim() ?? '',
      tikTokLink: data['tik_tok_link']?.toString().trim() ?? '',
      createdAt: AppFormatters.parseTimestamp(data['created_at']),
    );
  }
}
