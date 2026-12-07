import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class AppDropdownItem<T> {
  final T value;
  final String label;

  const AppDropdownItem({required this.value, required this.label});
}

class AppDropdown<T> extends StatelessWidget {
  final T? value;
  final List<AppDropdownItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final String? hint;
  final double? width;
  final String? Function(T?)? validator;

  const AppDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.label,
    this.hint,
    this.width,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasValidValue =
        value != null && items.any((item) => item.value == value);

    final dropdown = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(label!, style: AppTextStyles.caption(color: c.textSecondary)),
          const SizedBox(height: AppSpacing.xs + 2),
        ],
        DropdownButtonFormField<T>(
          initialValue: hasValidValue ? value : null,
          isExpanded: true,
          validator: validator,
          dropdownColor: c.surface,
          icon: Icon(
            AppIcons.chevronDown,
            size: AppIconSize.sm,
            color: c.textSecondary,
          ),
          style: AppTextStyles.body2(color: c.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: c.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 2,
            ),
            border: OutlineInputBorder(
              borderRadius: AppRadius.mdBorder,
              borderSide: BorderSide(color: c.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.mdBorder,
              borderSide: BorderSide(color: c.border),
            ),
          ),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item.value,
                  child: Text(
                    item.label,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body2(color: c.textPrimary),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );

    return width != null ? SizedBox(width: width, child: dropdown) : dropdown;
  }
}
