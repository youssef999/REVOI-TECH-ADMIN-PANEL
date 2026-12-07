import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/cards/app_card.dart';
import '../../../shared/widgets/feedback/app_confirm_dialog.dart';
import '../../../shared/widgets/feedback/app_empty_state.dart';
import '../../../shared/widgets/feedback/app_error_state.dart';
import '../../../shared/widgets/feedback/app_loader.dart';
import '../../../shared/widgets/feedback/app_status_badge.dart';
import '../../../shared/widgets/inputs/app_search_field.dart';
import '../../../shared/widgets/layout/info_detail_row.dart';
import '../../../shared/widgets/layout/page_header.dart';
import '../../../shared/widgets/tables/app_data_table.dart';
import '../controllers/orders_controller.dart';
import '../models/order_model.dart';
import '../widgets/order_details_dialog.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  static const List<String> _filters = [
    'all',
    'pending',
    'accepted',
    'done',
    'cancelled',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: GetBuilder<OrdersController>(
        builder: (ctrl) {
          final items = ctrl.filteredOrders;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: '${'nav_orders'.tr} (${items.length})',
                subtitle: 'orders_subtitle'.tr,
                actions: [
                  AppSearchField(
                    width: 280,
                    onChanged: ctrl.setSearchQuery,
                  ),
                ],
                filterBar: StatusFilterChips(
                  statuses: _filters,
                  selected: ctrl.selectedStatus,
                  onSelected: ctrl.setStatusFilter,
                  labelBuilder: (s) => s == 'all' ? 'all'.tr : 'status_$s'.tr,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ctrl.isLoading
                    ? const AppLoader()
                    : ctrl.errorMessage != null
                        ? AppErrorState(
                            message: ctrl.errorMessage!,
                            onRetry: ctrl.listenOrders,
                          )
                        : items.isEmpty
                            ? const AppEmptyState(icon: AppIcons.orders)
                            : AppDataTable<OrderModel>(
                                items: items,
                                onRowTap: (o) => _openDetails(context, o),
                                columns: [
                                  AppTableColumn(label: 'customer'.tr, width: 220),
                                  AppTableColumn(label: 'total'.tr, width: 130),
                                  AppTableColumn(label: 'status'.tr, width: 130),
                                  AppTableColumn(label: 'phone'.tr, width: 140),
                                  AppTableColumn(
                                    label: 'delivery_address'.tr,
                                    width: 220,
                                  ),
                                  AppTableColumn(label: 'created_at'.tr, width: 150),
                                  AppTableColumn(label: 'actions'.tr, width: 120),
                                ],
                                rowBuilder: (ctx, order, _) => [
                                  Text(
                                    order.userEmail,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textPrimary,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    AppFormatters.money(
                                      order.total,
                                      currency: order.currency,
                                    ),
                                    style: AppTextStyles.body2(
                                      color: c.primary,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  AppStatusBadge(status: order.status),
                                  Text(
                                    order.deliveryLocation.phone.isEmpty
                                        ? '—'
                                        : order.deliveryLocation.phone,
                                    style: AppTextStyles.body2(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    order.deliveryLocation.summary,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    AppFormatters.dateTime(order.createdAt),
                                    style: AppTextStyles.caption(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AppIconButton(
                                        icon: AppIcons.view,
                                        tooltip: 'view'.tr,
                                        onPressed: () =>
                                            _openDetails(ctx, order),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      AppIconButton(
                                        icon: AppIcons.delete,
                                        tooltip: 'delete'.tr,
                                        color: c.error,
                                        onPressed: () =>
                                            _confirmDelete(ctx, ctrl, order),
                                      ),
                                    ],
                                  ),
                                ],
                                mobileCardBuilder: (ctx, order, _) => AppCard(
                                  onTap: () => _openDetails(ctx, order),
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              order.userEmail,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTextStyles.h6(
                                                color: c.textPrimary,
                                              ),
                                            ),
                                          ),
                                          AppStatusBadge(status: order.status),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Text(
                                        AppFormatters.money(
                                          order.total,
                                          currency: order.currency,
                                        ),
                                        style: AppTextStyles.h5(
                                          color: c.primary,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        '${order.deliveryLocation.summary} • ${AppFormatters.dateTime(order.createdAt)}',
                                        style: AppTextStyles.caption(
                                          color: c.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openDetails(BuildContext context, OrderModel order) {
    showDialog<void>(
      context: context,
      builder: (_) => OrderDetailsDialog(order: order),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    OrdersController ctrl,
    OrderModel order,
  ) async {
    final ok = await AppConfirmDialog.show(context);
    if (ok) await ctrl.deleteOrder(order.id);
  }
}
