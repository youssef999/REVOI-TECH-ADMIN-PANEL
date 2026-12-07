import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/formatters.dart';

/// 100% compatible with `revoi_tech/lib/features/store/product_model.dart`.
class ProductModel {
  final String id;
  final String name;
  final String nameAr;
  final String description;
  final String descriptionAr;
  final String category;
  final String imageUrl;
  final double price;
  final int stock;
  final List<String> tags;
  final DateTime? createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    this.nameAr = '',
    required this.description,
    this.descriptionAr = '',
    required this.category,
    required this.imageUrl,
    required this.price,
    this.stock = 0,
    this.tags = const [],
    this.createdAt,
  });

  factory ProductModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawTags = data['tags'];
    final tags = rawTags is List
        ? rawTags.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
        : <String>[];

    return ProductModel(
      id: doc.id,
      name: data['name']?.toString() ?? '',
      nameAr: data['nameAr']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      descriptionAr: data['descriptionAr']?.toString() ?? '',
      category: data['category']?.toString() ?? '',
      imageUrl: (data['image_url'] ?? data['imageUrl'] ?? '').toString(),
      price: AppFormatters.parseDouble(data['price']),
      stock: AppFormatters.parseInt(data['stock']),
      tags: tags,
      createdAt: AppFormatters.parseTimestamp(data['created_at']),
    );
  }

  Map<String, dynamic> toFirestore({bool isNew = false}) {
    return {
      'name': name.trim(),
      'nameAr': nameAr.trim(),
      'description': description.trim(),
      'descriptionAr': descriptionAr.trim(),
      'category': category.trim(),
      'image_url': imageUrl.trim(),
      'price': price,
      'stock': stock,
      'tags': tags,
      if (isNew) 'created_at': FieldValue.serverTimestamp(),
    };
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? nameAr,
    String? description,
    String? descriptionAr,
    String? category,
    String? imageUrl,
    double? price,
    int? stock,
    List<String>? tags,
    DateTime? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      description: description ?? this.description,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
