import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';

/// Network image that works on Flutter Web with Firebase Storage URLs.
///
/// CanvasKit byte-fetch fails without GCS CORS. On web we prefer / fall back
/// to an HTML `<img>` element so Storage download URLs still render.
class AppNetworkImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;
  final Color? backgroundColor;

  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
    this.backgroundColor,
  });

  /// Circle avatar helper for lists / profiles.
  factory AppNetworkImage.avatar({
    Key? key,
    required String url,
    double size = 44,
    Widget? placeholder,
    Widget? errorWidget,
  }) {
    return AppNetworkImage(
      key: key,
      url: url,
      width: size,
      height: size,
      fit: BoxFit.cover,
      borderRadius: BorderRadius.circular(size / 2),
      placeholder: placeholder,
      errorWidget: errorWidget,
    );
  }

  static String normalizeUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    // Normalize legacy googleapis host to the current Firebase Storage host
    // when the URL is still a valid https download link.
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final resolved = normalizeUrl(url);
    final radius = borderRadius ?? AppRadius.smBorder;
    final fallback = errorWidget ??
        placeholder ??
        Container(
          width: width,
          height: height,
          color: backgroundColor ?? c.background,
          alignment: Alignment.center,
          child: Icon(
            AppIcons.image,
            size: AppIconSize.md,
            color: c.textDisabled,
          ),
        );

    if (resolved.isEmpty) {
      return ClipRRect(borderRadius: radius, child: fallback);
    }

    final image = Image.network(
      resolved,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      // Critical for Firebase Storage on Flutter Web (CORS).
      // Prefer HTML <img> so download URLs render even when GCS CORS
      // blocks CanvasKit byte fetches.
      webHtmlElementStrategy: kIsWeb
          ? WebHtmlElementStrategy.prefer
          : WebHtmlElementStrategy.never,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return placeholder ??
            Container(
              width: width,
              height: height,
              color: backgroundColor ?? c.background,
              alignment: Alignment.center,
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: c.primary,
                ),
              ),
            );
      },
      errorBuilder: (_, __, ___) => fallback,
    );

    return ClipRRect(borderRadius: radius, child: image);
  }
}
