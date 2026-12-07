import 'package:flutter/material.dart';
import '../../../core/constants/app_brand.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

enum AppBrandLogoStyle { mark, markWithName, wordmark }

/// Official RevoiTech logo used in login + sidebar.
class AppBrandLogo extends StatelessWidget {
  final double size;
  final AppBrandLogoStyle style;
  final Color? nameColor;
  final bool showName;
  final bool compact;

  const AppBrandLogo({
    super.key,
    this.size = 44,
    this.style = AppBrandLogoStyle.markWithName,
    this.nameColor,
    this.showName = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final useWordmark = style == AppBrandLogoStyle.wordmark;
    final mark = ClipRRect(
      borderRadius: AppRadius.mdBorder,
      child: ColoredBox(
        color: AppColors.white,
        child: Image.asset(
          useWordmark ? AppBrand.wordmarkAsset : AppBrand.logoAsset,
          width: size,
          height: size,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, __, ___) => Container(
            width: size,
            height: size,
            color: AppColors.primary,
            alignment: Alignment.center,
            child: Text(
              'R',
              style: AppTextStyles.h4(color: AppColors.white),
            ),
          ),
        ),
      ),
    );

    if (style == AppBrandLogoStyle.mark || !showName) return mark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: compact ? AppSpacing.sm : AppSpacing.md - 4),
        Flexible(
          child: Text(
            AppBrand.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (compact ? AppTextStyles.h5 : AppTextStyles.h3)(
              color: nameColor ?? c.textPrimary,
            ).copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.2),
          ),
        ),
      ],
    );
  }
}
