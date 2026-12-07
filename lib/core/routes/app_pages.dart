import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../features/auth/bindings/auth_binding.dart';
import '../../features/auth/controllers/auth_controller.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/dashboard/bindings/dashboard_binding.dart';
import '../../features/dashboard/pages/dashboard_shell_page.dart';
import 'app_routes.dart';

class _AdminAuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<AuthController>()) {
      return const RouteSettings(name: AppRoutes.login);
    }
    final auth = Get.find<AuthController>();
    if (auth.isRestoringSession) return null;
    if (!auth.isAuthenticated) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}

class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage<void>(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: AuthBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.dashboard,
      page: () => const DashboardShellPage(),
      binding: DashboardBinding(),
      middlewares: [_AdminAuthMiddleware()],
    ),
  ];
}
