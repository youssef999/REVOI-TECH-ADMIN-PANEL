import 'package:flutter/widgets.dart';
import '../../../core/constants/breakpoints.dart';

class ResponsiveWrapper extends StatelessWidget {
  final Widget desktop;
  final Widget? tablet;
  final Widget? mobile;

  const ResponsiveWrapper({
    super.key,
    required this.desktop,
    this.tablet,
    this.mobile,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (AppBreakpoints.isMobile(constraints.maxWidth)) {
          return mobile ?? tablet ?? desktop;
        }
        if (AppBreakpoints.isTablet(constraints.maxWidth)) {
          return tablet ?? desktop;
        }
        return desktop;
      },
    );
  }
}
