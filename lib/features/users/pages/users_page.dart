import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/saudi_cities.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/cards/app_card.dart';
import '../../../shared/widgets/feedback/app_confirm_dialog.dart';
import '../../../shared/widgets/feedback/app_empty_state.dart';
import '../../../shared/widgets/feedback/app_error_state.dart';
import '../../../shared/widgets/feedback/app_loader.dart';
import '../../../shared/widgets/inputs/app_dropdown.dart';
import '../../../shared/widgets/inputs/app_search_field.dart';
import '../../../shared/widgets/layout/page_header.dart';
import '../../../shared/widgets/tables/app_data_table.dart';
import '../controllers/users_controller.dart';
import '../models/user_model.dart';
import '../widgets/user_details_dialog.dart';
import '../widgets/user_form_dialog.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: GetBuilder<UsersController>(
        builder: (ctrl) {
          final items = ctrl.filteredUsers;
          final cityItems = [
            AppDropdownItem(value: 'all', label: 'all_cities'.tr),
            ...SaudiCities.translationKeys.map(
              (k) => AppDropdownItem(value: k, label: k.tr),
            ),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: '${'nav_users'.tr} (${items.length})',
                subtitle: 'users_subtitle'.tr,
                actions: [
                  AppSearchField(
                    width: 240,
                    onChanged: ctrl.setSearchQuery,
                  ),
                  AppDropdown<String>(
                    width: 190,
                    value: ctrl.selectedCity,
                    items: cityItems,
                    onChanged: (v) {
                      if (v != null) ctrl.setCityFilter(v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ctrl.isLoading
                    ? const AppLoader()
                    : ctrl.errorMessage != null
                        ? AppErrorState(
                            message: ctrl.errorMessage!,
                            onRetry: ctrl.listenUsers,
                          )
                        : items.isEmpty
                            ? const AppEmptyState(icon: AppIcons.users)
                            : AppDataTable<UserModel>(
                                items: items,
                                onRowTap: (u) => _openDetails(context, u),
                                columns: [
                                  AppTableColumn(label: 'name'.tr, width: 190),
                                  AppTableColumn(label: 'email'.tr, width: 220),
                                  AppTableColumn(label: 'phone'.tr, width: 145),
                                  AppTableColumn(label: 'city'.tr, width: 130),
                                  AppTableColumn(label: 'created_at'.tr, width: 145),
                                  AppTableColumn(label: 'actions'.tr, width: 145),
                                ],
                                rowBuilder: (ctx, u, _) => [
                                  Text(
                                    u.name.isEmpty ? '—' : u.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textPrimary,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    u.email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    u.phone.isEmpty ? '—' : u.phone,
                                    style: AppTextStyles.body2(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    SaudiCities.labelFor(u.city).isEmpty
                                        ? '—'
                                        : SaudiCities.labelFor(u.city),
                                    style: AppTextStyles.body2(
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    AppFormatters.dateTime(u.createdAt),
                                    style: AppTextStyles.caption(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AppIconButton(
                                        icon: AppIcons.view,
                                        tooltip: 'view'.tr,
                                        onPressed: () => _openDetails(ctx, u),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      AppIconButton(
                                        icon: AppIcons.edit,
                                        tooltip: 'edit'.tr,
                                        onPressed: () => _openEdit(ctx, u),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      AppIconButton(
                                        icon: AppIcons.delete,
                                        tooltip: 'delete'.tr,
                                        color: c.error,
                                        onPressed: () =>
                                            _confirmDelete(ctx, ctrl, u),
                                      ),
                                    ],
                                  ),
                                ],
                                mobileCardBuilder: (ctx, u, _) => AppCard(
                                  onTap: () => _openDetails(ctx, u),
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        u.name.isEmpty ? u.email : u.name,
                                        style: AppTextStyles.h6(
                                          color: c.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        '${u.email} • ${SaudiCities.labelFor(u.city)}',
                                        style: AppTextStyles.caption(
                                          color: c.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openDetails(BuildContext context, UserModel user) {
    showDialog<void>(
      context: context,
      builder: (_) => UserDetailsDialog(user: user),
    );
  }

  void _openEdit(BuildContext context, UserModel user) {
    showDialog<void>(
      context: context,
      builder: (_) => UserFormDialog(user: user),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    UsersController ctrl,
    UserModel u,
  ) async {
    final ok = await AppConfirmDialog.show(context);
    if (ok) await ctrl.deleteUser(u.id);
  }
}
