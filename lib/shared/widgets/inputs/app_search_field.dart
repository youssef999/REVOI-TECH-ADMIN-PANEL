import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class AppSearchField extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final String? hint;
  final TextEditingController? controller;
  final double? width;

  const AppSearchField({
    super.key,
    required this.onChanged,
    this.hint,
    this.controller,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final field = SizedBox(
      height: 44,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: AppTextStyles.body2(color: c.textPrimary),
        decoration: InputDecoration(
          hintText: hint ?? 'search'.tr,
          prefixIcon: Icon(
            AppIcons.search,
            size: AppIconSize.sm + 2,
            color: c.textSecondary,
          ),
          filled: true,
          fillColor: c.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          border: OutlineInputBorder(
            borderRadius: AppRadius.mdBorder,
            borderSide: BorderSide(color: c.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.mdBorder,
            borderSide: BorderSide(color: c.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppRadius.mdBorder,
            borderSide: BorderSide(color: c.primary, width: 1.5),
          ),
        ),
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: field);
    }
    return field;
  }
}
