import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/saudi_cities.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/cards/app_card.dart';
import '../../../shared/widgets/feedback/app_confirm_dialog.dart';
import '../../../shared/widgets/feedback/app_empty_state.dart';
import '../../../shared/widgets/feedback/app_error_state.dart';
import '../../../shared/widgets/feedback/app_loader.dart';
import '../../../shared/widgets/inputs/app_dropdown.dart';
import '../../../shared/widgets/inputs/app_search_field.dart';
import '../../../shared/widgets/layout/page_header.dart';
import '../../../shared/widgets/media/app_network_image.dart';
import '../../../shared/widgets/tables/app_data_table.dart';
import '../controllers/providers_controller.dart';
import '../models/provider_model.dart';
import '../widgets/provider_details_dialog.dart';
import '../widgets/provider_form_dialog.dart';

class ProvidersPage extends StatelessWidget {
  const ProvidersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: GetBuilder<ProvidersController>(
        builder: (ctrl) {
          final items = ctrl.filteredProviders;
          final cityItems = [
            AppDropdownItem(value: 'all', label: 'all_cities'.tr),
            ...SaudiCities.translationKeys.map(
              (k) => AppDropdownItem(value: k, label: k.tr),
            ),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: '${'nav_providers'.tr} (${items.length})',
                subtitle: 'providers_subtitle'.tr,
                actions: [
                  AppSearchField(
                    width: 240,
                    onChanged: ctrl.setSearchQuery,
                  ),
                  AppDropdown<String>(
                    width: 190,
                    value: ctrl.selectedCity,
                    items: cityItems,
                    onChanged: (v) {
                      if (v != null) ctrl.setCityFilter(v);
                    },
                  ),
                  AppButton(
                    label: 'add_provider'.tr,
                    icon: AppIcons.add,
                    onPressed: () => _openForm(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ctrl.isLoading
                    ? const AppLoader()
                    : ctrl.errorMessage != null
                        ? AppErrorState(
                            message: ctrl.errorMessage!,
                            onRetry: ctrl.listenProviders,
                          )
                        : items.isEmpty
                            ? const AppEmptyState(icon: AppIcons.providers)
                            : AppDataTable<ProviderModel>(
                                items: items,
                                onRowTap: (p) => _openDetails(context, p),
                                columns: [
                                  AppTableColumn(label: 'name'.tr, width: 210),
                                  AppTableColumn(label: 'email'.tr, width: 210),
                                  AppTableColumn(label: 'phone'.tr, width: 140),
                                  AppTableColumn(label: 'city'.tr, width: 130),
                                  AppTableColumn(label: 'rating'.tr, width: 90),
                                  AppTableColumn(label: 'actions'.tr, width: 145),
                                ],
                                rowBuilder: (ctx, p, _) => [
                                  Row(
                                    children: [
                                      AppNetworkImage.avatar(
                                        url: p.image,
                                        size: 36,
                                        errorWidget: CircleAvatar(
                                          radius: 18,
                                          backgroundColor:
                                              c.primary.withValues(alpha: 0.14),
                                          child: Icon(
                                            AppIcons.providers,
                                            size: AppIconSize.sm,
                                            color: c.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Text(
                                          p.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.body2(
                                            color: c.textPrimary,
                                          ).copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    p.email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    p.phone,
                                    style: AppTextStyles.body2(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    SaudiCities.labelFor(p.city).isEmpty
                                        ? '—'
                                        : SaudiCities.labelFor(p.city),
                                    style: AppTextStyles.body2(
                                      color: c.textPrimary,
                                    ),
                                  ),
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
                                        p.rate.toStringAsFixed(1),
                                        style: AppTextStyles.h6(
                                          color: c.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AppIconButton(
                                        icon: AppIcons.view,
                                        tooltip: 'view'.tr,
                                        onPressed: () => _openDetails(ctx, p),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      AppIconButton(
                                        icon: AppIcons.edit,
                                        tooltip: 'edit'.tr,
                                        onPressed: () =>
                                            _openForm(ctx, provider: p),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      AppIconButton(
                                        icon: AppIcons.delete,
                                        tooltip: 'delete'.tr,
                                        color: c.error,
                                        onPressed: () =>
                                            _confirmDelete(ctx, ctrl, p),
                                      ),
                                    ],
                                  ),
                                ],
                                mobileCardBuilder: (ctx, p, _) => AppCard(
                                  onTap: () => _openDetails(ctx, p),
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Row(
                                    children: [
                                      AppNetworkImage.avatar(
                                        url: p.image,
                                        size: 44,
                                        errorWidget: CircleAvatar(
                                          radius: 22,
                                          backgroundColor:
                                              c.primary.withValues(alpha: 0.14),
                                          child: Icon(
                                            AppIcons.providers,
                                            color: c.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              p.name,
                                              style: AppTextStyles.h6(
                                                color: c.textPrimary,
                                              ),
                                            ),
                                            Text(
                                              '${SaudiCities.labelFor(p.city)} • ★ ${p.rate.toStringAsFixed(1)}',
                                              style: AppTextStyles.caption(
                                                color: c.textSecondary,
                                              ),
                                            ),
                                          ],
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

  void _openForm(BuildContext context, {ProviderModel? provider}) {
    showDialog<void>(
      context: context,
      builder: (_) => ProviderFormDialog(provider: provider),
    );
  }

  void _openDetails(BuildContext context, ProviderModel provider) {
    showDialog<void>(
      context: context,
      builder: (_) => ProviderDetailsDialog(provider: provider),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ProvidersController ctrl,
    ProviderModel p,
  ) async {
    final ok = await AppConfirmDialog.show(context);
    if (ok) await ctrl.deleteProvider(p.id);
  }
}
