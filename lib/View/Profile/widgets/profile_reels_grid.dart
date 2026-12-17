import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Models/reel.dart';
import '../../../Res/app_typography.dart';
import '../../../Res/reel_formatters.dart';
import '../../Reels/widgets/reel_poster_image.dart';

class ProfileReelsGrid extends StatelessWidget {
  const ProfileReelsGrid({
    super.key,
    required this.reels,
    this.onReelTap,
    this.showDraftTile = false,
    this.showViewCounts = true,
  });

  final List<Reel> reels;
  final ValueChanged<Reel>? onReelTap;
  final bool showDraftTile;
  final bool showViewCounts;

  @override
  Widget build(BuildContext context) {
    if (reels.isEmpty && !showDraftTile) return const SizedBox.shrink();

    final onTap = onReelTap;
    return GridView.count(
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      crossAxisCount: 3,
      childAspectRatio: 9 / 16,
      crossAxisSpacing: 2,
      mainAxisSpacing: 2,
      children: [
        if (showDraftTile)
          _DraftsTile(
            key: const ValueKey('profile-drafts-tile'),
            backdropUrl: reels.firstOrNull?.thumbnailUrl,
          ),
        for (final reel in reels)
          _ReelTile(
            key: ValueKey(reel.id),
            reel: reel,
            showViewCount: showViewCounts,
            onTap: onTap == null ? null : () => onTap(reel),
          ),
      ],
    );
  }
}

class _DraftsTile extends StatelessWidget {
  const _DraftsTile({super.key, this.backdropUrl});

  final String? backdropUrl;

  @override
  Widget build(BuildContext context) {
    final backdrop = backdropUrl?.trim();
    return Semantics(
      label: 'Drafts and trial reels',
      child: ColoredBox(
        color: const Color(0xFF262A32),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (backdrop != null && backdrop.isNotEmpty)
              ReelPosterImage(
                thumbnailUrl: backdrop,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                placeholder: const ColoredBox(color: Color(0xFF262A32)),
              ),
            const ColoredBox(color: Color(0x8A000000)),
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: Text(
                  'Drafts and trial reels',
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.profileReelViewCount.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReelTile extends StatelessWidget {
  const _ReelTile({
    super.key,
    required this.reel,
    this.showViewCount = true,
    this.onTap,
  });

  final Reel reel;
  final bool showViewCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: reel.isDemo ? 'Reel' : '${reel.viewCount} views',
      button: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ColoredBox(
          color: const Color(0xFF30343B),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ReelPosterImage(
                thumbnailUrl: reel.thumbnailUrl,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                placeholder: Center(
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: const Color(0xFFADB2BA),
                    size: 24.r,
                  ),
                ),
              ),
              if (showViewCount && !reel.isDemo) ...[
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xA6000000)],
                      stops: [0.6, 1],
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 8.w,
                  end: 8.w,
                  bottom: 8,
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        Icon(
                          Icons.visibility_outlined,
                          size: 14.r,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4.w),
                        Flexible(
                          child: Text(
                            formatReelViews(reel.viewCount),
                            style: AppTypography.profileReelViewCount,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
