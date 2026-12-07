import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/cards/app_card.dart';
import '../../../shared/widgets/feedback/app_empty_state.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../providers/controllers/providers_controller.dart';
import '../controllers/settings_controller.dart';

class ProviderEarningsTable extends StatelessWidget {
  const ProviderEarningsTable({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return GetBuilder<ProvidersController>(
      builder: (providersCtrl) => GetBuilder<OffersController>(
        builder: (offersCtrl) => GetBuilder<SettingsController>(
          builder: (settingsCtrl) {
            final rows = providersCtrl.providers.map((p) {
              final done = offersCtrl.doneOffersForProvider(p.email);
              final gross = done.fold<double>(0, (s, o) => s + o.price);
              final appFee = settingsCtrl.commissionOf(gross);
              final net = (gross - appFee).clamp(0, double.infinity).toDouble();
              return (
                name: p.name,
                email: p.email,
                doneCount: done.length,
                gross: gross,
                appFee: appFee,
                net: net,
              );
            }).toList()
              ..sort((a, b) => b.gross.compareTo(a.gross));

            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        AppIcons.wallet,
                        size: AppIconSize.md,
                        color: c.success,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'provider_payouts'.tr,
                        style: AppTextStyles.h5(color: c.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (rows.isEmpty)
                    const AppEmptyState(icon: AppIcons.wallet)
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          c.background.withValues(alpha: 0.7),
                        ),
                        columns: [
                          DataColumn(label: Text('provider'.tr)),
                          DataColumn(label: Text('done_offers'.tr)),
                          DataColumn(label: Text('gross_total'.tr)),
                          DataColumn(label: Text('app_commission'.tr)),
                          DataColumn(label: Text('net_payout'.tr)),
                        ],
                        rows: rows
                            .map(
                              (r) => DataRow(
                                cells: [
                                  DataCell(
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          r.name,
                                          style: AppTextStyles.body2(
                                            color: c.textPrimary,
                                          ).copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          r.email,
                                          style: AppTextStyles.caption(
                                            color: c.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  DataCell(Text('${r.doneCount}')),
                                  DataCell(Text(AppFormatters.money(r.gross))),
                                  DataCell(
                                    Text(
                                      AppFormatters.money(r.appFee),
                                      style: AppTextStyles.body2(color: c.error)
                                          .copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      AppFormatters.money(r.net),
                                      style: AppTextStyles.body2(
                                        color: c.success,
                                      ).copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
