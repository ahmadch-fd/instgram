import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Displays a reel poster from a network URL, asset path, local file path, or
/// falls back to [placeholder] when [thumbnailUrl] is empty or fails to load.
class ReelPosterImage extends StatelessWidget {
  const ReelPosterImage({
    super.key,
    required this.thumbnailUrl,
    this.imageKey,
    this.fit = BoxFit.cover,
    this.excludeFromSemantics = true,
    this.placeholder,
    this.waitForFirstFrame = false,
  });

  final String thumbnailUrl;
  final Key? imageKey;
  final BoxFit fit;
  final bool excludeFromSemantics;
  final Widget? placeholder;
  final bool waitForFirstFrame;

  Widget _defaultPlaceholder() => const ColoredBox(
    color: Color(0xFF30343B),
    child: Center(
      child: Icon(
        Icons.play_circle_outline_rounded,
        color: Color(0xFFADB2BA),
        size: 28,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final trimmed = thumbnailUrl.trim();
    final fallback = placeholder ?? _defaultPlaceholder();
    if (trimmed.isEmpty) return fallback;

    ImageFrameBuilder? frameBuilder;
    if (waitForFirstFrame) {
      frameBuilder = (context, child, frame, _) =>
          frame == null ? fallback : child;
    }

    if (trimmed.startsWith('assets/')) {
      return Image.asset(
        trimmed,
        key: imageKey ?? ValueKey(trimmed),
        fit: fit,
        excludeFromSemantics: excludeFromSemantics,
        frameBuilder: frameBuilder,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        key: imageKey ?? ValueKey(trimmed),
        fit: fit,
        excludeFromSemantics: excludeFromSemantics,
        frameBuilder: frameBuilder,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    final file = File(trimmed);
    return Image.file(
      file,
      key: imageKey ?? ValueKey(trimmed),
      fit: fit,
      excludeFromSemantics: excludeFromSemantics,
      frameBuilder: frameBuilder,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
