import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Models/reel.dart';
import '../../../Res/app_typography.dart';

class ProfileReelsGrid extends StatelessWidget {
  const ProfileReelsGrid({super.key, required this.reels, this.onReelTap});

  final List<Reel> reels;
  final ValueChanged<Reel>? onReelTap;

  @override
  Widget build(BuildContext context) {
    if (reels.isEmpty) return const SizedBox.shrink();

    final onTap = onReelTap;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GridView.count(
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          crossAxisCount: 3,
          childAspectRatio: 9 / 16,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
          children: [
            for (final reel in reels)
              _ReelTile(
                key: ValueKey(reel.id),
                reel: reel,
                onTap: onTap == null ? null : () => onTap(reel),
              ),
          ],
        ),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(16.w, 8, 16.w, 8),
          child: Text('Sample reels', style: AppTypography.profileSampleReels),
        ),
      ],
    );
  }
}

class _ReelTile extends StatelessWidget {
  const _ReelTile({super.key, required this.reel, this.onTap});

  final Reel reel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${reel.viewCount} views',
      button: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ColoredBox(
          color: const Color(0xFF30343B),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                reel.thumbnailUrl,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: const Color(0xFFADB2BA),
                    size: 24.r,
                  ),
                ),
              ),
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
                          _formatViewCount(reel.viewCount),
                          style: AppTypography.profileReelViewCount,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatViewCount(int count) {
  if (count < 1000) return count.toString();

  final (divisor, suffix) = count >= 1000000 ? (1000000, 'M') : (1000, 'K');
  final rounded = (count / divisor).toStringAsFixed(1);
  return rounded.endsWith('.0')
      ? '${rounded.substring(0, rounded.length - 2)}$suffix'
      : '$rounded$suffix';
}
