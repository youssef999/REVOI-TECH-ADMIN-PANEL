import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';

class AppSnackbar {
  AppSnackbar._();

  static void success(String message, {String? title}) {
    _show(
      title: title ?? 'success'.tr,
      message: message,
      bg: AppColors.success,
      icon: AppIcons.success,
    );
  }

  static void error(String message, {String? title}) {
    _show(
      title: title ?? 'error'.tr,
      message: message,
      bg: AppColors.error,
      icon: AppIcons.error,
    );
  }

  static void info(String message, {String? title}) {
    _show(
      title: title ?? 'app_title'.tr,
      message: message,
      bg: AppColors.info,
      icon: AppIcons.info,
    );
  }

  static void _show({
    required String title,
    required String message,
    required Color bg,
    required IconData icon,
  }) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: bg,
      colorText: AppColors.white,
      borderRadius: AppRadius.md,
      margin: const EdgeInsets.all(AppSpacing.md),
      maxWidth: 440,
      duration: const Duration(seconds: 3),
      icon: Icon(icon, color: AppColors.white, size: AppIconSize.md),
    );
  }
}
