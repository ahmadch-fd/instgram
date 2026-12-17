import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Res/app_typography.dart';
import '../../Reels/widgets/reel_poster_image.dart';
import '../../Reels/widgets/reel_video_player.dart';

/// Gallery-only Video & Thumbnail upload section for Add/Edit Reel screens.
class ReelMediaUploadSection extends StatelessWidget {
  const ReelMediaUploadSection({
    super.key,
    required this.videoPath,
    required this.posterPath,
    required this.audioFilePath,
    required this.audioStartPositionMs,
    required this.musicVolume,
    required this.originalVideoVolume,
    required this.mediaErrorText,
    required this.onPickVideo,
    required this.onRemoveVideo,
    required this.onPickThumbnail,
    required this.onCropThumbnail,
    required this.onRemoveThumbnail,
  });

  final String? videoPath;
  final String? posterPath;
  final String? audioFilePath;
  final int audioStartPositionMs;
  final double musicVolume;
  final double originalVideoVolume;
  final String? mediaErrorText;

  final VoidCallback onPickVideo;
  final VoidCallback onRemoveVideo;
  final VoidCallback onPickThumbnail;
  final VoidCallback onCropThumbnail;
  final VoidCallback onRemoveThumbnail;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('reel-device-media-card'),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FC),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Video & Thumbnail',
              style: AppTypography.dashboardSummaryHeading,
            ),
            const SizedBox(height: 10),
            if (mediaErrorText != null) ...[
              DecoratedBox(
                key: const ValueKey('media-upload-error'),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCE8E6),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(10.w),
                  child: Text(
                    mediaErrorText!,
                    style: AppTypography.dashboardMetricComparison.copyWith(
                      color: const Color(0xFFB3261E),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            // Video Upload & Preview
            Text('Video', style: AppTypography.profileDisplayName),
            const SizedBox(height: 8),
            if (videoPath != null) ...[
              Center(
                child: Column(
                  children: [
                    SizedBox(
                      key: const ValueKey('add-reel-video-preview'),
                      width: 132.r,
                      height: 234.r,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: ReelVideoPlayer(
                          videoUrl: videoPath!,
                          posterUrl: posterPath ?? '',
                          autoPlay: false,
                          audioFilePath: audioFilePath,
                          audioStartPositionMs: audioStartPositionMs,
                          musicVolume: musicVolume,
                          originalVideoVolume: originalVideoVolume,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Preview Video', style: AppTypography.chartAxisLabel),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            Wrap(
              spacing: 8.w,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  key: const ValueKey('pick-reel-video-button'),
                  onPressed: onPickVideo,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.video_library_outlined),
                  label: Text(
                    videoPath == null
                        ? 'Upload Video from Gallery'
                        : 'Replace Video',
                  ),
                ),
                if (videoPath != null)
                  TextButton.icon(
                    key: const ValueKey('clear-reel-video-button'),
                    onPressed: onRemoveVideo,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: const Color(0xFFB3261E),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Remove Video'),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            // Thumbnail Upload & Preview
            Text('Thumbnail', style: AppTypography.profileDisplayName),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.w,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  key: const ValueKey('pick-reel-poster-button'),
                  onPressed: onPickThumbnail,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.image_outlined),
                  label: Text(
                    posterPath == null
                        ? 'Upload Thumbnail from Gallery'
                        : 'Replace Thumbnail',
                  ),
                ),
                if (posterPath != null) ...[
                  OutlinedButton.icon(
                    key: const ValueKey('crop-reel-poster-button'),
                    onPressed: onCropThumbnail,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      backgroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.crop_rounded),
                    label: const Text('Crop & Reposition'),
                  ),
                  TextButton.icon(
                    key: const ValueKey('clear-reel-poster-button'),
                    onPressed: onRemoveThumbnail,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: const Color(0xFFB3261E),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Remove Thumbnail'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    SizedBox(
                      width: 63.r,
                      height: 112.r,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: ReelPosterImage(
                          key: const ValueKey('add-reel-poster-preview'),
                          thumbnailUrl: posterPath ?? '',
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 72.r,
                      child: Text(
                        'Preview Thumbnail',
                        textAlign: TextAlign.center,
                        style: AppTypography.chartAxisLabel,
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        posterPath == null
                            ? 'No poster selected (placeholder shown)'
                            : 'Custom poster selected',
                        style: AppTypography.profileDashboardSubtitle,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Supports JPG, JPEG, PNG, and WebP portrait covers.',
                        style: AppTypography.chartAxisLabel,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
