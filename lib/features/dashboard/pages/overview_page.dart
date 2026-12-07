import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/layout/page_header.dart';
import '../widgets/overview_charts_section.dart';
import '../widgets/overview_recent_section.dart';
import '../widgets/overview_stats_grid.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'nav_overview'.tr,
            subtitle: 'overview_subtitle'.tr,
          ),
          const SizedBox(height: AppSpacing.lg),
          const OverviewStatsGrid(),
          const SizedBox(height: AppSpacing.lg),
          const OverviewChartsSection(),
          const SizedBox(height: AppSpacing.lg),
          const OverviewRecentSection(),
        ],
      ),
    );
  }
}
