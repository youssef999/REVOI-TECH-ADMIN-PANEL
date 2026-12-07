import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/constants/firestore_collections.dart';
import '../../../core/services/fcm/fcm_notification_service.dart';
import '../../../shared/widgets/feedback/app_snackbar.dart';
import '../../users/controllers/users_controller.dart';
import '../models/order_model.dart';

class OrdersController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FcmNotificationService _fcm = FcmNotificationService();

  List<OrderModel> orders = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';
  String selectedStatus = 'all';

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  @override
  void onInit() {
    super.onInit();
    listenOrders();
  }

  void listenOrders() {
    _sub?.cancel();
    isLoading = true;
    errorMessage = null;
    update();

    _sub = _firestore
        .collection(FirestoreCollections.orders)
        .snapshots()
        .listen(
          (snap) {
            final list = snap.docs
                .map(OrderModel.fromFirestore)
                .toList()
              ..sort((a, b) {
                final da = a.createdAt;
                final db = b.createdAt;
                if (da == null && db == null) return 0;
                if (da == null) return 1;
                if (db == null) return -1;
                return db.compareTo(da);
              });
            orders = list;
            isLoading = false;
            errorMessage = null;
            update();
          },
          onError: (Object e) {
            isLoading = false;
            errorMessage = e.toString();
            update();
          },
        );
  }

  List<OrderModel> get filteredOrders {
    final q = searchQuery.trim().toLowerCase();
    return orders.where((order) {
      final s = order.status.toLowerCase();
      final matchesStatus = switch (selectedStatus) {
        'all' => true,
        'pending' => s == 'pending' || s == 'confirmed',
        _ => s == selectedStatus,
      };
      if (!matchesStatus) return false;
      if (q.isEmpty) return true;
      return order.id.toLowerCase().contains(q) ||
          order.userEmail.toLowerCase().contains(q) ||
          order.deliveryLocation.phone.toLowerCase().contains(q) ||
          order.deliveryLocation.street.toLowerCase().contains(q) ||
          order.status.toLowerCase().contains(q);
    }).toList();
  }

  int get pendingCount => orders
      .where((o) => o.status == 'pending' || o.status == 'confirmed')
      .length;

  double get totalRevenue => orders
      .where((o) => o.status != 'cancelled')
      .fold<double>(0, (acc, o) => acc + o.total);

  void setSearchQuery(String query) {
    searchQuery = query;
    update();
  }

  void setStatusFilter(String status) {
    selectedStatus = status;
    update();
  }

  Future<bool> updateOrderStatus(String orderId, String newStatus) async {
    try {
      OrderModel? order;
      for (final o in orders) {
        if (o.id == orderId) {
          order = o;
          break;
        }
      }

      await _firestore
          .collection(FirestoreCollections.orders)
          .doc(orderId)
          .update({'status': newStatus});
      AppSnackbar.success('${'change_status'.tr}: ${'status_$newStatus'.tr}');

      if (order != null) {
        unawaited(
          _notifyOrderOwnerStatusChange(
            order: order,
            newStatus: newStatus,
          ),
        );
      }
      return true;
    } catch (e) {
      AppSnackbar.error(e.toString());
      return false;
    }
  }

  String? _tokenFromUserData(Map<String, dynamic> data) {
    final token = (data['user_device_token'] ??
            data['device_token'] ??
            data['deviceToken'] ??
            '')
        .toString()
        .trim();
    return token.isEmpty ? null : token;
  }

  Future<String?> _resolveOwnerDeviceToken(OrderModel order) async {
    final email = order.userEmail.trim();
    if (email.isEmpty) return null;
    final lower = email.toLowerCase();

    // Fast path: users already loaded in dashboard memory.
    if (Get.isRegistered<UsersController>()) {
      final cached = Get.find<UsersController>().users;
      for (final user in cached) {
        if (user.email.trim().toLowerCase() != lower) continue;
        final token = user.deviceToken.trim();
        if (token.isNotEmpty) return token;
      }
    }

    try {
      final byEmail = await _firestore
          .collection(FirestoreCollections.users)
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      if (byEmail.docs.isNotEmpty) {
        final token = _tokenFromUserData(byEmail.docs.first.data());
        if (token != null) return token;
      }

      if (email != lower) {
        final byLower = await _firestore
            .collection(FirestoreCollections.users)
            .where('email', isEqualTo: lower)
            .limit(1)
            .get();
        if (byLower.docs.isNotEmpty) {
          final token = _tokenFromUserData(byLower.docs.first.data());
          if (token != null) return token;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<void> _notifyOrderOwnerStatusChange({
    required OrderModel order,
    required String newStatus,
  }) async {
    final token = await _resolveOwnerDeviceToken(order);
    if (token == null || token.isEmpty) return;

    final statusLabel = 'status_$newStatus'.tr;
    final title = 'order_status_notif_title'.tr;
    final body = 'order_status_notif_body'.trParams({
      'orderId': order.id.length > 8 ? order.id.substring(0, 8) : order.id,
      'status': statusLabel,
    });

    await _fcm.sendToToken(
      token: token,
      title: title,
      body: body,
      data: {
        'type': 'order_status',
        'order_id': order.id,
        'status': newStatus,
      },
    );
  }

  Future<void> deleteOrder(String orderId) async {
    try {
      await _firestore
          .collection(FirestoreCollections.orders)
          .doc(orderId)
          .delete();
      AppSnackbar.success('delete'.tr);
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
