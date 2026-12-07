import 'package:cloud_firestore/cloud_firestore.dart';

/// 100% compatible with `revoi_tech/lib/core/shared_models/ad_model.dart`.
class AdModel {
  final String id;
  final String name;
  final String image;
  final String link;
  final String providerEmail;

  const AdModel({
    required this.id,
    required this.name,
    required this.image,
    required this.link,
    required this.providerEmail,
  });

  factory AdModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return AdModel(
      id: doc.id,
      name: data['name']?.toString() ?? '',
      image: data['image']?.toString() ?? '',
      link: data['link']?.toString() ?? '',
      providerEmail: data['provider_email']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name.trim(),
      'image': image.trim(),
      'link': link.trim(),
      'provider_email': providerEmail.trim(),
    };
  }

  AdModel copyWith({
    String? id,
    String? name,
    String? image,
    String? link,
    String? providerEmail,
  }) {
    return AdModel(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      link: link ?? this.link,
      providerEmail: providerEmail ?? this.providerEmail,
    );
  }
}
