import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/feedback/app_status_badge.dart';
import '../../../shared/widgets/inputs/app_dropdown.dart';
import '../../../shared/widgets/layout/info_detail_row.dart';
import '../../../shared/widgets/media/app_network_image.dart';
import '../controllers/orders_controller.dart';
import '../models/order_model.dart';

class OrderDetailsDialog extends StatefulWidget {
  final OrderModel order;

  const OrderDetailsDialog({super.key, required this.order});

  @override
  State<OrderDetailsDialog> createState() => _OrderDetailsDialogState();
}

class _OrderDetailsDialogState extends State<OrderDetailsDialog> {
  late String _status;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _status = OrderModel.validStatuses.contains(widget.order.status)
        ? widget.order.status
        : 'confirmed';
  }

  Future<void> _updateStatus() async {
    setState(() => _saving = true);
    final ok = await Get.find<OrdersController>()
        .updateOrderStatus(widget.order.id, _status);
    if (mounted) {
      setState(() => _saving = false);
      if (ok) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final order = widget.order;
    final loc = order.deliveryLocation;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 760),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'order_details'.tr,
                          style: AppTextStyles.h4(color: c.textPrimary),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '#${order.id}',
                          style: AppTextStyles.caption(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  AppStatusBadge(status: order.status),
                  const SizedBox(width: AppSpacing.sm),
                  AppIconButton(
                    icon: AppIcons.close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Divider(color: c.divider),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DetailSectionTitle(
                        title: 'delivery_address'.tr,
                        icon: AppIcons.location,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DetailInfoGroup(
                        children: [
                          DetailInfoRow(label: 'customer'.tr, value: order.userEmail),
                          DetailInfoRow(label: 'phone'.tr, value: loc.phone),
                          DetailInfoRow(label: 'street'.tr, value: loc.street),
                          DetailInfoRow(label: 'floor'.tr, value: loc.floor),
                          DetailInfoRow(label: 'apartment'.tr, value: loc.apartment),
                          if (loc.nationalAddressShort.isNotEmpty)
                            DetailInfoRow(
                              label: 'national_address'.tr,
                              value: loc.nationalAddressShort,
                            ),
                          if (loc.notes.isNotEmpty)
                            DetailInfoRow(label: 'notes'.tr, value: loc.notes),
                          DetailInfoRow(
                            label: 'created_at'.tr,
                            value: AppFormatters.dateTime(order.createdAt),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      DetailSectionTitle(
                        title: '${'ordered_items'.tr} (${order.items.length})',
                        icon: AppIcons.products,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ...order.items.map(
                        (item) => Container(
                          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                          padding: const EdgeInsets.all(AppSpacing.md - 4),
                          decoration: BoxDecoration(
                            color: c.background,
                            borderRadius: AppRadius.mdBorder,
                            border: Border.all(color: c.border),
                          ),
                          child: Row(
                            children: [
                              AppNetworkImage(
                                url: item.imageUrl,
                                width: 52,
                                height: 52,
                                borderRadius: AppRadius.smBorder,
                                errorWidget: _placeholder(c),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: AppTextStyles.body2(
                                        color: c.textPrimary,
                                      ).copyWith(fontWeight: FontWeight.w700),
                                    ),
                                    Text(
                                      '${'quantity'.tr}: ${item.quantity} × ${AppFormatters.money(item.unitPrice, currency: order.currency)}',
                                      style: AppTextStyles.caption(
                                        color: c.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                AppFormatters.money(
                                  item.lineTotal,
                                  currency: order.currency,
                                ),
                                style: AppTextStyles.h6(color: c.primary),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: c.primary.withValues(alpha: 0.08),
                          borderRadius: AppRadius.mdBorder,
                          border: Border.all(
                            color: c.primary.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'total'.tr,
                              style: AppTextStyles.h5(color: c.textPrimary),
                            ),
                            Text(
                              AppFormatters.money(
                                order.total,
                                currency: order.currency,
                              ),
                              style: AppTextStyles.h4(color: c.primary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Divider(color: c.divider),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppDropdown<String>(
                      value: _status,
                      label: 'change_status'.tr,
                      items: OrderModel.validStatuses
                          .map(
                            (s) => AppDropdownItem(
                              value: s,
                              label: 'status_$s'.tr,
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _status = v);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.lg - 4),
                    child: AppButton(
                      label: 'save'.tr,
                      icon: AppIcons.check,
                      isLoading: _saving,
                      onPressed: _updateStatus,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder(AppColorPalette c) => Container(
        width: 52,
        height: 52,
        color: c.surface,
        child: Icon(AppIcons.image, size: AppIconSize.md, color: c.textDisabled),
      );
}
