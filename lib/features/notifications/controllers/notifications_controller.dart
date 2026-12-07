import 'package:get/get.dart';
import '../../../core/services/fcm/fcm_notification_service.dart';
import '../../../shared/widgets/feedback/app_snackbar.dart';
import '../../providers/controllers/providers_controller.dart';
import '../../providers/models/provider_model.dart';
import '../../users/controllers/users_controller.dart';
import '../../users/models/user_model.dart';

enum NotificationAudience {
  allUsers,
  allProviders,
  allUsersAndProviders,
  selectedUsers,
  selectedProviders,
}

class NotificationsController extends GetxController {
  static const String updateForm = 'notifications_form';

  final FcmNotificationService _fcm = FcmNotificationService();

  NotificationAudience audience = NotificationAudience.allUsers;
  final Set<String> selectedUserIds = {};
  final Set<String> selectedProviderIds = {};

  bool isSending = false;
  String? lastResultMessage;
  int lastSuccessCount = 0;
  int lastFailureCount = 0;

  UsersController get _users => Get.find<UsersController>();
  ProvidersController get _providers => Get.find<ProvidersController>();

  List<UserModel> get usersWithToken =>
      _users.users.where((u) => u.deviceToken.trim().isNotEmpty).toList();

  List<ProviderModel> get providersWithToken => _providers.providers
      .where((p) => p.deviceToken.trim().isNotEmpty)
      .toList();

  int get usersTokenCount => usersWithToken.length;
  int get providersTokenCount => providersWithToken.length;

  void setAudience(NotificationAudience value) {
    audience = value;
    update([updateForm]);
  }

  void toggleUser(String id) {
    if (selectedUserIds.contains(id)) {
      selectedUserIds.remove(id);
    } else {
      selectedUserIds.add(id);
    }
    update([updateForm]);
  }

  void toggleProvider(String id) {
    if (selectedProviderIds.contains(id)) {
      selectedProviderIds.remove(id);
    } else {
      selectedProviderIds.add(id);
    }
    update([updateForm]);
  }

  void selectAllUsersWithToken() {
    selectedUserIds
      ..clear()
      ..addAll(usersWithToken.map((u) => u.id));
    update([updateForm]);
  }

  void clearSelectedUsers() {
    selectedUserIds.clear();
    update([updateForm]);
  }

  void selectAllProvidersWithToken() {
    selectedProviderIds
      ..clear()
      ..addAll(providersWithToken.map((p) => p.id));
    update([updateForm]);
  }

  void clearSelectedProviders() {
    selectedProviderIds.clear();
    update([updateForm]);
  }

  List<String> _collectTokens() {
    switch (audience) {
      case NotificationAudience.allUsers:
        return usersWithToken.map((u) => u.deviceToken).toList();
      case NotificationAudience.allProviders:
        return providersWithToken.map((p) => p.deviceToken).toList();
      case NotificationAudience.allUsersAndProviders:
        return [
          ...usersWithToken.map((u) => u.deviceToken),
          ...providersWithToken.map((p) => p.deviceToken),
        ];
      case NotificationAudience.selectedUsers:
        return usersWithToken
            .where((u) => selectedUserIds.contains(u.id))
            .map((u) => u.deviceToken)
            .toList();
      case NotificationAudience.selectedProviders:
        return providersWithToken
            .where((p) => selectedProviderIds.contains(p.id))
            .map((p) => p.deviceToken)
            .toList();
    }
  }

  Future<void> sendNotification({
    required String title,
    required String body,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedBody = body.trim();
    if (trimmedTitle.isEmpty || trimmedBody.isEmpty) {
      AppSnackbar.error('notif_fields_required'.tr);
      return;
    }

    final tokens = _collectTokens();
    if (tokens.isEmpty) {
      AppSnackbar.error('notif_no_tokens'.tr);
      return;
    }

    isSending = true;
    lastResultMessage = null;
    update([updateForm]);

    final result = await _fcm.sendToTokens(
      tokens: tokens,
      title: trimmedTitle,
      body: trimmedBody,
      data: {
        'type': 'admin_broadcast',
        'audience': audience.name,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );

    lastSuccessCount = result.successCount;
    lastFailureCount = result.failureCount;
    lastResultMessage = 'notif_send_result'.trParams({
      'success': '${result.successCount}',
      'failed': '${result.failureCount}',
    });
    isSending = false;
    update([updateForm]);

    if (result.successCount > 0) {
      AppSnackbar.success(lastResultMessage!);
    } else {
      AppSnackbar.error(lastResultMessage ?? 'error_occurred'.tr);
    }
  }
}
