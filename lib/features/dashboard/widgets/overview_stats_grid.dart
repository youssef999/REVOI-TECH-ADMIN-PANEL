import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/cards/stat_card.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../orders/controllers/orders_controller.dart';
import '../../providers/controllers/providers_controller.dart';
import '../../settings/controllers/settings_controller.dart';
import '../../tasks/controllers/tasks_controller.dart';
import '../../users/controllers/users_controller.dart';
import '../controllers/dashboard_controller.dart';

class OverviewStatsGrid extends StatelessWidget {
  const OverviewStatsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dash = Get.find<DashboardController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = AppBreakpoints.isDesktop(constraints.maxWidth)
            ? 3
            : AppBreakpoints.isTablet(constraints.maxWidth)
                ? 2
                : 1;
        const spacing = AppSpacing.md;
        final itemWidth = (constraints.maxWidth - (cols - 1) * spacing) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            SizedBox(
              width: itemWidth,
              child: GetBuilder<OrdersController>(
                builder: (ordersCtrl) => StatCard(
                  title: 'kpi_orders_revenue'.tr,
                  value: AppFormatters.money(ordersCtrl.totalRevenue),
                  subtitle: '${ordersCtrl.orders.length} ${'nav_orders'.tr}',
                  icon: AppIcons.wallet,
                  accentColor: c.primary,
                  onTap: () => dash.selectTab(1),
                ),
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: GetBuilder<OffersController>(
                builder: (offersCtrl) => GetBuilder<SettingsController>(
                  builder: (settingsCtrl) {
                    final totalCommission = settingsCtrl.commissionOf(
                      offersCtrl.doneOffersGross,
                    );
                    return StatCard(
                      title: 'kpi_app_commission'.tr,
                      value: AppFormatters.money(totalCommission),
                      subtitle:
                          '${settingsCtrl.commissionPercent.toStringAsFixed(0)}% · ${offersCtrl.doneOffersCount} ${'kpi_done_offers'.tr}',
                      icon: AppIcons.percent,
                      accentColor: c.success,
                      onTap: () => dash.selectTab(10),
                    );
                  },
                ),
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: GetBuilder<OrdersController>(
                builder: (ordersCtrl) => StatCard(
                  title: 'kpi_total_orders'.tr,
                  value: '${ordersCtrl.orders.length}',
                  subtitle: '${ordersCtrl.pendingCount} ${'kpi_pending'.tr}',
                  icon: AppIcons.orders,
                  accentColor: c.secondary,
                  onTap: () => dash.selectTab(1),
                ),
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: GetBuilder<TasksController>(
                builder: (tasksCtrl) => StatCard(
                  title: 'kpi_total_tasks'.tr,
                  value: '${tasksCtrl.tasks.length}',
                  subtitle: '${tasksCtrl.pendingCount} ${'kpi_pending'.tr}',
                  icon: AppIcons.tasks,
                  accentColor: c.warning,
                  onTap: () => dash.selectTab(3),
                ),
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: GetBuilder<ProvidersController>(
                builder: (providersCtrl) => StatCard(
                  title: 'kpi_providers'.tr,
                  value: '${providersCtrl.providers.length}',
                  icon: AppIcons.providers,
                  accentColor: c.info,
                  onTap: () => dash.selectTab(5),
                ),
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: GetBuilder<UsersController>(
                builder: (usersCtrl) => StatCard(
                  title: 'kpi_users'.tr,
                  value: '${usersCtrl.users.length}',
                  icon: AppIcons.users,
                  accentColor: c.primaryLight,
                  onTap: () => dash.selectTab(6),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
