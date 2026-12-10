import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

enum ReelIcon {
  back('01_back_arrow.png', 24, Rect.fromLTWH(806, 806, 2484, 1987)),
  plus('02_plus.png', 24, Rect.fromLTWH(558, 558, 2980, 2980)),
  heart('03_heart.png', 28, Rect.fromLTWH(378, 558, 3340, 2856)),
  comment('04_comment.png', 25, Rect.fromLTWH(546, 495, 3042, 3074)),
  repost('05_repost.png', 25, Rect.fromLTWH(651, 248, 2794, 3600)),
  send('06_send.png', 27, Rect.fromLTWH(470, 713, 3082, 2849)),
  bookmark('07_bookmark.png', 22, Rect.fromLTWH(651, 589, 2794, 2918)),
  menu(
    'White Rounded Bars Icon.png',
    24,
    Rect.fromLTWH(220, 515, 813, 245),
    canvasSize: 1254,
    fit: BoxFit.contain,
  );

  const ReelIcon(
    this.asset,
    this.width,
    this.ink, {
    this.canvasSize = 4096,
    this.fit,
  });

  final String asset;
  final double width;
  final Rect ink;
  final double canvasSize;
  final BoxFit? fit;

  double heightForWidth(double width) => width * ink.height / ink.width;
}

class ReelAssetIcon extends StatelessWidget {
  const ReelAssetIcon(this.icon, {super.key, this.scale = 1, this.color});

  final ReelIcon icon;
  final double scale;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // Size and center each PNG using its visible alpha bounds.
    final width = icon.width.r * scale;
    final pixelScale = width / icon.ink.width;
    final imageSize = icon.canvasSize * pixelScale;
    return SizedBox(
      width: width,
      height: icon.heightForWidth(width),
      child: Image.asset(
        'assets/images/reels_screen/${icon.asset}',
        width: imageSize,
        height: imageSize,
        fit: icon.fit,
        color: color,
        colorBlendMode: BlendMode.srcIn,
        cacheWidth: (imageSize * MediaQuery.devicePixelRatioOf(context)).ceil(),
        excludeFromSemantics: true,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) => Stack(
          children: [
            Positioned(
              left: -icon.ink.left * pixelScale,
              top: -icon.ink.top * pixelScale,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
