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
import '../../../shared/widgets/inputs/app_search_field.dart';
import '../../../shared/widgets/layout/info_detail_row.dart';
import '../../../shared/widgets/layout/page_header.dart';
import '../../../shared/widgets/tables/app_data_table.dart';
import '../controllers/rates_controller.dart';
import '../models/rate_model.dart';

class RatesPage extends StatelessWidget {
  const RatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: GetBuilder<RatesController>(
        builder: (ctrl) {
          final items = ctrl.filteredRates;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: '${'nav_rates'.tr} (${items.length})',
                subtitle: 'rates_subtitle'.tr,
                actions: [
                  AppSearchField(
                    width: 260,
                    onChanged: ctrl.setSearchQuery,
                  ),
                ],
                filterBar: StatusFilterChips(
                  statuses: const ['0', '5', '4', '3', '2', '1'],
                  selected: '${ctrl.selectedStars}',
                  onSelected: (v) => ctrl.setStarFilter(int.tryParse(v) ?? 0),
                  labelBuilder: (s) => s == '0' ? 'all'.tr : '★ $s',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ctrl.isLoading
                    ? const AppLoader()
                    : ctrl.errorMessage != null
                        ? AppErrorState(
                            message: ctrl.errorMessage!,
                            onRetry: ctrl.listenRates,
                          )
                        : items.isEmpty
                            ? const AppEmptyState(icon: AppIcons.rates)
                            : AppDataTable<RateModel>(
                                items: items,
                                columns: [
                                  AppTableColumn(label: 'rating'.tr, width: 100),
                                  AppTableColumn(label: 'provider'.tr, width: 200),
                                  AppTableColumn(label: 'rater'.tr, width: 200),
                                  AppTableColumn(label: 'comment'.tr, width: 260),
                                  AppTableColumn(label: 'created_at'.tr, width: 145),
                                  AppTableColumn(label: 'actions'.tr, width: 80),
                                ],
                                rowBuilder: (ctx, r, _) => [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        AppIcons.rates,
                                        size: AppIconSize.sm,
                                        color: AppColors.star,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Text(
                                        '${r.rate} / 5',
                                        style: AppTextStyles.h6(
                                          color: c.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    r.providerEmail,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    r.raterEmail,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    r.comment.isEmpty ? '—' : r.comment,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    AppFormatters.dateTime(r.createdAt),
                                    style: AppTextStyles.caption(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  AppIconButton(
                                    icon: AppIcons.delete,
                                    tooltip: 'delete'.tr,
                                    color: c.error,
                                    onPressed: () async {
                                      final ok =
                                          await AppConfirmDialog.show(ctx);
                                      if (ok) await ctrl.deleteRate(r);
                                    },
                                  ),
                                ],
                                mobileCardBuilder: (ctx, r, _) => AppCard(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '★ ${r.rate} / 5',
                                            style: AppTextStyles.h6(
                                              color: AppColors.star,
                                            ),
                                          ),
                                          Text(
                                            AppFormatters.dateOnly(r.createdAt),
                                            style: AppTextStyles.caption(
                                              color: c.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        '${'provider'.tr}: ${r.providerEmail}',
                                        style: AppTextStyles.body2(
                                          color: c.textPrimary,
                                        ),
                                      ),
                                      if (r.comment.isNotEmpty)
                                        Text(
                                          r.comment,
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
}
