import 'package:flutter/widgets.dart';

/// Unified responsive breakpoints:
/// Desktop >= 1200 | Tablet 600..1199 | Mobile < 600
class AppBreakpoints {
  AppBreakpoints._();

  static const double mobile = 600;
  static const double tablet = 1200;

  static bool isMobile(double width) => width < mobile;
  static bool isTablet(double width) => width >= mobile && width < tablet;
  static bool isDesktop(double width) => width >= tablet;

  static bool isMobileContext(BuildContext context) =>
      isMobile(MediaQuery.sizeOf(context).width);

  static bool isTabletContext(BuildContext context) =>
      isTablet(MediaQuery.sizeOf(context).width);

  static bool isDesktopContext(BuildContext context) =>
      isDesktop(MediaQuery.sizeOf(context).width);
}
