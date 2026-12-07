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
import '../../../shared/widgets/inputs/app_text_field.dart';
import '../../../shared/widgets/media/app_network_image.dart';
import '../controllers/products_controller.dart';
import '../models/product_model.dart';

class ProductFormDialog extends StatefulWidget {
  final ProductModel? product;

  const ProductFormDialog({super.key, this.product});

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameEnCtrl;
  late final TextEditingController _nameArCtrl;
  late final TextEditingController _descEnCtrl;
  late final TextEditingController _descArCtrl;
  late final TextEditingController _categoryCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _tagsCtrl;

  Uint8List? _imageBytes;
  String _imageUrl = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameEnCtrl = TextEditingController(text: p?.name ?? '');
    _nameArCtrl = TextEditingController(text: p?.nameAr ?? '');
    _descEnCtrl = TextEditingController(text: p?.description ?? '');
    _descArCtrl = TextEditingController(text: p?.descriptionAr ?? '');
    _categoryCtrl = TextEditingController(text: p?.category ?? 'Dash Cams');
    _priceCtrl = TextEditingController(
      text: p != null ? p.price.toStringAsFixed(2) : '',
    );
    _stockCtrl = TextEditingController(text: '${p?.stock ?? 10}');
    _tagsCtrl = TextEditingController(text: p?.tags.join(', ') ?? '');
    _imageUrl = p?.imageUrl ?? '';
  }

  @override
  void dispose() {
    _nameEnCtrl.dispose();
    _nameArCtrl.dispose();
    _descEnCtrl.dispose();
    _descArCtrl.dispose();
    _categoryCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _tagsCtrl.dispose();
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
    final ctrl = Get.find<ProductsController>();

    String finalImage = _imageUrl;
    if (_imageBytes != null) {
      final uploaded = await ctrl.uploadProductImage(
        _imageBytes!,
        'product_${DateTime.now().millisecondsSinceEpoch}.jpg',
        oldUrl: _imageUrl.isEmpty ? null : _imageUrl,
      );
      if (uploaded == null) {
        if (mounted) setState(() => _saving = false);
        return;
      }
      finalImage = uploaded;
    }

    final tags = _tagsCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final model = ProductModel(
      id: widget.product?.id ?? '',
      name: _nameEnCtrl.text.trim(),
      nameAr: _nameArCtrl.text.trim(),
      description: _descEnCtrl.text.trim(),
      descriptionAr: _descArCtrl.text.trim(),
      category: _categoryCtrl.text.trim(),
      imageUrl: finalImage,
      price: double.tryParse(_priceCtrl.text.trim()) ?? 0,
      stock: int.tryParse(_stockCtrl.text.trim()) ?? 0,
      tags: tags,
      createdAt: widget.product?.createdAt,
    );

    final ok = widget.product != null
        ? await ctrl.updateProduct(model)
        : await ctrl.addProduct(model);

    if (mounted) {
      setState(() => _saving = false);
      if (ok) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isEdit = widget.product != null;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 780),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'edit_product'.tr : 'add_product'.tr,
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
                        _buildImagePicker(c),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: _nameEnCtrl,
                                label: 'name_en'.tr,
                                validator: _req,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: AppTextField(
                                controller: _nameArCtrl,
                                label: 'name_ar'.tr,
                                validator: _req,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: _categoryCtrl,
                                label: 'category'.tr,
                                validator: _req,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: AppTextField(
                                controller: _priceCtrl,
                                label: 'price'.tr,
                                keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                validator: _req,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: AppTextField(
                                controller: _stockCtrl,
                                label: 'stock'.tr,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _descEnCtrl,
                          label: 'desc_en'.tr,
                          maxLines: 3,
                          validator: _req,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _descArCtrl,
                          label: 'desc_ar'.tr,
                          maxLines: 3,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _tagsCtrl,
                          label: 'tags'.tr,
                          hint: 'dashcam, 4k, automotive',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Divider(color: c.divider),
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

  Widget _buildImagePicker(AppColorPalette c) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadius.mdBorder,
            child: _imageBytes != null
                ? Image.memory(
                    _imageBytes!,
                    width: 84,
                    height: 84,
                    fit: BoxFit.cover,
                  )
                : _imageUrl.isNotEmpty
                    ? AppNetworkImage(
                        url: _imageUrl,
                        width: 84,
                        height: 84,
                        borderRadius: AppRadius.mdBorder,
                        errorWidget: _emptyThumb(c),
                      )
                    : _emptyThumb(c),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('image'.tr, style: AppTextStyles.h6(color: c.textPrimary)),
                const SizedBox(height: AppSpacing.xs),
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
        ],
      ),
    );
  }

  Widget _emptyThumb(AppColorPalette c) => Container(
        width: 84,
        height: 84,
        color: c.surface,
        child: Icon(AppIcons.image, size: AppIconSize.lg, color: c.textDisabled),
      );

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'field_required'.tr : null;
}
