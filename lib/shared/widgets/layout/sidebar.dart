import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../media/app_brand_logo.dart';

class SidebarNavItem {
  final String titleKey;
  final IconData icon;
  final int badgeCount;

  const SidebarNavItem({
    required this.titleKey,
    required this.icon,
    this.badgeCount = 0,
  });
}

class AppSidebar extends StatelessWidget {
  final List<SidebarNavItem> items;
  final int selectedIndex;
  final bool isCollapsed;
  final ValueChanged<int> onItemSelected;
  final VoidCallback? onToggleCollapse;
  final VoidCallback onSignOut;

  const AppSidebar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.isCollapsed,
    required this.onItemSelected,
    required this.onSignOut,
    this.onToggleCollapse,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final width = isCollapsed ? 80.0 : 256.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: width,
      decoration: BoxDecoration(
        color: c.sidebar,
        border: BorderDirectional(
          end: BorderSide(color: AppColors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Column(
        children: [
          // Brand Header
          Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                if (isCollapsed)
                  const AppBrandLogo(
                    size: 36,
                    showName: false,
                    compact: true,
                  )
                else
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppBrandLogo(
                          size: 34,
                          nameColor: AppColors.white,
                          compact: true,
                        ),
                        Text(
                          'admin_panel'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Navigation List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm + 4,
                vertical: AppSpacing.md,
              ),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xs),
              itemBuilder: (ctx, index) {
                final item = items[index];
                final selected = index == selectedIndex;
                return _SidebarTile(
                  item: item,
                  selected: selected,
                  isCollapsed: isCollapsed,
                  onTap: () => onItemSelected(index),
                );
              },
            ),
          ),

          // Footer Controls
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm + 4),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            child: Column(
              children: [
                if (onToggleCollapse != null) ...[
                  _SidebarAction(
                    icon: isCollapsed
                        ? AppIcons.chevronRight
                        : AppIcons.chevronLeft,
                    label: isCollapsed ? '' : 'close'.tr,
                    isCollapsed: isCollapsed,
                    color: AppColors.darkTextSecondary,
                    onTap: onToggleCollapse!,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                _SidebarAction(
                  icon: AppIcons.logout,
                  label: 'sign_out'.tr,
                  isCollapsed: isCollapsed,
                  color: AppColors.primaryLight,
                  onTap: onSignOut,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  final SidebarNavItem item;
  final bool selected;
  final bool isCollapsed;
  final VoidCallback onTap;

  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.isCollapsed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final label = item.titleKey.tr;
    final fg = selected ? AppColors.white : AppColors.darkTextSecondary;

    final content = InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdBorder,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(
          horizontal: isCollapsed ? AppSpacing.sm : AppSpacing.md - 2,
          vertical: AppSpacing.sm + 4,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.transparent,
          borderRadius: AppRadius.mdBorder,
        ),
        child: Row(
          mainAxisAlignment: isCollapsed
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            Icon(item.icon, size: AppIconSize.md, color: fg),
            if (!isCollapsed) ...[
              const SizedBox(width: AppSpacing.md - 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body2(color: fg).copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (item.badgeCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.white.withValues(alpha: 0.22)
                        : AppColors.primary.withValues(alpha: 0.25),
                    borderRadius: AppRadius.fullBorder,
                  ),
                  child: Text(
                    '${item.badgeCount}',
                    style: AppTextStyles.caption(
                      color: selected ? AppColors.white : AppColors.primaryLight,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );

    return isCollapsed ? Tooltip(message: label, child: content) : content;
  }
}

class _SidebarAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isCollapsed;
  final Color color;
  final VoidCallback onTap;

  const _SidebarAction({
    required this.icon,
    required this.label,
    required this.isCollapsed,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdBorder,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md - 4,
          vertical: AppSpacing.sm + 2,
        ),
        child: Row(
          mainAxisAlignment: isCollapsed
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            Icon(icon, size: AppIconSize.md, color: color),
            if (!isCollapsed && label.isNotEmpty) ...[
              const SizedBox(width: AppSpacing.md - 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body2(color: color),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
