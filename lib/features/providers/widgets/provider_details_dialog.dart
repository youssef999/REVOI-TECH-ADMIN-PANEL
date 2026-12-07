import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/saudi_cities.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/feedback/app_loader.dart';
import '../../../shared/widgets/layout/info_detail_row.dart';
import '../../../shared/widgets/media/app_network_image.dart';
import '../../../utils/link_helper.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../rates/controllers/rates_controller.dart';
import '../../settings/controllers/settings_controller.dart';
import '../controllers/providers_controller.dart';
import '../models/portfolio_model.dart';
import '../models/provider_model.dart';

class ProviderDetailsDialog extends StatefulWidget {
  final ProviderModel provider;

  const ProviderDetailsDialog({super.key, required this.provider});

  @override
  State<ProviderDetailsDialog> createState() => _ProviderDetailsDialogState();
}

class _ProviderDetailsDialogState extends State<ProviderDetailsDialog> {
  List<PortfolioModel> _portfolio = [];
  bool _loadingPortfolio = true;

  @override
  void initState() {
    super.initState();
    _loadPortfolio();
  }

  Future<void> _loadPortfolio() async {
    final items = await Get.find<ProvidersController>()
        .fetchPortfolio(widget.provider.email);
    if (mounted) {
      setState(() {
        _portfolio = items;
        _loadingPortfolio = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = widget.provider;
    final doneOffers =
        Get.find<OffersController>().doneOffersForProvider(p.email);
    final settings = Get.find<SettingsController>();
    final gross = doneOffers.fold<double>(0, (s, o) => s + o.price);
    final totalComm = settings.commissionOf(gross);
    final net = (gross - totalComm).clamp(0, double.infinity);
    final reviews = Get.find<RatesController>().ratesForProvider(p.email);

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 800),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  AppNetworkImage.avatar(
                    url: p.image,
                    size: 52,
                    errorWidget: CircleAvatar(
                      radius: 26,
                      backgroundColor: c.primary.withValues(alpha: 0.14),
                      child: Icon(AppIcons.providers, color: c.primary),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: AppTextStyles.h4(color: c.textPrimary)),
                        Text(
                          '${SaudiCities.labelFor(p.city)} • ★ ${p.rate.toStringAsFixed(1)}',
                          style: AppTextStyles.caption(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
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
                      DetailInfoGroup(
                        children: [
                          DetailInfoRow(label: 'email'.tr, value: p.email),
                          DetailInfoRow(label: 'phone'.tr, value: p.phone),
                          DetailInfoRow(
                            label: 'city'.tr,
                            value: SaudiCities.labelFor(p.city),
                          ),
                          DetailInfoRow(
                            label: 'description'.tr,
                            value: p.description,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DetailSectionTitle(
                        title: 'provider_earnings'.tr,
                        icon: AppIcons.wallet,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DetailInfoGroup(
                        children: [
                          DetailInfoRow(
                            label: 'done_offers'.tr,
                            value: '${doneOffers.length}',
                          ),
                          DetailInfoRow(
                            label: 'gross_total'.tr,
                            value: AppFormatters.money(gross),
                          ),
                          DetailInfoRow(
                            label: 'app_commission'.tr,
                            value: AppFormatters.money(totalComm),
                          ),
                          DetailInfoRow(
                            label: 'net_payout'.tr,
                            value: AppFormatters.money(net),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DetailSectionTitle(
                        title: '${'portfolio_items'.tr} (${_portfolio.length})',
                        icon: AppIcons.portfolio,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (_loadingPortfolio)
                        const AppLoader(size: 24)
                      else if (_portfolio.isEmpty)
                        Text(
                          'no_data'.tr,
                          style: AppTextStyles.body2(color: c.textSecondary),
                        )
                      else
                        ..._portfolio.map(
                          (item) => Container(
                            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: c.background,
                              borderRadius: AppRadius.mdBorder,
                              border: Border.all(color: c.border),
                            ),
                            child: Row(
                              children: [
                                if (item.thumbnailUrl != null) ...[
                                  AppNetworkImage(
                                    url: item.thumbnailUrl!,
                                    width: 56,
                                    height: 56,
                                    borderRadius: AppRadius.smBorder,
                                    errorWidget: const SizedBox.shrink(),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: AppTextStyles.h6(
                                          color: c.textPrimary,
                                        ),
                                      ),
                                      if (item.description.isNotEmpty)
                                        Text(
                                          item.description,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.caption(
                                            color: c.textSecondary,
                                          ),
                                        ),
                                      if (item.instaLink.isNotEmpty ||
                                          item.tikTokLink.isNotEmpty ||
                                          item.faceLink.isNotEmpty)
                                        Wrap(
                                          spacing: AppSpacing.sm,
                                          children: [
                                            if (item.instaLink.isNotEmpty)
                                              TextButton(
                                                onPressed: () =>
                                                    openLink(item.instaLink),
                                                child: const Text('Instagram'),
                                              ),
                                            if (item.tikTokLink.isNotEmpty)
                                              TextButton(
                                                onPressed: () =>
                                                    openLink(item.tikTokLink),
                                                child: const Text('TikTok'),
                                              ),
                                            if (item.faceLink.isNotEmpty)
                                              TextButton(
                                                onPressed: () =>
                                                    openLink(item.faceLink),
                                                child: const Text('Facebook'),
                                              ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                                AppIconButton(
                                  icon: AppIcons.delete,
                                  color: c.error,
                                  onPressed: () async {
                                    final ok = await Get.find<
                                            ProvidersController>()
                                        .deletePortfolioItem(item.id);
                                    if (ok) _loadPortfolio();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.md),
                      DetailSectionTitle(
                        title: '${'provider_reviews'.tr} (${reviews.length})',
                        icon: AppIcons.rates,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (reviews.isEmpty)
                        Text(
                          'no_data'.tr,
                          style: AppTextStyles.body2(color: c.textSecondary),
                        )
                      else
                        ...reviews.take(5).map(
                              (r) => Container(
                                margin:
                                    const EdgeInsets.only(bottom: AppSpacing.xs),
                                padding: const EdgeInsets.all(AppSpacing.sm + 4),
                                decoration: BoxDecoration(
                                  color: c.background,
                                  borderRadius: AppRadius.smBorder,
                                  border: Border.all(color: c.border),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      '★ ${r.rate}',
                                      style: AppTextStyles.h6(
                                        color: AppColors.star,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Text(
                                        r.comment.isNotEmpty
                                            ? r.comment
                                            : r.raterEmail,
                                        style: AppTextStyles.body2(
                                          color: c.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
