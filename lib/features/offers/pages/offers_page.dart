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
import '../controllers/offers_controller.dart';
import '../models/offer_model.dart';
import '../widgets/offer_details_dialog.dart';

class OffersPage extends StatelessWidget {
  const OffersPage({super.key});

  static const List<String> _filters = [
    'all',
    'pending',
    'accepted',
    'done',
    'declined',
    'cancelled',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: GetBuilder<OffersController>(
        builder: (ctrl) {
          final items = ctrl.filteredOffers;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: '${'nav_offers'.tr} (${items.length})',
                subtitle: 'offers_subtitle'.tr,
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
                            onRetry: ctrl.listenOffers,
                          )
                        : items.isEmpty
                            ? const AppEmptyState(icon: AppIcons.offers)
                            : AppDataTable<OfferModel>(
                                items: items,
                                onRowTap: (o) => _openDetails(context, o),
                                columns: [
                                  AppTableColumn(label: 'provider'.tr, width: 220),
                                  AppTableColumn(label: 'task_id'.tr, width: 170),
                                  AppTableColumn(label: 'price'.tr, width: 120),
                                  AppTableColumn(
                                    label: 'installation_type'.tr,
                                    width: 120,
                                  ),
                                  AppTableColumn(label: 'status'.tr, width: 125),
                                  AppTableColumn(label: 'created_at'.tr, width: 145),
                                  AppTableColumn(label: 'actions'.tr, width: 110),
                                ],
                                rowBuilder: (ctx, offer, _) => [
                                  Text(
                                    offer.providerEmail,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textPrimary,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    offer.taskId,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    AppFormatters.money(offer.price),
                                    style: AppTextStyles.body2(color: c.primary)
                                        .copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    offer.installationType == 'store'
                                        ? 'install_store'.tr
                                        : offer.installationType == 'home'
                                            ? 'install_home'.tr
                                            : '—',
                                    style: AppTextStyles.body2(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  AppStatusBadge(status: offer.status),
                                  Text(
                                    AppFormatters.dateTime(offer.createdAt),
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
                                            _openDetails(ctx, offer),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      AppIconButton(
                                        icon: AppIcons.delete,
                                        tooltip: 'delete'.tr,
                                        color: c.error,
                                        onPressed: () =>
                                            _confirmDelete(ctx, ctrl, offer),
                                      ),
                                    ],
                                  ),
                                ],
                                mobileCardBuilder: (ctx, offer, _) => AppCard(
                                  onTap: () => _openDetails(ctx, offer),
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
                                              offer.providerEmail,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTextStyles.h6(
                                                color: c.textPrimary,
                                              ),
                                            ),
                                          ),
                                          AppStatusBadge(status: offer.status),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        AppFormatters.money(offer.price),
                                        style: AppTextStyles.h5(
                                          color: c.primary,
                                        ),
                                      ),
                                      Text(
                                        '${'task_id'.tr}: ${offer.taskId}',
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

  void _openDetails(BuildContext context, OfferModel offer) {
    showDialog<void>(
      context: context,
      builder: (_) => OfferDetailsDialog(offer: offer),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    OffersController ctrl,
    OfferModel offer,
  ) async {
    final ok = await AppConfirmDialog.show(context);
    if (ok) await ctrl.deleteOffer(offer.id);
  }
}
