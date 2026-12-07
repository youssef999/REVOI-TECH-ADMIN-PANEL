import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_icons.dart';
import '../../../shared/widgets/layout/app_scaffold.dart';
import '../../../shared/widgets/layout/sidebar.dart';
import '../../ads/pages/ads_page.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../notifications/pages/notifications_page.dart';
import '../../offers/pages/offers_page.dart';
import '../../orders/controllers/orders_controller.dart';
import '../../orders/pages/orders_page.dart';
import '../../products/pages/products_page.dart';
import '../../providers/pages/providers_page.dart';
import '../../rates/pages/rates_page.dart';
import '../../settings/pages/settings_page.dart';
import '../../tasks/controllers/tasks_controller.dart';
import '../../tasks/pages/tasks_page.dart';
import '../../users/pages/users_page.dart';
import '../controllers/dashboard_controller.dart';
import 'overview_page.dart';

class DashboardShellPage extends StatelessWidget {
  const DashboardShellPage({super.key});

  static const List<String> _titleKeys = [
    'nav_overview',
    'nav_orders',
    'nav_products',
    'nav_tasks',
    'nav_offers',
    'nav_providers',
    'nav_users',
    'nav_ads',
    'nav_rates',
    'nav_notifications',
    'nav_settings',
  ];

  Widget _buildPage(int index) {
    return switch (index) {
      0 => const OverviewPage(),
      1 => const OrdersPage(),
      2 => const ProductsPage(),
      3 => const TasksPage(),
      4 => const OffersPage(),
      5 => const ProvidersPage(),
      6 => const UsersPage(),
      7 => const AdsPage(),
      8 => const RatesPage(),
      9 => const NotificationsPage(),
      10 => const SettingsPage(),
      _ => const OverviewPage(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return GetBuilder<DashboardController>(
      id: DashboardController.updateShell,
      builder: (dash) {
        return GetBuilder<OrdersController>(
          builder: (ordersCtrl) => GetBuilder<TasksController>(
            builder: (tasksCtrl) {
              final navItems = [
                const SidebarNavItem(
                  titleKey: 'nav_overview',
                  icon: AppIcons.dashboard,
                ),
                SidebarNavItem(
                  titleKey: 'nav_orders',
                  icon: AppIcons.orders,
                  badgeCount: ordersCtrl.pendingCount,
                ),
                const SidebarNavItem(
                  titleKey: 'nav_products',
                  icon: AppIcons.products,
                ),
                SidebarNavItem(
                  titleKey: 'nav_tasks',
                  icon: AppIcons.tasks,
                  badgeCount: tasksCtrl.pendingCount,
                ),
                const SidebarNavItem(
                  titleKey: 'nav_offers',
                  icon: AppIcons.offers,
                ),
                const SidebarNavItem(
                  titleKey: 'nav_providers',
                  icon: AppIcons.providers,
                ),
                const SidebarNavItem(
                  titleKey: 'nav_users',
                  icon: AppIcons.users,
                ),
                const SidebarNavItem(
                  titleKey: 'nav_ads',
                  icon: AppIcons.ads,
                ),
                const SidebarNavItem(
                  titleKey: 'nav_rates',
                  icon: AppIcons.rates,
                ),
                const SidebarNavItem(
                  titleKey: 'nav_notifications',
                  icon: AppIcons.notifications,
                ),
                const SidebarNavItem(
                  titleKey: 'nav_settings',
                  icon: AppIcons.settings,
                ),
              ];

              return AppScaffold(
                title: _titleKeys[dash.selectedIndex].tr,
                adminEmail: auth.adminEmail,
                navItems: navItems,
                selectedIndex: dash.selectedIndex,
                isSidebarCollapsed: dash.isSidebarCollapsed,
                isDarkMode: dash.isDarkMode,
                isArabic: dash.isArabic,
                onNavSelected: dash.selectTab,
                onToggleSidebar: dash.toggleSidebar,
                onToggleTheme: dash.toggleTheme,
                onToggleLanguage: dash.toggleLanguage,
                onSignOut: auth.signOut,
                body: _buildPage(dash.selectedIndex),
              );
            },
          ),
        );
      },
    );
  }
}
