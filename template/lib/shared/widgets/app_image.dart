import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
    this.backgroundColor,
  });

  /// URL 或本地路径（mobile）。空 -> 显示 errorWidget。
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = backgroundColor ?? theme.colorScheme.surfaceContainerHighest;

    Widget content;
    if (url == null || url!.isEmpty) {
      content = _fallback(errorWidget, bg, theme);
    } else if (!kIsWeb && _isLocalPath(url!)) {
      content = Image.file(
        File(url!),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(errorWidget, bg, theme),
      );
    } else {
      content = CachedNetworkImage(
        imageUrl: url!,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, _) =>
            placeholder ?? _placeholderBox(bg, width, height),
        errorWidget: (_, _, _) => _fallback(errorWidget, bg, theme),
      );
    }

    if (borderRadius != null) {
      content = ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }

  bool _isLocalPath(String p) =>
      p.startsWith('/') || p.startsWith('file://');

  Widget _placeholderBox(Color bg, double? w, double? h) {
    return Container(
      width: w,
      height: h,
      color: bg,
      alignment: Alignment.center,
      child: const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _fallback(Widget? custom, Color bg, ThemeData theme) {
    if (custom != null) return custom;
    return Container(
      width: width,
      height: height,
      color: bg,
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image_outlined,
        color: theme.colorScheme.outline,
      ),
    );
  }
}
