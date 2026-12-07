import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/cards/app_card.dart';
import '../../../shared/widgets/cards/stat_card.dart';
import '../../../shared/widgets/inputs/app_dropdown.dart';
import '../../../shared/widgets/inputs/app_text_field.dart';
import '../../../shared/widgets/layout/page_header.dart';
import '../../providers/models/provider_model.dart';
import '../../users/models/user_model.dart';
import '../controllers/notifications_controller.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: GetBuilder<NotificationsController>(
        id: NotificationsController.updateForm,
        builder: (ctrl) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'nav_notifications'.tr,
                subtitle: 'notifications_subtitle'.tr,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'notif_users_with_token'.tr,
                      value: '${ctrl.usersTokenCount}',
                      icon: AppIcons.users,
                      accentColor: AppColors.info,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: StatCard(
                      title: 'notif_providers_with_token'.tr,
                      value: '${ctrl.providersTokenCount}',
                      icon: AppIcons.providers,
                      accentColor: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: SingleChildScrollView(
                  child: AppCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'notif_compose'.tr,
                            style: AppTextStyles.h4(color: c.textPrimary),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppDropdown<NotificationAudience>(
                            label: 'notif_audience'.tr,
                            value: ctrl.audience,
                            items: [
                              AppDropdownItem(
                                value: NotificationAudience.allUsers,
                                label: 'notif_audience_users'.tr,
                              ),
                              AppDropdownItem(
                                value: NotificationAudience.allProviders,
                                label: 'notif_audience_providers'.tr,
                              ),
                              AppDropdownItem(
                                value: NotificationAudience.allUsersAndProviders,
                                label: 'notif_audience_both'.tr,
                              ),
                              AppDropdownItem(
                                value: NotificationAudience.selectedUsers,
                                label: 'notif_audience_selected_users'.tr,
                              ),
                              AppDropdownItem(
                                value: NotificationAudience.selectedProviders,
                                label: 'notif_audience_selected_providers'.tr,
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) ctrl.setAudience(v);
                            },
                          ),
                          if (ctrl.audience ==
                              NotificationAudience.selectedUsers) ...[
                            const SizedBox(height: AppSpacing.md),
                            _RecipientPicker(
                              title: 'notif_pick_users'.tr,
                              onSelectAll: ctrl.selectAllUsersWithToken,
                              onClear: ctrl.clearSelectedUsers,
                              child: _UsersChecklist(
                                users: ctrl.usersWithToken,
                                selectedIds: ctrl.selectedUserIds,
                                onToggle: ctrl.toggleUser,
                              ),
                            ),
                          ],
                          if (ctrl.audience ==
                              NotificationAudience.selectedProviders) ...[
                            const SizedBox(height: AppSpacing.md),
                            _RecipientPicker(
                              title: 'notif_pick_providers'.tr,
                              onSelectAll: ctrl.selectAllProvidersWithToken,
                              onClear: ctrl.clearSelectedProviders,
                              child: _ProvidersChecklist(
                                providers: ctrl.providersWithToken,
                                selectedIds: ctrl.selectedProviderIds,
                                onToggle: ctrl.toggleProvider,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            controller: _titleCtrl,
                            label: 'notif_title'.tr,
                            hint: 'notif_title_hint'.tr,
                            prefixIcon: AppIcons.bell,
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'field_required'.tr
                                    : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            controller: _bodyCtrl,
                            label: 'notif_body'.tr,
                            hint: 'notif_body_hint'.tr,
                            prefixIcon: AppIcons.comment,
                            maxLines: 4,
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'field_required'.tr
                                    : null,
                          ),
                          if (ctrl.lastResultMessage != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: ctrl.lastSuccessCount > 0
                                    ? c.success.withValues(alpha: 0.12)
                                    : c.error.withValues(alpha: 0.12),
                                borderRadius: AppRadius.mdBorder,
                                border: Border.all(
                                  color: ctrl.lastSuccessCount > 0
                                      ? c.success.withValues(alpha: 0.4)
                                      : c.error.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Text(
                                ctrl.lastResultMessage!,
                                style: AppTextStyles.body2(
                                  color: ctrl.lastSuccessCount > 0
                                      ? c.success
                                      : c.error,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: AppButton(
                              label: 'notif_send'.tr,
                              icon: AppIcons.send,
                              isLoading: ctrl.isSending,
                              onPressed: () {
                                if (!_formKey.currentState!.validate()) return;
                                ctrl.sendNotification(
                                  title: _titleCtrl.text,
                                  body: _bodyCtrl.text,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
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
}

class _RecipientPicker extends StatelessWidget {
  final String title;
  final VoidCallback onSelectAll;
  final VoidCallback onClear;
  final Widget child;

  const _RecipientPicker({
    required this.title,
    required this.onSelectAll,
    required this.onClear,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.body2(color: c.textPrimary)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            AppButton(
              label: 'notif_select_all'.tr,
              variant: AppButtonVariant.outline,
              compact: true,
              onPressed: onSelectAll,
            ),
            const SizedBox(width: AppSpacing.sm),
            AppButton(
              label: 'notif_clear'.tr,
              variant: AppButtonVariant.ghost,
              compact: true,
              onPressed: onClear,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    );
  }
}

class _UsersChecklist extends StatelessWidget {
  final List<UserModel> users;
  final Set<String> selectedIds;
  final ValueChanged<String> onToggle;

  const _UsersChecklist({
    required this.users,
    required this.selectedIds,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (users.isEmpty) {
      return Text(
        'notif_no_tokens'.tr,
        style: AppTextStyles.body2(color: c.textSecondary),
      );
    }

    return Container(
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        border: Border.all(color: c.border),
        borderRadius: AppRadius.mdBorder,
      ),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: users.length,
        separatorBuilder: (_, __) => Divider(height: 1, color: c.divider),
        itemBuilder: (context, index) {
          final user = users[index];
          final selected = selectedIds.contains(user.id);
          return CheckboxListTile(
            value: selected,
            onChanged: (_) => onToggle(user.id),
            title: Text(
              user.name.isEmpty ? user.email : user.name,
              style: AppTextStyles.body2(color: c.textPrimary),
            ),
            subtitle: Text(
              user.email,
              style: AppTextStyles.caption(color: c.textSecondary),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
          );
        },
      ),
    );
  }
}

class _ProvidersChecklist extends StatelessWidget {
  final List<ProviderModel> providers;
  final Set<String> selectedIds;
  final ValueChanged<String> onToggle;

  const _ProvidersChecklist({
    required this.providers,
    required this.selectedIds,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (providers.isEmpty) {
      return Text(
        'notif_no_tokens'.tr,
        style: AppTextStyles.body2(color: c.textSecondary),
      );
    }

    return Container(
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        border: Border.all(color: c.border),
        borderRadius: AppRadius.mdBorder,
      ),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: providers.length,
        separatorBuilder: (_, __) => Divider(height: 1, color: c.divider),
        itemBuilder: (context, index) {
          final provider = providers[index];
          final selected = selectedIds.contains(provider.id);
          return CheckboxListTile(
            value: selected,
            onChanged: (_) => onToggle(provider.id),
            title: Text(
              provider.name.isEmpty ? provider.email : provider.name,
              style: AppTextStyles.body2(color: c.textPrimary),
            ),
            subtitle: Text(
              provider.email,
              style: AppTextStyles.caption(color: c.textSecondary),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
          );
        },
      ),
    );
  }
}
