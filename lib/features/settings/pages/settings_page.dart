import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/cards/app_card.dart';
import '../../../shared/widgets/layout/page_header.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../widgets/commission_card.dart';
import '../widgets/provider_earnings_table.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'nav_settings'.tr,
            subtitle: 'settings_subtitle'.tr,
          ),
          const SizedBox(height: AppSpacing.lg),
          const CommissionCard(),
          const SizedBox(height: AppSpacing.lg),
          const ProviderEarningsTable(),
          const SizedBox(height: AppSpacing.lg),
          GetBuilder<DashboardController>(
            id: DashboardController.updateShell,
            builder: (dash) => AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        AppIcons.settings,
                        size: AppIconSize.md,
                        color: c.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'appearance'.tr,
                        style: AppTextStyles.h5(color: c.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    children: [
                      AppButton(
                        label: dash.isDarkMode ? 'light_mode'.tr : 'dark_mode'.tr,
                        icon: dash.isDarkMode ? AppIcons.sun : AppIcons.moon,
                        variant: AppButtonVariant.outline,
                        onPressed: dash.toggleTheme,
                      ),
                      AppButton(
                        label: dash.isArabic
                            ? 'Switch to English'
                            : 'التبديل إلى العربية',
                        icon: AppIcons.language,
                        variant: AppButtonVariant.outline,
                        onPressed: dash.toggleLanguage,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
