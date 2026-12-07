import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/saudi_cities.dart';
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
import '../controllers/providers_controller.dart';
import '../models/provider_model.dart';

class ProviderFormDialog extends StatefulWidget {
  final ProviderModel? provider;

  const ProviderFormDialog({super.key, this.provider});

  @override
  State<ProviderFormDialog> createState() => _ProviderFormDialogState();
}

class _ProviderFormDialogState extends State<ProviderFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _rateCtrl;
  String? _selectedCity;

  Uint8List? _imageBytes;
  String _imageUrl = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.provider;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _emailCtrl = TextEditingController(text: p?.email ?? '');
    _phoneCtrl = TextEditingController(text: p?.phone ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _rateCtrl = TextEditingController(
      text: p != null ? p.rate.toStringAsFixed(1) : '0.0',
    );
    _selectedCity = SaudiCities.keyFromStored(p?.city) ??
        SaudiCities.translationKeys.first;
    _imageUrl = p?.image ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _descCtrl.dispose();
    _rateCtrl.dispose();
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
    setState(() => _saving = true);

    final ctrl = Get.find<ProvidersController>();
    String finalImage = _imageUrl;
    if (_imageBytes != null) {
      final uploaded = await ctrl.uploadProviderImage(
        _imageBytes!,
        'provider_${DateTime.now().millisecondsSinceEpoch}.jpg',
        oldUrl: _imageUrl.isEmpty ? null : _imageUrl,
      );
      if (uploaded != null) finalImage = uploaded;
    }

    final model = ProviderModel(
      id: widget.provider?.id ?? '',
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      city: _selectedCity ?? SaudiCities.translationKeys.first,
      description: _descCtrl.text.trim(),
      image: finalImage,
      rate: double.tryParse(_rateCtrl.text.trim()) ?? 0,
      deviceToken: widget.provider?.deviceToken ?? '',
      createdAt: widget.provider?.createdAt,
    );

    final ok = widget.provider != null
        ? await ctrl.updateProvider(model)
        : await ctrl.addProvider(model);

    if (mounted) {
      setState(() => _saving = false);
      if (ok) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isEdit = widget.provider != null;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 740),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'edit_provider'.tr : 'add_provider'.tr,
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
                      children: [
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: AppRadius.fullBorder,
                              child: _imageBytes != null
                                  ? Image.memory(
                                      _imageBytes!,
                                      width: 68,
                                      height: 68,
                                      fit: BoxFit.cover,
                                    )
                                  : _imageUrl.isNotEmpty
                                      ? AppNetworkImage.avatar(
                                          url: _imageUrl,
                                          size: 68,
                                          errorWidget: _avatarFallback(c),
                                        )
                                      : _avatarFallback(c),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            AppButton(
                              label: 'change_image'.tr,
                              icon: AppIcons.upload,
                              variant: AppButtonVariant.outline,
                              compact: true,
                              onPressed: _pickImage,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _nameCtrl,
                          label: 'name'.tr,
                          validator: _req,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _emailCtrl,
                          label: 'email'.tr,
                          keyboardType: TextInputType.emailAddress,
                          validator: _req,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: _phoneCtrl,
                                label: 'phone'.tr,
                                validator: _req,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: AppTextField(
                                controller: _rateCtrl,
                                label: 'rating'.tr,
                                keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppDropdown<String>(
                          value: _selectedCity,
                          label: 'city'.tr,
                          items: SaudiCities.translationKeys
                              .map(
                                (k) => AppDropdownItem(value: k, label: k.tr),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _selectedCity = v),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _descCtrl,
                          label: 'description'.tr,
                          maxLines: 3,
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

  Widget _avatarFallback(AppColorPalette c) => Container(
        width: 68,
        height: 68,
        color: c.background,
        child: Icon(AppIcons.providers, color: c.textSecondary),
      );

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'field_required'.tr : null;
}
