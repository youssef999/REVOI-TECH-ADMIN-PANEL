import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Unified Typography Scale using Tajawal (matches REVOI mobile app for AR & EN).
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _base({
    required double size,
    required FontWeight weight,
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    return GoogleFonts.tajawal(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextStyle h1({Color? color}) =>
      _base(size: 32, weight: FontWeight.w800, height: 1.25, color: color);

  static TextStyle h2({Color? color}) =>
      _base(size: 26, weight: FontWeight.w700, height: 1.3, color: color);

  static TextStyle h3({Color? color}) =>
      _base(size: 22, weight: FontWeight.w700, height: 1.3, color: color);

  static TextStyle h4({Color? color}) =>
      _base(size: 18, weight: FontWeight.w700, height: 1.35, color: color);

  static TextStyle h5({Color? color}) =>
      _base(size: 16, weight: FontWeight.w700, height: 1.35, color: color);

  static TextStyle h6({Color? color}) =>
      _base(size: 14, weight: FontWeight.w700, height: 1.4, color: color);

  static TextStyle body1({Color? color}) =>
      _base(size: 15, weight: FontWeight.w500, height: 1.5, color: color);

  static TextStyle body2({Color? color}) =>
      _base(size: 13.5, weight: FontWeight.w400, height: 1.45, color: color);

  static TextStyle caption({Color? color}) =>
      _base(size: 12, weight: FontWeight.w500, height: 1.35, color: color);

  static TextStyle button({Color? color}) =>
      _base(size: 14, weight: FontWeight.w700, height: 1.2, color: color);

  static TextTheme buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      displaySmall: h1(color: primary),
      headlineMedium: h2(color: primary),
      headlineSmall: h3(color: primary),
      titleLarge: h4(color: primary),
      titleMedium: h5(color: primary),
      titleSmall: h6(color: primary),
      bodyLarge: body1(color: primary),
      bodyMedium: body2(color: secondary),
      bodySmall: caption(color: secondary),
      labelLarge: button(color: primary),
      labelMedium: caption(color: secondary),
    );
  }
}
