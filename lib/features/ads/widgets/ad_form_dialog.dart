import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../shared/widgets/inputs/app_dropdown.dart';
import '../../../shared/widgets/inputs/app_text_field.dart';
import '../../../shared/widgets/media/app_network_image.dart';
import '../../providers/controllers/providers_controller.dart';
import '../controllers/ads_controller.dart';
import '../models/ad_model.dart';

class AdFormDialog extends StatefulWidget {
  final AdModel? ad;

  const AdFormDialog({super.key, this.ad});

  @override
  State<AdFormDialog> createState() => _AdFormDialogState();
}

class _AdFormDialogState extends State<AdFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _linkCtrl;
  late final TextEditingController _emailCtrl;

  Uint8List? _imageBytes;
  String _imageUrl = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.ad?.name ?? '');
    _linkCtrl = TextEditingController(text: widget.ad?.link ?? '');
    _emailCtrl = TextEditingController(text: widget.ad?.providerEmail ?? '');
    _imageUrl = widget.ad?.image ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _linkCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() => _imageBytes = bytes);
      }
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imageBytes == null && _imageUrl.isEmpty) {
      AppSnackbar.error('select_image'.tr);
      return;
    }

    setState(() => _saving = true);
    final ctrl = Get.find<AdsController>();

    String finalImage = _imageUrl;
    if (_imageBytes != null) {
      final uploaded = await ctrl.uploadAdImage(
        _imageBytes!,
        'ad_${DateTime.now().millisecondsSinceEpoch}.jpg',
        oldUrl: _imageUrl.isEmpty ? null : _imageUrl,
      );
      if (uploaded == null) {
        if (mounted) setState(() => _saving = false);
        return;
      }
      finalImage = uploaded;
    }

    final model = AdModel(
      id: widget.ad?.id ?? '',
      name: _nameCtrl.text.trim(),
      image: finalImage,
      link: _linkCtrl.text.trim(),
      providerEmail: _emailCtrl.text.trim(),
    );

    final ok =
        widget.ad != null ? await ctrl.updateAd(model) : await ctrl.addAd(model);

    if (mounted) {
      setState(() => _saving = false);
      if (ok) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isEdit = widget.ad != null;
    final providers = Get.find<ProvidersController>().providers;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'edit_ad'.tr : 'add_ad'.tr,
                    style: AppTextStyles.h4(color: c.textPrimary),
                  ),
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
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: c.background,
                            borderRadius: AppRadius.mdBorder,
                            border: Border.all(color: c.border),
                          ),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: AppRadius.mdBorder,
                                child: _imageBytes != null
                                    ? Image.memory(
                                        _imageBytes!,
                                        width: double.infinity,
                                        height: 150,
                                        fit: BoxFit.cover,
                                      )
                                    : _imageUrl.isNotEmpty
                                        ? AppNetworkImage(
                                            url: _imageUrl,
                                            width: double.infinity,
                                            height: 150,
                                            borderRadius: AppRadius.mdBorder,
                                            errorWidget: _placeholder(c),
                                          )
                                        : _placeholder(c),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              AppButton(
                                label: (_imageBytes != null || _imageUrl.isNotEmpty)
                                    ? 'change_image'.tr
                                    : 'select_image'.tr,
                                icon: AppIcons.upload,
                                variant: AppButtonVariant.outline,
                                compact: true,
                                onPressed: _pickImage,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _nameCtrl,
                          label: 'name'.tr,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'field_required'.tr
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _linkCtrl,
                          label: 'target_link'.tr,
                          prefixIcon: AppIcons.link,
                          hint: 'https://...',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (providers.isNotEmpty) ...[
                          AppDropdown<String>(
                            value: providers.any(
                              (p) => p.email == _emailCtrl.text.trim(),
                            )
                                ? _emailCtrl.text.trim()
                                : null,
                            label: 'provider'.tr,
                            hint: 'provider_email'.tr,
                            items: providers
                                .map(
                                  (p) => AppDropdownItem(
                                    value: p.email,
                                    label: '${p.name} (${p.email})',
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _emailCtrl.text = v);
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        AppTextField(
                          controller: _emailCtrl,
                          label: 'provider_email'.tr,
                          prefixIcon: AppIcons.email,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    label: 'cancel'.tr,
                    variant: AppButtonVariant.outline,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppButton(
                    label: isEdit ? 'update'.tr : 'add'.tr,
                    icon: AppIcons.check,
                    isLoading: _saving,
                    onPressed: _submit,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder(AppColorPalette c) => Container(
        width: double.infinity,
        height: 150,
        color: c.surface,
        child: Icon(AppIcons.image, size: AppIconSize.xl, color: c.textDisabled),
      );
}
