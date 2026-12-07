import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class AppStatusBadge extends StatelessWidget {
  final String status;

  const AppStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final normalized = status.trim().toLowerCase();

    final Color color;
    final String label;

    switch (normalized) {
      case 'done':
      case 'completed':
        color = c.success;
        label = 'status_done'.tr;
      case 'accepted':
        color = c.info;
        label = 'status_accepted'.tr;
      case 'confirmed':
        color = c.secondary;
        label = 'status_confirmed'.tr;
      case 'pending':
        color = c.warning;
        label = 'status_pending'.tr;
      case 'cancelled':
      case 'canceled':
        color = c.error;
        label = 'status_cancelled'.tr;
      case 'declined':
      case 'rejected':
        color = c.error;
        label = 'status_declined'.tr;
      default:
        color = c.textSecondary;
        label = status.isEmpty ? '—' : status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: AppRadius.fullBorder,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Text(
            label,
            style: AppTextStyles.caption(color: color),
          ),
        ],
      ),
    );
  }
}
