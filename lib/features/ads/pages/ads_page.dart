import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/cards/app_card.dart';
import '../../../shared/widgets/feedback/app_confirm_dialog.dart';
import '../../../shared/widgets/feedback/app_empty_state.dart';
import '../../../shared/widgets/feedback/app_error_state.dart';
import '../../../shared/widgets/feedback/app_loader.dart';
import '../../../shared/widgets/inputs/app_search_field.dart';
import '../../../shared/widgets/layout/page_header.dart';
import '../../../shared/widgets/media/app_network_image.dart';
import '../../../shared/widgets/tables/app_data_table.dart';
import '../../../utils/link_helper.dart';
import '../controllers/ads_controller.dart';
import '../models/ad_model.dart';
import '../widgets/ad_form_dialog.dart';

class AdsPage extends StatelessWidget {
  const AdsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: GetBuilder<AdsController>(
        builder: (ctrl) {
          final items = ctrl.filteredAds;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: '${'nav_ads'.tr} (${items.length})',
                subtitle: 'ads_subtitle'.tr,
                actions: [
                  AppSearchField(
                    width: 240,
                    onChanged: ctrl.setSearchQuery,
                  ),
                  AppButton(
                    label: 'add_ad'.tr,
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
                            onRetry: ctrl.listenAds,
                          )
                        : items.isEmpty
                            ? AppEmptyState(
                                icon: AppIcons.ads,
                                action: AppButton(
                                  label: 'add_ad'.tr,
                                  icon: AppIcons.add,
                                  onPressed: () => _openForm(context),
                                ),
                              )
                            : AppDataTable<AdModel>(
                                items: items,
                                rowHeight: 74,
                                columns: [
                                  AppTableColumn(label: 'image'.tr, width: 110),
                                  AppTableColumn(label: 'name'.tr, width: 200),
                                  AppTableColumn(
                                    label: 'provider_email'.tr,
                                    width: 220,
                                  ),
                                  AppTableColumn(
                                    label: 'target_link'.tr,
                                    width: 220,
                                  ),
                                  AppTableColumn(label: 'actions'.tr, width: 110),
                                ],
                                rowBuilder: (ctx, ad, _) => [
                                  _bannerThumb(c, ad.image),
                                  Text(
                                    ad.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textPrimary,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    ad.providerEmail.isEmpty
                                        ? '—'
                                        : ad.providerEmail,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  ad.link.isNotEmpty
                                      ? InkWell(
                                          onTap: () => openLink(ad.link),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                AppIcons.externalLink,
                                                size: AppIconSize.sm,
                                                color: c.secondary,
                                              ),
                                              const SizedBox(width: AppSpacing.xs),
                                              Flexible(
                                                child: Text(
                                                  ad.link,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppTextStyles.caption(
                                                    color: c.secondary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : Text(
                                          '—',
                                          style: AppTextStyles.caption(
                                            color: c.textSecondary,
                                          ),
                                        ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AppIconButton(
                                        icon: AppIcons.edit,
                                        tooltip: 'edit'.tr,
                                        onPressed: () => _openForm(ctx, ad: ad),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      AppIconButton(
                                        icon: AppIcons.delete,
                                        tooltip: 'delete'.tr,
                                        color: c.error,
                                        onPressed: () =>
                                            _confirmDelete(ctx, ctrl, ad),
                                      ),
                                    ],
                                  ),
                                ],
                                mobileCardBuilder: (ctx, ad, _) => AppCard(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Row(
                                    children: [
                                      _bannerThumb(c, ad.image),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              ad.name,
                                              style: AppTextStyles.h6(
                                                color: c.textPrimary,
                                              ),
                                            ),
                                            Text(
                                              ad.providerEmail,
                                              style: AppTextStyles.caption(
                                                color: c.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      AppIconButton(
                                        icon: AppIcons.edit,
                                        onPressed: () => _openForm(ctx, ad: ad),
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

  Widget _bannerThumb(AppColorPalette c, String url) => AppNetworkImage(
        url: url,
        width: 88,
        height: 50,
        borderRadius: AppRadius.smBorder,
        errorWidget: _empty(c),
      );

  Widget _empty(AppColorPalette c) => Container(
        width: 88,
        height: 50,
        color: c.background,
        child: Icon(AppIcons.image, size: AppIconSize.md, color: c.textDisabled),
      );

  void _openForm(BuildContext context, {AdModel? ad}) {
    showDialog<void>(
      context: context,
      builder: (_) => AdFormDialog(ad: ad),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AdsController ctrl,
    AdModel ad,
  ) async {
    final ok = await AppConfirmDialog.show(context);
    if (ok) await ctrl.deleteAd(ad.id);
  }
}
