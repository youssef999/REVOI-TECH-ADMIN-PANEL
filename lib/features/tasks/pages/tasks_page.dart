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
import '../../../shared/widgets/feedback/app_status_badge.dart';
import '../../../shared/widgets/inputs/app_dropdown.dart';
import '../../../shared/widgets/inputs/app_search_field.dart';
import '../../../shared/widgets/layout/info_detail_row.dart';
import '../../../shared/widgets/layout/page_header.dart';
import '../../../shared/widgets/tables/app_data_table.dart';
import '../controllers/tasks_controller.dart';
import '../models/task_model.dart';
import '../widgets/task_details_dialog.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  static const List<String> _filters = [
    'all',
    'pending',
    'accepted',
    'done',
    'cancelled',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: GetBuilder<TasksController>(
        builder: (ctrl) {
          final items = ctrl.filteredTasks;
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
                title: '${'nav_tasks'.tr} (${items.length})',
                subtitle: 'tasks_subtitle'.tr,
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
                filterBar: StatusFilterChips(
                  statuses: _filters,
                  selected: ctrl.selectedStatus,
                  onSelected: ctrl.setStatusFilter,
                  labelBuilder: (s) => s == 'all' ? 'all'.tr : 'status_$s'.tr,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ctrl.isLoading
                    ? const AppLoader()
                    : ctrl.errorMessage != null
                        ? AppErrorState(
                            message: ctrl.errorMessage!,
                            onRetry: ctrl.listenTasks,
                          )
                        : items.isEmpty
                            ? const AppEmptyState(icon: AppIcons.tasks)
                            : AppDataTable<TaskModel>(
                                items: items,
                                onRowTap: (t) => _openDetails(context, t),
                                columns: [
                                  AppTableColumn(label: 'name'.tr, width: 190),
                                  AppTableColumn(label: 'customer'.tr, width: 190),
                                  AppTableColumn(label: 'city'.tr, width: 120),
                                  AppTableColumn(
                                    label: 'vehicle_info'.tr,
                                    width: 170,
                                  ),
                                  AppTableColumn(label: 'status'.tr, width: 125),
                                  AppTableColumn(
                                    label: 'nav_offers'.tr,
                                    width: 80,
                                  ),
                                  AppTableColumn(label: 'created_at'.tr, width: 145),
                                  AppTableColumn(label: 'actions'.tr, width: 110),
                                ],
                                rowBuilder: (ctx, task, _) => [
                                  Text(
                                    task.taskName.isEmpty
                                        ? task.dashcamTypeModel
                                        : task.taskName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textPrimary,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    task.userEmail,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    SaudiCities.labelFor(task.city).isEmpty
                                        ? '—'
                                        : SaudiCities.labelFor(task.city),
                                    style: AppTextStyles.body2(
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    task.vehicleSummary,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  AppStatusBadge(status: task.status),
                                  Text(
                                    '${task.offerIds.length}',
                                    style: AppTextStyles.h6(color: c.secondary),
                                  ),
                                  Text(
                                    AppFormatters.dateTime(task.createdAt),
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
                                        onPressed: () =>
                                            _openDetails(ctx, task),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      AppIconButton(
                                        icon: AppIcons.delete,
                                        tooltip: 'delete'.tr,
                                        color: c.error,
                                        onPressed: () =>
                                            _confirmDelete(ctx, ctrl, task),
                                      ),
                                    ],
                                  ),
                                ],
                                mobileCardBuilder: (ctx, task, _) => AppCard(
                                  onTap: () => _openDetails(ctx, task),
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              task.taskName.isEmpty
                                                  ? task.vehicleSummary
                                                  : task.taskName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTextStyles.h6(
                                                color: c.textPrimary,
                                              ),
                                            ),
                                          ),
                                          AppStatusBadge(status: task.status),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        '${SaudiCities.labelFor(task.city)} • ${task.userEmail}',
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

  void _openDetails(BuildContext context, TaskModel task) {
    showDialog<void>(
      context: context,
      builder: (_) => TaskDetailsDialog(task: task),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TasksController ctrl,
    TaskModel task,
  ) async {
    final ok = await AppConfirmDialog.show(context);
    if (ok) await ctrl.deleteTask(task.id);
  }
}
