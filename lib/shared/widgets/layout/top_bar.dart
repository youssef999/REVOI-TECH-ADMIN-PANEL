import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../buttons/app_button.dart';

class AppTopBar extends StatelessWidget {
  final String title;
  final String adminEmail;
  final bool showMenuButton;
  final bool isDarkMode;
  final bool isArabic;
  final VoidCallback? onMenuTap;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;

  const AppTopBar({
    super.key,
    required this.title,
    required this.adminEmail,
    required this.isDarkMode,
    required this.isArabic,
    required this.onToggleTheme,
    required this.onToggleLanguage,
    this.showMenuButton = false,
    this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: Row(
        children: [
          if (showMenuButton) ...[
            AppIconButton(
              icon: AppIcons.menu,
              onPressed: onMenuTap,
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.h4(color: c.textPrimary),
            ),
          ),
          // Language toggle button
          InkWell(
            onTap: onToggleLanguage,
            borderRadius: AppRadius.mdBorder,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm + 4,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: c.background,
                borderRadius: AppRadius.mdBorder,
                border: Border.all(color: c.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AppIcons.language,
                    size: AppIconSize.sm,
                    color: c.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs + 2),
                  Text(
                    isArabic ? 'EN' : 'عربي',
                    style: AppTextStyles.caption(color: c.textPrimary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Theme toggle
          AppIconButton(
            icon: isDarkMode ? AppIcons.sun : AppIcons.moon,
            tooltip: isDarkMode ? 'light_mode'.tr : 'dark_mode'.tr,
            onPressed: onToggleTheme,
          ),
          const SizedBox(width: AppSpacing.md),
          // Admin chip
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm + 4,
              vertical: AppSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: c.background,
              borderRadius: AppRadius.fullBorder,
              border: Border.all(color: c.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: c.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    AppIcons.shield,
                    size: AppIconSize.sm,
                    color: AppColors.white,
                  ),
                ),
                if (MediaQuery.sizeOf(context).width >= 600) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'admin_role'.tr,
                        style: AppTextStyles.caption(color: c.textPrimary),
                      ),
                      Text(
                        adminEmail,
                        style: AppTextStyles.caption(color: c.textSecondary)
                            .copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
