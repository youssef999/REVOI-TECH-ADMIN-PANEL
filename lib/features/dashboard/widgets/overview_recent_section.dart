import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/breakpoints.dart';
import '../../../core/constants/saudi_cities.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/cards/app_card.dart';
import '../../../shared/widgets/feedback/app_status_badge.dart';
import '../../orders/controllers/orders_controller.dart';
import '../../tasks/controllers/tasks_controller.dart';
import '../controllers/dashboard_controller.dart';

class OverviewRecentSection extends StatelessWidget {
  const OverviewRecentSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = !AppBreakpoints.isMobile(constraints.maxWidth) &&
            constraints.maxWidth >= 900;

        final recentOrders = _RecentOrdersCard();
        final recentTasks = _RecentTasksCard();

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: recentOrders),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: recentTasks),
            ],
          );
        }
        return Column(
          children: [
            recentOrders,
            const SizedBox(height: AppSpacing.md),
            recentTasks,
          ],
        );
      },
    );
  }
}

class _RecentOrdersCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dash = Get.find<DashboardController>();

    return GetBuilder<OrdersController>(
      builder: (ctrl) {
        final recent = ctrl.orders.take(5).toList();
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(AppIcons.orders, size: AppIconSize.md, color: c.primary),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'recent_orders'.tr,
                        style: AppTextStyles.h5(color: c.textPrimary),
                      ),
                    ],
                  ),
                  AppButton(
                    label: 'view_all'.tr,
                    variant: AppButtonVariant.ghost,
                    compact: true,
                    onPressed: () => dash.selectTab(1),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (recent.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Center(
                    child: Text(
                      'no_data'.tr,
                      style: AppTextStyles.body2(color: c.textSecondary),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recent.length,
                  separatorBuilder: (_, __) => Divider(color: c.divider),
                  itemBuilder: (_, i) {
                    final order = recent[i];
                    return Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  order.userEmail,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.body2(color: c.textPrimary)
                                      .copyWith(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  AppFormatters.dateTime(order.createdAt),
                                  style: AppTextStyles.caption(
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            AppFormatters.money(
                              order.total,
                              currency: order.currency,
                            ),
                            style: AppTextStyles.body2(color: c.textPrimary)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          AppStatusBadge(status: order.status),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _RecentTasksCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dash = Get.find<DashboardController>();

    return GetBuilder<TasksController>(
      builder: (ctrl) {
        final recent = ctrl.tasks.take(5).toList();
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(AppIcons.tasks, size: AppIconSize.md, color: c.secondary),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'recent_tasks'.tr,
                        style: AppTextStyles.h5(color: c.textPrimary),
                      ),
                    ],
                  ),
                  AppButton(
                    label: 'view_all'.tr,
                    variant: AppButtonVariant.ghost,
                    compact: true,
                    onPressed: () => dash.selectTab(3),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (recent.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Center(
                    child: Text(
                      'no_data'.tr,
                      style: AppTextStyles.body2(color: c.textSecondary),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recent.length,
                  separatorBuilder: (_, __) => Divider(color: c.divider),
                  itemBuilder: (_, i) {
                    final task = recent[i];
                    return Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.taskName.isEmpty
                                      ? task.vehicleSummary
                                      : task.taskName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.body2(color: c.textPrimary)
                                      .copyWith(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  '${SaudiCities.labelFor(task.city)} • ${task.userEmail}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.caption(
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          AppStatusBadge(status: task.status),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
