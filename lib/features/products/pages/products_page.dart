import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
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
import '../../../shared/widgets/media/app_network_image.dart';
import '../../../shared/widgets/tables/app_data_table.dart';
import '../controllers/products_controller.dart';
import '../models/product_model.dart';
import '../widgets/product_form_dialog.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: GetBuilder<ProductsController>(
        builder: (ctrl) {
          final items = ctrl.filteredProducts;
          final categoryItems = [
            AppDropdownItem(value: 'all', label: 'all_categories'.tr),
            ...ctrl.categories
                .map((cat) => AppDropdownItem(value: cat, label: cat)),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: '${'nav_products'.tr} (${items.length})',
                subtitle: 'products_subtitle'.tr,
                actions: [
                  AppSearchField(
                    width: 240,
                    onChanged: ctrl.setSearchQuery,
                  ),
                  AppDropdown<String>(
                    width: 190,
                    value: ctrl.selectedCategory,
                    items: categoryItems,
                    onChanged: (v) {
                      if (v != null) ctrl.setCategoryFilter(v);
                    },
                  ),
                  AppButton(
                    label: 'add_product'.tr,
                    icon: AppIcons.add,
                    onPressed: () => _openForm(context),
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
                            onRetry: ctrl.listenProducts,
                          )
                        : items.isEmpty
                            ? AppEmptyState(
                                icon: AppIcons.products,
                                action: AppButton(
                                  label: 'add_product'.tr,
                                  icon: AppIcons.add,
                                  onPressed: () => _openForm(context),
                                ),
                              )
                            : AppDataTable<ProductModel>(
                                items: items,
                                rowHeight: 72,
                                columns: [
                                  AppTableColumn(label: 'image'.tr, width: 76),
                                  AppTableColumn(label: 'name_en'.tr, width: 220),
                                  AppTableColumn(label: 'name_ar'.tr, width: 200),
                                  AppTableColumn(label: 'category'.tr, width: 140),
                                  AppTableColumn(label: 'price'.tr, width: 120),
                                  AppTableColumn(label: 'stock'.tr, width: 80),
                                  AppTableColumn(label: 'actions'.tr, width: 110),
                                ],
                                rowBuilder: (ctx, p, _) => [
                                  _thumb(c, p.imageUrl),
                                  Text(
                                    p.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textPrimary,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    p.nameAr.isEmpty ? '—' : p.nameAr,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body2(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm + 2,
                                      vertical: AppSpacing.xs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.secondary.withValues(alpha: 0.12),
                                      borderRadius: AppRadius.fullBorder,
                                    ),
                                    child: Text(
                                      p.category,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.caption(
                                        color: c.secondary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    AppFormatters.money(p.price),
                                    style: AppTextStyles.body2(color: c.primary)
                                        .copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    '${p.stock}',
                                    style: AppTextStyles.body2(
                                      color: p.stock > 0 ? c.success : c.error,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AppIconButton(
                                        icon: AppIcons.edit,
                                        tooltip: 'edit'.tr,
                                        onPressed: () =>
                                            _openForm(ctx, product: p),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      AppIconButton(
                                        icon: AppIcons.delete,
                                        tooltip: 'delete'.tr,
                                        color: c.error,
                                        onPressed: () =>
                                            _confirmDelete(ctx, ctrl, p),
                                      ),
                                    ],
                                  ),
                                ],
                                mobileCardBuilder: (ctx, p, _) => AppCard(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Row(
                                    children: [
                                      _thumb(c, p.imageUrl),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              p.nameAr.isNotEmpty
                                                  ? p.nameAr
                                                  : p.name,
                                              style: AppTextStyles.h6(
                                                color: c.textPrimary,
                                              ),
                                            ),
                                            Text(
                                              '${p.category} • ${AppFormatters.money(p.price)}',
                                              style: AppTextStyles.caption(
                                                color: c.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      AppIconButton(
                                        icon: AppIcons.edit,
                                        onPressed: () =>
                                            _openForm(ctx, product: p),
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

  Widget _thumb(AppColorPalette c, String url) => AppNetworkImage(
        url: url,
        width: 52,
        height: 52,
        borderRadius: AppRadius.smBorder,
        errorWidget: _empty(c),
      );

  Widget _empty(AppColorPalette c) => Container(
        width: 52,
        height: 52,
        color: c.background,
        child: Icon(AppIcons.image, size: AppIconSize.md, color: c.textDisabled),
      );

  void _openForm(BuildContext context, {ProductModel? product}) {
    showDialog<void>(
      context: context,
      builder: (_) => ProductFormDialog(product: product),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ProductsController ctrl,
    ProductModel p,
  ) async {
    final ok = await AppConfirmDialog.show(context);
    if (ok) await ctrl.deleteProduct(p.id);
  }
}
