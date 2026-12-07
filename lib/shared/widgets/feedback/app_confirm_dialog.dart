import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../buttons/app_button.dart';

class AppConfirmDialog {
  AppConfirmDialog._();

  static Future<bool> show(
    BuildContext context, {
    String? title,
    String? message,
    String? confirmLabel,
    bool isDanger = true,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final c = ctx.colors;
        return Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm + 2),
                        decoration: BoxDecoration(
                          color: (isDanger ? c.error : c.primary)
                              .withValues(alpha: 0.12),
                          borderRadius: AppRadius.mdBorder,
                        ),
                        child: Icon(
                          isDanger ? AppIcons.warning : AppIcons.info,
                          color: isDanger ? c.error : c.primary,
                          size: AppIconSize.lg,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          title ?? 'delete_confirm_title'.tr,
                          style: AppTextStyles.h5(color: c.textPrimary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    message ?? 'delete_confirm_body'.tr,
                    style: AppTextStyles.body2(color: c.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppButton(
                        label: 'cancel'.tr,
                        variant: AppButtonVariant.outline,
                        compact: true,
                        onPressed: () => Navigator.of(ctx).pop(false),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppButton(
                        label: confirmLabel ?? 'delete'.tr,
                        variant: isDanger
                            ? AppButtonVariant.danger
                            : AppButtonVariant.primary,
                        compact: true,
                        onPressed: () => Navigator.of(ctx).pop(true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    return result == true;
  }
}
