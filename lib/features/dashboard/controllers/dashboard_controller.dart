import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashboardController extends GetxController {
  static const String updateShell = 'dashboard_shell';

  int selectedIndex = 0;
  bool isSidebarCollapsed = false;
  bool isDarkMode = true;
  bool isArabic = true;

  void selectTab(int index) {
    if (selectedIndex == index) return;
    selectedIndex = index;
    update([updateShell]);
  }

  void toggleSidebar() {
    isSidebarCollapsed = !isSidebarCollapsed;
    update([updateShell]);
  }

  void toggleTheme() {
    isDarkMode = !isDarkMode;
    Get.changeThemeMode(isDarkMode ? ThemeMode.dark : ThemeMode.light);
    update([updateShell]);
  }

  void toggleLanguage() {
    isArabic = !isArabic;
    Get.updateLocale(
      isArabic ? const Locale('ar', 'SA') : const Locale('en', 'US'),
    );
    update([updateShell]);
  }
}
