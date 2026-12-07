import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/formatters.dart';

class OrderDeliveryLocation {
  final String id;
  final String street;
  final String apartment;
  final String floor;
  final String phone;
  final String nationalAddressShort;
  final String notes;
  final double? lat;
  final double? lng;

  const OrderDeliveryLocation({
    this.id = '',
    this.street = '',
    this.apartment = '',
    this.floor = '',
    this.phone = '',
    this.nationalAddressShort = '',
    this.notes = '',
    this.lat,
    this.lng,
  });

  factory OrderDeliveryLocation.fromMap(Map<String, dynamic> map) {
    return OrderDeliveryLocation(
      id: map['id']?.toString() ?? '',
      street: map['street']?.toString() ?? '',
      apartment: map['apartment']?.toString() ?? '',
      floor: map['floor']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      nationalAddressShort: map['national_address_short']?.toString() ?? '',
      notes: map['notes']?.toString() ?? '',
      lat: map['lat'] is num ? (map['lat'] as num).toDouble() : double.tryParse('${map['lat'] ?? ''}'),
      lng: map['lng'] is num ? (map['lng'] as num).toDouble() : double.tryParse('${map['lng'] ?? ''}'),
    );
  }

  String get summary {
    final parts = <String>[
      if (street.trim().isNotEmpty) street.trim(),
      if (floor.trim().isNotEmpty) 'F: ${floor.trim()}',
      if (apartment.trim().isNotEmpty) 'Apt: ${apartment.trim()}',
    ];
    return parts.isEmpty ? '—' : parts.join(', ');
  }
}

class OrderLineItem {
  final String productId;
  final String name;
  final double unitPrice;
  final int quantity;
  final double lineTotal;
  final String imageUrl;
  final String category;

  const OrderLineItem({
    required this.productId,
    required this.name,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
    this.imageUrl = '',
    this.category = '',
  });

  factory OrderLineItem.fromMap(Map<String, dynamic> map) {
    return OrderLineItem(
      productId: map['product_id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      unitPrice: AppFormatters.parseDouble(map['unit_price']),
      quantity: AppFormatters.parseInt(map['quantity']),
      lineTotal: AppFormatters.parseDouble(map['line_total']),
      imageUrl: (map['image_url'] ?? map['Image_url'] ?? map['image'] ?? '').toString(),
      category: map['category']?.toString() ?? '',
    );
  }
}

class OrderModel {
  final String id;
  final String userEmail;
  final String currency;
  final double total;
  final String status;
  final DateTime? createdAt;
  final OrderDeliveryLocation deliveryLocation;
  final List<OrderLineItem> items;

  const OrderModel({
    required this.id,
    required this.userEmail,
    required this.currency,
    required this.total,
    required this.status,
    this.createdAt,
    required this.deliveryLocation,
    this.items = const [],
  });

  static const List<String> validStatuses = [
    'confirmed',
    'pending',
    'accepted',
    'done',
    'cancelled',
  ];

  factory OrderModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawDelivery = data['delivery_location'] is Map
        ? Map<String, dynamic>.from(data['delivery_location'] as Map)
        : <String, dynamic>{
            'street': data['street'],
            'apartment': data['apartment'],
            'floor': data['floor'],
            'phone': data['phone'],
            'notes': data['notes'],
          };

    final rawItems = data['items'];
    final items = <OrderLineItem>[];
    if (rawItems is List) {
      for (final e in rawItems) {
        if (e is Map) {
          items.add(OrderLineItem.fromMap(Map<String, dynamic>.from(e)));
        }
      }
    }

    return OrderModel(
      id: doc.id,
      userEmail: (data['user_email'] ?? data['userEmail'] ?? '').toString(),
      currency: (data['currency'] ?? 'SAR').toString(),
      total: AppFormatters.parseDouble(data['total']),
      status: (data['status'] ?? 'confirmed').toString().trim().toLowerCase(),
      createdAt: AppFormatters.parseTimestamp(data['created_at']),
      deliveryLocation: OrderDeliveryLocation.fromMap(rawDelivery),
      items: items,
    );
  }
}
