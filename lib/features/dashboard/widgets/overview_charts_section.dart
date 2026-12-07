import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/cards/chart_card.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../orders/controllers/orders_controller.dart';
import '../../tasks/controllers/tasks_controller.dart';

class OverviewChartsSection extends StatelessWidget {
  const OverviewChartsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = !AppBreakpoints.isMobile(constraints.maxWidth) &&
            constraints.maxWidth >= 900;

        final statusChart = _StatusBarChart();
        final offersChart = _OffersPieChart();

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: statusChart),
              const SizedBox(width: AppSpacing.md),
              Expanded(flex: 2, child: offersChart),
            ],
          );
        }
        return Column(
          children: [
            statusChart,
            const SizedBox(height: AppSpacing.md),
            offersChart,
          ],
        );
      },
    );
  }
}

class _StatusBarChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return GetBuilder<OrdersController>(
      builder: (ordersCtrl) => GetBuilder<TasksController>(
        builder: (tasksCtrl) {
          final orderPending = ordersCtrl.pendingCount.toDouble();
          final orderAccepted =
              ordersCtrl.orders.where((o) => o.status == 'accepted').length.toDouble();
          final orderDone =
              ordersCtrl.orders.where((o) => o.status == 'done').length.toDouble();
          final orderCancelled =
              ordersCtrl.orders.where((o) => o.status == 'cancelled').length.toDouble();

          final taskPending = tasksCtrl.pendingCount.toDouble();
          final taskAccepted =
              tasksCtrl.tasks.where((t) => t.status == 'accepted').length.toDouble();
          final taskDone =
              tasksCtrl.tasks.where((t) => t.status == 'done').length.toDouble();
          final taskCancelled =
              tasksCtrl.tasks.where((t) => t.status == 'cancelled').length.toDouble();

          final allValues = [
            orderPending,
            orderAccepted,
            orderDone,
            orderCancelled,
            taskPending,
            taskAccepted,
            taskDone,
            taskCancelled,
          ];
          final maxY = allValues.fold<double>(4, (m, v) => v > m ? v : m) + 2;

          final labels = [
            'status_pending'.tr,
            'status_accepted'.tr,
            'status_done'.tr,
            'status_cancelled'.tr,
          ];
          final orderSeries = [orderPending, orderAccepted, orderDone, orderCancelled];
          final taskSeries = [taskPending, taskAccepted, taskDone, taskCancelled];

          return ChartCard(
            title: 'chart_orders_tasks'.tr,
            icon: AppIcons.chart,
            height: 250,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _LegendDot(color: c.primary, label: 'nav_orders'.tr),
                const SizedBox(width: AppSpacing.md),
                _LegendDot(color: c.secondary, label: 'nav_tasks'.tr),
              ],
            ),
            child: BarChart(
              BarChartData(
                maxY: maxY,
                gridData: FlGridData(
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: c.divider,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (v, _) => Text(
                        v.toInt().toString(),
                        style: AppTextStyles.caption(color: c.textSecondary),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (v, _) {
                        final idx = v.toInt();
                        if (idx < 0 || idx >= labels.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            labels[idx],
                            style: AppTextStyles.caption(color: c.textSecondary),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(
                  4,
                  (i) => BarChartGroupData(
                    x: i,
                    barsSpace: 6,
                    barRods: [
                      BarChartRodData(
                        toY: orderSeries[i],
                        width: 14,
                        color: c.primary,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                      BarChartRodData(
                        toY: taskSeries[i],
                        width: 14,
                        color: c.secondary,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OffersPieChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return GetBuilder<OffersController>(
      builder: (offersCtrl) {
        final pending = offersCtrl.offers.where((o) => o.status == 'pending').length;
        final accepted = offersCtrl.offers.where((o) => o.status == 'accepted').length;
        final done = offersCtrl.offers.where((o) => o.status == 'done').length;
        final declined = offersCtrl.offers
            .where((o) => o.status == 'declined' || o.status == 'cancelled')
            .length;
        final total = pending + accepted + done + declined;

        return ChartCard(
          title: 'nav_offers'.tr,
          subtitle: '${'total'.tr}: $total',
          icon: AppIcons.pieChart,
          height: 250,
          child: total == 0
              ? Center(
                  child: Text(
                    'no_data'.tr,
                    style: AppTextStyles.body2(color: c.textSecondary),
                  ),
                )
              : Row(
                  children: [
                    Expanded(
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 42,
                          sections: [
                            if (pending > 0)
                              PieChartSectionData(
                                value: pending.toDouble(),
                                color: c.warning,
                                title: '$pending',
                                radius: 46,
                                titleStyle:
                                    AppTextStyles.caption(color: AppColors.white),
                              ),
                            if (accepted > 0)
                              PieChartSectionData(
                                value: accepted.toDouble(),
                                color: c.info,
                                title: '$accepted',
                                radius: 46,
                                titleStyle:
                                    AppTextStyles.caption(color: AppColors.white),
                              ),
                            if (done > 0)
                              PieChartSectionData(
                                value: done.toDouble(),
                                color: c.success,
                                title: '$done',
                                radius: 46,
                                titleStyle:
                                    AppTextStyles.caption(color: AppColors.white),
                              ),
                            if (declined > 0)
                              PieChartSectionData(
                                value: declined.toDouble(),
                                color: c.error,
                                title: '$declined',
                                radius: 46,
                                titleStyle:
                                    AppTextStyles.caption(color: AppColors.white),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _LegendDot(
                          color: c.warning,
                          label: '${'status_pending'.tr} ($pending)',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _LegendDot(
                          color: c.info,
                          label: '${'status_accepted'.tr} ($accepted)',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _LegendDot(
                          color: c.success,
                          label: '${'status_done'.tr} ($done)',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _LegendDot(
                          color: c.error,
                          label: '${'status_declined'.tr} ($declined)',
                        ),
                      ],
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs + 2),
        Text(label, style: AppTextStyles.caption(color: c.textSecondary)),
      ],
    );
  }
}
