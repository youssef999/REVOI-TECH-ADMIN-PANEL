import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class DetailSectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const DetailSectionTitle({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Icon(icon, size: AppIconSize.md, color: c.primary),
        const SizedBox(width: AppSpacing.sm),
        Text(title, style: AppTextStyles.h5(color: c.textPrimary)),
      ],
    );
  }
}

class DetailInfoGroup extends StatelessWidget {
  final List<Widget> children;

  const DetailInfoGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class DetailInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const DetailInfoRow({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: AppTextStyles.caption(color: c.textSecondary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: SelectableText(
              value.trim().isEmpty ? '—' : value,
              style: AppTextStyles.body2(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class StatusFilterChips extends StatelessWidget {
  final List<String> statuses;
  final String selected;
  final ValueChanged<String> onSelected;
  final String Function(String status) labelBuilder;

  const StatusFilterChips({
    super.key,
    required this.statuses,
    required this.selected,
    required this.onSelected,
    required this.labelBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: statuses.map((s) {
        final isSelected = selected == s;
        return InkWell(
          onTap: () => onSelected(s),
          borderRadius: AppRadius.fullBorder,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? c.primary.withValues(alpha: 0.14)
                  : c.background,
              borderRadius: AppRadius.fullBorder,
              border: Border.all(
                color: isSelected ? c.primary : c.border,
              ),
            ),
            child: Text(
              labelBuilder(s),
              style: AppTextStyles.caption(
                color: isSelected ? c.primary : c.textSecondary,
              ).copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
