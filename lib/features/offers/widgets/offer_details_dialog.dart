import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/feedback/app_status_badge.dart';
import '../../../shared/widgets/inputs/app_dropdown.dart';
import '../../../shared/widgets/layout/info_detail_row.dart';
import '../controllers/offers_controller.dart';
import '../models/offer_model.dart';

class OfferDetailsDialog extends StatefulWidget {
  final OfferModel offer;

  const OfferDetailsDialog({super.key, required this.offer});

  @override
  State<OfferDetailsDialog> createState() => _OfferDetailsDialogState();
}

class _OfferDetailsDialogState extends State<OfferDetailsDialog> {
  late String _status;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _status = OfferModel.validStatuses.contains(widget.offer.status)
        ? widget.offer.status
        : 'pending';
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await Get.find<OffersController>()
        .updateOfferStatus(widget.offer.id, _status);
    if (mounted) {
      setState(() => _saving = false);
      if (ok) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final offer = widget.offer;
    final installLabel = offer.installationType == 'store'
        ? 'install_store'.tr
        : offer.installationType == 'home'
            ? 'install_home'.tr
            : '—';

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'offer_details'.tr,
                      style: AppTextStyles.h4(color: c.textPrimary),
                    ),
                  ),
                  AppStatusBadge(status: offer.status),
                  const SizedBox(width: AppSpacing.sm),
                  AppIconButton(
                    icon: AppIcons.close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              DetailInfoGroup(
                children: [
                  DetailInfoRow(label: 'task_id'.tr, value: offer.taskId),
                  DetailInfoRow(label: 'provider'.tr, value: offer.providerEmail),
                  DetailInfoRow(
                    label: 'price'.tr,
                    value: AppFormatters.money(offer.price),
                  ),
                  DetailInfoRow(
                    label: 'installation_type'.tr,
                    value: installLabel,
                  ),
                  DetailInfoRow(label: 'description'.tr, value: offer.description),
                  DetailInfoRow(
                    label: 'created_at'.tr,
                    value: AppFormatters.dateTime(offer.createdAt),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppDropdown<String>(
                      value: _status,
                      label: 'change_status'.tr,
                      items: OfferModel.validStatuses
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
                      onPressed: _save,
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
