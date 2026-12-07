import 'package:get/get.dart';
import '../../ads/controllers/ads_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../notifications/controllers/notifications_controller.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../orders/controllers/orders_controller.dart';
import '../../products/controllers/products_controller.dart';
import '../../providers/controllers/providers_controller.dart';
import '../../rates/controllers/rates_controller.dart';
import '../../settings/controllers/settings_controller.dart';
import '../../tasks/controllers/tasks_controller.dart';
import '../../users/controllers/users_controller.dart';
import '../controllers/dashboard_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    // Auth + shell theme/locale controllers stay permanent from AuthBinding.
    if (!Get.isRegistered<AuthController>()) {
      Get.put<AuthController>(AuthController(), permanent: true);
    }
    if (!Get.isRegistered<DashboardController>()) {
      Get.put<DashboardController>(DashboardController(), permanent: true);
    }
    Get.lazyPut<OrdersController>(() => OrdersController(), fenix: true);
    Get.lazyPut<ProductsController>(() => ProductsController(), fenix: true);
    Get.lazyPut<TasksController>(() => TasksController(), fenix: true);
    Get.lazyPut<OffersController>(() => OffersController(), fenix: true);
    Get.lazyPut<ProvidersController>(() => ProvidersController(), fenix: true);
    Get.lazyPut<UsersController>(() => UsersController(), fenix: true);
    Get.lazyPut<AdsController>(() => AdsController(), fenix: true);
    Get.lazyPut<RatesController>(() => RatesController(), fenix: true);
    Get.lazyPut<NotificationsController>(
      () => NotificationsController(),
      fenix: true,
    );
    Get.lazyPut<SettingsController>(() => SettingsController(), fenix: true);
  }
}
