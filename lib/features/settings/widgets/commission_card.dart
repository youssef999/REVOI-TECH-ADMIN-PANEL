import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/cards/app_card.dart';
import '../../../shared/widgets/inputs/app_text_field.dart';
import '../controllers/settings_controller.dart';

class CommissionCard extends StatefulWidget {
  const CommissionCard({super.key});

  @override
  State<CommissionCard> createState() => _CommissionCardState();
}

class _CommissionCardState extends State<CommissionCard> {
  final _ctrl = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return GetBuilder<SettingsController>(
      builder: (settings) {
        if (!settings.isLoading && !_initialized) {
          _ctrl.text = settings.commissionPercent.toStringAsFixed(2);
          _initialized = true;
        }

        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(AppIcons.percent, size: AppIconSize.md, color: c.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'commission_settings'.tr,
                    style: AppTextStyles.h5(color: c.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'commission_hint'.tr,
                style: AppTextStyles.caption(color: c.textSecondary),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  SizedBox(
                    width: 280,
                    child: AppTextField(
                      controller: _ctrl,
                      label: 'commission_percent'.tr,
                      hint: '10',
                      prefixIcon: AppIcons.percent,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  AppButton(
                    label: 'save_commission'.tr,
                    icon: AppIcons.check,
                    isLoading: settings.isSaving,
                    onPressed: () {
                      final val = double.tryParse(_ctrl.text.trim());
                      if (val != null && val >= 0 && val <= 100) {
                        settings.saveCommission(val);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
