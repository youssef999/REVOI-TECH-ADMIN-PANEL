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
import '../../../shared/widgets/feedback/app_loader.dart';
import '../../../shared/widgets/layout/info_detail_row.dart';
import '../controllers/users_controller.dart';
import '../models/user_location_model.dart';
import '../models/user_model.dart';

class UserDetailsDialog extends StatefulWidget {
  final UserModel user;

  const UserDetailsDialog({super.key, required this.user});

  @override
  State<UserDetailsDialog> createState() => _UserDetailsDialogState();
}

class _UserDetailsDialogState extends State<UserDetailsDialog> {
  List<UserLocationModel> _locations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    final list =
        await Get.find<UsersController>().fetchLocations(widget.user.email);
    if (mounted) {
      setState(() {
        _locations = list;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final u = widget.user;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'user_details'.tr,
                    style: AppTextStyles.h4(color: c.textPrimary),
                  ),
                  AppIconButton(
                    icon: AppIcons.close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DetailInfoGroup(
                        children: [
                          DetailInfoRow(label: 'name'.tr, value: u.name),
                          DetailInfoRow(label: 'email'.tr, value: u.email),
                          DetailInfoRow(label: 'phone'.tr, value: u.phone),
                          DetailInfoRow(
                            label: 'city'.tr,
                            value: SaudiCities.labelFor(u.city),
                          ),
                          DetailInfoRow(
                            label: 'created_at'.tr,
                            value: AppFormatters.dateTime(u.createdAt),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      DetailSectionTitle(
                        title: '${'saved_locations'.tr} (${_locations.length})',
                        icon: AppIcons.location,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (_loading)
                        const AppLoader(size: 24)
                      else if (_locations.isEmpty)
                        Text(
                          'no_data'.tr,
                          style: AppTextStyles.body2(color: c.textSecondary),
                        )
                      else
                        ..._locations.map(
                          (loc) => Container(
                            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: c.background,
                              borderRadius: AppRadius.mdBorder,
                              border: Border.all(color: c.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DetailInfoRow(
                                  label: 'street'.tr,
                                  value: loc.street,
                                ),
                                DetailInfoRow(
                                  label: 'phone'.tr,
                                  value: loc.phone,
                                ),
                                if (loc.nationalAddressShort.isNotEmpty)
                                  DetailInfoRow(
                                    label: 'national_address'.tr,
                                    value: loc.nationalAddressShort,
                                  ),
                                if (loc.notes.isNotEmpty)
                                  DetailInfoRow(
                                    label: 'notes'.tr,
                                    value: loc.notes,
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
