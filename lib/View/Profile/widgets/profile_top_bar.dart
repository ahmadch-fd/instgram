import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Res/app_typography.dart';

class ProfileTopBar extends StatelessWidget {
  const ProfileTopBar({super.key, required this.displayName});

  final String displayName;

  @override
  Widget build(BuildContext context) {
    const usernameStyle = AppTypography.profileUsername;
    final brandWidth = 27.r;
    final add = _ToolbarAsset(
      filename: 'add.png',
      label: 'Add',
      canvas: const Size(246, 246),
      visible: const Rect.fromLTWH(19, 42, 155, 154),
      visibleWidth: 22.r,
    );
    final brand = _ToolbarAsset(
      filename: 'blue_mark.png',
      label: 'Profile brand mark',
      canvas: const Size(222, 210),
      visible: const Rect.fromLTWH(5, 0, 183, 121),
      visibleWidth: brandWidth,
      slotWidth: brandWidth,
    );
    final menu = _ToolbarAsset(
      filename: 'menu.png',
      label: 'Menu',
      canvas: const Size(270, 342),
      visible: const Rect.fromLTWH(66, 85, 155, 140),
      visibleWidth: 22.r,
    );

    return ColoredBox(
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4),
        child: Row(
          children: [
            add,
            Expanded(
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: usernameStyle,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: usernameStyle.color,
                      size: 16.r,
                      semanticLabel: 'Profile options',
                    ),
                    SizedBox(width: 8.w),
                    brand,
                  ],
                ),
              ),
            ),
            menu,
          ],
        ),
      ),
    );
  }
}

class _ToolbarAsset extends StatelessWidget {
  const _ToolbarAsset({
    required this.filename,
    required this.label,
    required this.canvas,
    required this.visible,
    required this.visibleWidth,
    this.slotWidth = slotSize,
  });

  static const slotSize = 48.0;

  final String filename;
  final String label;
  final Size canvas;
  final Rect visible;
  final double visibleWidth;
  final double slotWidth;

  @override
  Widget build(BuildContext context) {
    // Size and center the visible artwork using the PNG's alpha bounds.
    final scale = visibleWidth / visible.width;
    final width = canvas.width * scale;
    final height = canvas.height * scale;
    final offset = (canvas.center(Offset.zero) - visible.center) * scale;
    return SizedBox(
      width: slotWidth,
      height: slotSize,
      child: OverflowBox(
        minWidth: width,
        maxWidth: width,
        minHeight: height,
        maxHeight: height,
        child: Transform.translate(
          offset: offset,
          child: Image.asset(
            'assets/images/profile_screen/$filename',
            fit: BoxFit.contain,
            semanticLabel: label,
          ),
        ),
      ),
    );
  }
}
