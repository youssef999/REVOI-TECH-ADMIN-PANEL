import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/saudi_cities.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/feedback/app_status_badge.dart';
import '../../../shared/widgets/inputs/app_dropdown.dart';
import '../../../shared/widgets/layout/info_detail_row.dart';
import '../../../shared/widgets/media/app_network_image.dart';
import '../../../utils/link_helper.dart';
import '../../offers/controllers/offers_controller.dart';
import '../controllers/tasks_controller.dart';
import '../models/task_model.dart';

class TaskDetailsDialog extends StatefulWidget {
  final TaskModel task;

  const TaskDetailsDialog({super.key, required this.task});

  @override
  State<TaskDetailsDialog> createState() => _TaskDetailsDialogState();
}

class _TaskDetailsDialogState extends State<TaskDetailsDialog> {
  late String _status;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _status = TaskModel.validStatuses.contains(widget.task.status)
        ? widget.task.status
        : 'pending';
  }

  Future<void> _saveStatus() async {
    setState(() => _saving = true);
    final ok = await Get.find<TasksController>()
        .updateTaskStatus(widget.task.id, _status);
    if (mounted) {
      setState(() => _saving = false);
      if (ok) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final task = widget.task;
    final linkedOffers = Get.find<OffersController>().offersForTask(task.id);

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 800),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.taskName.isEmpty
                              ? 'task_details'.tr
                              : task.taskName,
                          style: AppTextStyles.h4(color: c.textPrimary),
                        ),
                        Text(
                          '#${task.id} • ${AppFormatters.dateTime(task.createdAt)}',
                          style: AppTextStyles.caption(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  AppStatusBadge(status: task.status),
                  const SizedBox(width: AppSpacing.sm),
                  AppIconButton(
                    icon: AppIcons.close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Divider(color: c.divider),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DetailSectionTitle(
                        title: 'task_details'.tr,
                        icon: AppIcons.tasks,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DetailInfoGroup(
                        children: [
                          DetailInfoRow(label: 'customer'.tr, value: task.userEmail),
                          DetailInfoRow(
                            label: 'city'.tr,
                            value: SaudiCities.labelFor(task.city),
                          ),
                          DetailInfoRow(
                            label: 'request_kind'.tr,
                            value: task.requestKind,
                          ),
                          DetailInfoRow(
                            label: 'description'.tr,
                            value: task.taskDescription,
                          ),
                          if (task.rating != null)
                            DetailInfoRow(
                              label: 'rating'.tr,
                              value:
                                  '${task.rating} / 5 ${task.ratingComment.isNotEmpty ? '— ${task.ratingComment}' : ''}',
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DetailSectionTitle(
                        title: 'vehicle_info'.tr,
                        icon: AppIcons.car,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DetailInfoGroup(
                        children: [
                          DetailInfoRow(
                            label: 'vehicle_type'.tr,
                            value: task.vehicleType,
                          ),
                          DetailInfoRow(
                            label: 'vehicle_model'.tr,
                            value: task.vehicleModel,
                          ),
                          DetailInfoRow(
                            label: 'vehicle_year'.tr,
                            value: task.vehicleYear?.toString() ?? '',
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DetailSectionTitle(
                        title: 'dashcam_info'.tr,
                        icon: AppIcons.camera,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DetailInfoGroup(
                        children: [
                          DetailInfoRow(
                            label: 'dashcam_model'.tr,
                            value: task.dashcamTypeModel,
                          ),
                          DetailInfoRow(
                            label: 'camera_count'.tr,
                            value: task.cameraCount > 0
                                ? '${task.cameraCount}'
                                : task.cameraSetup,
                          ),
                          DetailInfoRow(
                            label: 'power_method'.tr,
                            value: task.powerMethod,
                          ),
                        ],
                      ),
                      if (task.installationAddress != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        DetailSectionTitle(
                          title: 'installation_address'.tr,
                          icon: AppIcons.location,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        DetailInfoGroup(
                          children: [
                            DetailInfoRow(
                              label: 'street'.tr,
                              value: task.installationAddress!['street'] ?? '',
                            ),
                            DetailInfoRow(
                              label: 'phone'.tr,
                              value: task.installationAddress!['phone'] ?? '',
                            ),
                            DetailInfoRow(
                              label: 'floor'.tr,
                              value: task.installationAddress!['floor'] ?? '',
                            ),
                            DetailInfoRow(
                              label: 'apartment'.tr,
                              value:
                                  task.installationAddress!['apartment'] ?? '',
                            ),
                            DetailInfoRow(
                              label: 'national_address'.tr,
                              value: task.installationAddress![
                                      'national_address_short'] ??
                                  '',
                            ),
                            DetailInfoRow(
                              label: 'notes'.tr,
                              value: task.installationAddress!['notes'] ?? '',
                            ),
                          ],
                        ),
                      ],
                      if (task.taskMedia.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        DetailSectionTitle(
                          title: '${'task_media'.tr} (${task.taskMedia.length})',
                          icon: AppIcons.image,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: task.taskMedia.map((m) {
                            if (m.isVideo) {
                              return InkWell(
                                onTap: () => openLink(m.url),
                                borderRadius: AppRadius.mdBorder,
                                child: Container(
                                  width: 140,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    color: c.background,
                                    borderRadius: AppRadius.mdBorder,
                                    border: Border.all(color: c.border),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        AppIcons.video,
                                        color: c.primary,
                                        size: AppIconSize.lg,
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        'Video',
                                        style: AppTextStyles.caption(
                                          color: c.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            return InkWell(
                              onTap: () => openLink(m.url),
                              child: AppNetworkImage(
                                url: m.url,
                                width: 140,
                                height: 100,
                                borderRadius: AppRadius.mdBorder,
                                errorWidget: Container(
                                  width: 140,
                                  height: 100,
                                  color: c.background,
                                  child: Icon(
                                    AppIcons.image,
                                    color: c.textDisabled,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      DetailSectionTitle(
                        title: '${'linked_offers'.tr} (${linkedOffers.length})',
                        icon: AppIcons.offers,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (linkedOffers.isEmpty)
                        Text(
                          'no_data'.tr,
                          style: AppTextStyles.body2(color: c.textSecondary),
                        )
                      else
                        ...linkedOffers.map(
                          (o) => Container(
                            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                            padding: const EdgeInsets.all(AppSpacing.md - 4),
                            decoration: BoxDecoration(
                              color: c.background,
                              borderRadius: AppRadius.mdBorder,
                              border: Border.all(color: c.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        o.providerEmail,
                                        style: AppTextStyles.body2(
                                          color: c.textPrimary,
                                        ).copyWith(fontWeight: FontWeight.w700),
                                      ),
                                      if (o.description.isNotEmpty)
                                        Text(
                                          o.description,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.caption(
                                            color: c.textSecondary,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  AppFormatters.money(o.price),
                                  style: AppTextStyles.h6(color: c.primary),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                AppStatusBadge(status: o.status),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Divider(color: c.divider),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppDropdown<String>(
                      value: _status,
                      label: 'change_status'.tr,
                      items: TaskModel.validStatuses
                          .map(
                            (s) => AppDropdownItem(
                              value: s,
                              label: 'status_$s'.tr,
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _status = v);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.lg - 4),
                    child: AppButton(
                      label: 'save'.tr,
                      icon: AppIcons.check,
                      isLoading: _saving,
                      onPressed: _saveStatus,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
