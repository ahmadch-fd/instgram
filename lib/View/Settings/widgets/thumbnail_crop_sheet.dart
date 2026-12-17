import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Res/app_typography.dart';
import '../../Reels/widgets/reel_poster_image.dart';

/// Interactive 9:16 portrait crop & reposition dialog for Reel cover thumbnails.
class ThumbnailCropSheet extends StatefulWidget {
  const ThumbnailCropSheet({super.key, required this.imagePath});

  final String imagePath;

  static Future<String?> show(BuildContext context, String imagePath) {
    return showDialog<String>(
      context: context,
      builder: (_) => ThumbnailCropSheet(imagePath: imagePath),
    );
  }

  @override
  State<ThumbnailCropSheet> createState() => _ThumbnailCropSheetState();
}

class _ThumbnailCropSheetState extends State<ThumbnailCropSheet> {
  final _boundaryKey = GlobalKey();
  final _controller = TransformationController();
  var _isExporting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _applyCrop() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final boundary =
          _boundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        if (mounted) Navigator.of(context).pop(null);
        return;
      }
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        if (mounted) Navigator.of(context).pop(null);
        return;
      }
      final tempDir = Directory.systemTemp.createTempSync('reel_crop_');
      final outFile = File(
        '${tempDir.path}${Platform.pathSeparator}cropped_${DateTime.now().microsecondsSinceEpoch}.png',
      );
      await outFile.writeAsBytes(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
        flush: true,
      );
      if (mounted) Navigator.of(context).pop(outFile.path);
    } catch (_) {
      if (mounted) Navigator.of(context).pop(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Crop & Reposition Cover',
              style: AppTypography.dashboardSummaryHeading,
            ),
            const SizedBox(height: 4),
            Text(
              'Pinch or drag to frame the 9:16 portrait cover.',
              style: AppTypography.profileDashboardSubtitle,
            ),
            const SizedBox(height: 12),
            Center(
              child: SizedBox(
                width: 180.w,
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: RepaintBoundary(
                      key: _boundaryKey,
                      child: ColoredBox(
                        color: const Color(0xFF101010),
                        child: InteractiveViewer(
                          transformationController: _controller,
                          minScale: 1.0,
                          maxScale: 4.0,
                          boundaryMargin: const EdgeInsets.all(60),
                          child: ReelPosterImage(
                            thumbnailUrl: widget.imagePath,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isExporting
                      ? null
                      : () => Navigator.of(context).pop(null),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  child: const Text('Cancel'),
                ),
                SizedBox(width: 8.w),
                FilledButton(
                  key: const ValueKey('crop-apply-button'),
                  onPressed: _isExporting ? null : _applyCrop,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  child: Text(_isExporting ? 'Saving...' : 'Apply'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
