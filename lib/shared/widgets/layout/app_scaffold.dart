import 'package:flutter/material.dart';
import '../../../core/constants/breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import 'sidebar.dart';
import 'top_bar.dart';

class AppScaffold extends StatelessWidget {
  final String title;
  final String adminEmail;
  final List<SidebarNavItem> navItems;
  final int selectedIndex;
  final bool isSidebarCollapsed;
  final bool isDarkMode;
  final bool isArabic;
  final ValueChanged<int> onNavSelected;
  final VoidCallback onToggleSidebar;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;
  final VoidCallback onSignOut;
  final Widget body;

  const AppScaffold({
    super.key,
    required this.title,
    required this.adminEmail,
    required this.navItems,
    required this.selectedIndex,
    required this.isSidebarCollapsed,
    required this.isDarkMode,
    required this.isArabic,
    required this.onNavSelected,
    required this.onToggleSidebar,
    required this.onToggleTheme,
    required this.onToggleLanguage,
    required this.onSignOut,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = AppBreakpoints.isMobile(constraints.maxWidth);
        final isTablet = AppBreakpoints.isTablet(constraints.maxWidth);

        if (isMobile) {
          return Scaffold(
            backgroundColor: c.background,
            drawer: Drawer(
              width: 260,
              backgroundColor: c.sidebar,
              child: SafeArea(
                child: AppSidebar(
                  items: navItems,
                  selectedIndex: selectedIndex,
                  isCollapsed: false,
                  onItemSelected: (index) {
                    Navigator.of(context).pop();
                    onNavSelected(index);
                  },
                  onSignOut: onSignOut,
                ),
              ),
            ),
            body: SafeArea(
              child: Builder(
                builder: (scaffoldCtx) => Column(
                  children: [
                    AppTopBar(
                      title: title,
                      adminEmail: adminEmail,
                      showMenuButton: true,
                      isDarkMode: isDarkMode,
                      isArabic: isArabic,
                      onMenuTap: () => Scaffold.of(scaffoldCtx).openDrawer(),
                      onToggleTheme: onToggleTheme,
                      onToggleLanguage: onToggleLanguage,
                    ),
                    Expanded(child: body),
                  ],
                ),
              ),
            ),
          );
        }

        final collapsed = isTablet ? true : isSidebarCollapsed;

        return Scaffold(
          backgroundColor: c.background,
          body: SafeArea(
            child: Row(
              children: [
                AppSidebar(
                  items: navItems,
                  selectedIndex: selectedIndex,
                  isCollapsed: collapsed,
                  onItemSelected: onNavSelected,
                  onToggleCollapse: isTablet ? null : onToggleSidebar,
                  onSignOut: onSignOut,
                ),
                Expanded(
                  child: Column(
                    children: [
                      AppTopBar(
                        title: title,
                        adminEmail: adminEmail,
                        isDarkMode: isDarkMode,
                        isArabic: isArabic,
                        onToggleTheme: onToggleTheme,
                        onToggleLanguage: onToggleLanguage,
                      ),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
