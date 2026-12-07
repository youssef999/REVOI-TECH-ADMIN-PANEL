import 'package:flutter/material.dart';
import '../../../core/constants/breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../cards/app_card.dart';

class AppTableColumn {
  final String label;
  final double width;
  final AlignmentGeometry alignment;

  const AppTableColumn({
    required this.label,
    required this.width,
    this.alignment = AlignmentDirectional.centerStart,
  });
}

/// Performance-focused responsive data table:
/// - Desktop & Tablet: lazy `ListView.builder` with sticky header & horizontal scroll.
/// - Mobile (< 600px): lazy `ListView.builder` rendering clean cards automatically.
class AppDataTable<T> extends StatefulWidget {
  final List<AppTableColumn> columns;
  final List<T> items;
  final List<Widget> Function(BuildContext context, T item, int index)
      rowBuilder;
  final Widget Function(BuildContext context, T item, int index)
      mobileCardBuilder;
  final void Function(T item)? onRowTap;
  final double rowHeight;

  const AppDataTable({
    super.key,
    required this.columns,
    required this.items,
    required this.rowBuilder,
    required this.mobileCardBuilder,
    this.onRowTap,
    this.rowHeight = 64,
  });

  @override
  State<AppDataTable<T>> createState() => _AppDataTableState<T>();
}

class _AppDataTableState<T> extends State<AppDataTable<T>> {
  final ScrollController _horizontalCtrl = ScrollController();

  @override
  void dispose() {
    _horizontalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (AppBreakpoints.isMobile(constraints.maxWidth)) {
          return ListView.separated(
            itemCount: widget.items.length,
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (ctx, index) =>
                widget.mobileCardBuilder(ctx, widget.items[index], index),
          );
        }

        final c = context.colors;
        final totalWidth = widget.columns.fold<double>(
          AppSpacing.lg * 2,
          (sum, col) => sum + col.width,
        );
        final tableWidth = totalWidth > constraints.maxWidth
            ? totalWidth
            : constraints.maxWidth;

        return AppCard(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: AppRadius.lgBorder,
            child: Scrollbar(
              controller: _horizontalCtrl,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _horizontalCtrl,
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    children: [
                      // Sticky Header Row
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: c.background.withValues(alpha: 0.7),
                          border: Border(bottom: BorderSide(color: c.border)),
                        ),
                        child: Row(
                          children: widget.columns
                              .map(
                                (col) => SizedBox(
                                  width: col.width,
                                  child: Align(
                                    alignment: col.alignment,
                                    child: Text(
                                      col.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.caption(
                                        color: c.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      // Lazy Body Rows
                      Expanded(
                        child: ListView.separated(
                          itemCount: widget.items.length,
                          separatorBuilder: (_, __) =>
                              Divider(height: 1, color: c.divider),
                          itemBuilder: (ctx, index) {
                            final item = widget.items[index];
                            final cells = widget.rowBuilder(ctx, item, index);
                            return InkWell(
                              onTap: widget.onRowTap != null
                                  ? () => widget.onRowTap!(item)
                                  : null,
                              hoverColor: c.primary.withValues(alpha: 0.04),
                              child: Container(
                                height: widget.rowHeight,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                ),
                                child: Row(
                                  children: List.generate(
                                    widget.columns.length,
                                    (i) => SizedBox(
                                      width: widget.columns[i].width,
                                      child: Align(
                                        alignment: widget.columns[i].alignment,
                                        child: i < cells.length
                                            ? cells[i]
                                            : const SizedBox.shrink(),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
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
        );
      },
    );
  }
}
