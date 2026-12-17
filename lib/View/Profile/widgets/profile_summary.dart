import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Res/app_typography.dart';
import 'profile_avatar.dart';

class ProfileSummary extends StatelessWidget {
  const ProfileSummary({
    super.key,
    required this.displayName,
    required this.posts,
    required this.followers,
    required this.following,
    this.avatar,
    this.note,
  });

  final String displayName;
  final String posts;
  final String followers;
  final String following;
  final ImageProvider? avatar;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final noteText = note?.trim();
    return ColoredBox(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxAvatarWidth = constraints.maxWidth / 2;
            final photoSize = math.min(92.r, maxAvatarWidth);
            final detailsGap = math.min(
              16.w,
              (constraints.maxWidth - photoSize) * 0.06,
            );
            final photo = _buildAvatar(photoSize);

            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (noteText == null || noteText.isEmpty)
                  photo
                else
                  _AvatarNote(
                    photo: photo,
                    photoSize: photoSize,
                    maxWidth: maxAvatarWidth,
                    note: noteText,
                  ),
                SizedBox(width: detailsGap),
                Expanded(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: photoSize),
                    // Center short details against the photo, below the note.
                    child: Center(
                      child: _ProfileDetails(
                        displayName: displayName,
                        stats: [
                          (posts, 'posts'),
                          (followers, 'followers'),
                          (following, 'following'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAvatar(double size) {
    final badgeSize = math.min(22.r, size / 2);

    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ProfileAvatar(size: size, photo: avatar),
          Positioned(
            right: 0,
            bottom: 0,
            child: ExcludeSemantics(
              child: Container(
                width: badgeSize,
                height: badgeSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF202124),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Icon(
                  Icons.add,
                  color: Colors.white,
                  size: badgeSize * 0.62,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarNote extends StatelessWidget {
  const _AvatarNote({
    required this.photo,
    required this.photoSize,
    required this.maxWidth,
    required this.note,
  });

  final Widget photo;
  final double photoSize;
  final double maxWidth;
  final String note;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.profileNote;
    final bubbleWidth = math.min(maxWidth, math.max(photoSize, 100.w));
    final overlap = math.min(12.r, photoSize / 3);

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Positioned(bottom: 0, child: photo),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: bubbleWidth),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: const Color(0xFFE6E2E9)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0x14000000),
                          blurRadius: 6.r,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5,
                      ),
                      child: Semantics(
                        label: note,
                        child: ExcludeSemantics(
                          child: Text(
                            note,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: style,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 16.w,
                  bottom: -4.r,
                  child: ExcludeSemantics(
                    child: Container(
                      key: const ValueKey('profile-note-tail-dot'),
                      width: 9.r,
                      height: 9.r,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFE6E2E9),
                          width: 0.75,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 22.w,
                  bottom: -9.r,
                  child: ExcludeSemantics(
                    child: Container(
                      key: const ValueKey('profile-note-tail-subdot'),
                      width: 5.r,
                      height: 5.r,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFE6E2E9),
                          width: 0.75,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Size the stack from the wrapping note and the rest of the photo.
            SizedBox(width: photoSize, height: photoSize - overlap),
          ],
        ),
      ],
    );
  }
}

class _ProfileDetails extends StatelessWidget {
  const _ProfileDetails({required this.displayName, required this.stats});

  final String displayName;
  final List<(String, String)> stats;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final boldText = MediaQuery.boldTextOf(context);
    final direction = Directionality.of(context);
    final locale = Localizations.maybeLocaleOf(context);

    TextStyle resolve(TextStyle s) =>
        boldText ? s.copyWith(fontWeight: FontWeight.bold) : s;

    final badge = ClipRect(
      child: Align(
        // Crop the badge PNG's transparent margins.
        alignment: const Alignment(-1 / 3, 0.77),
        widthFactor: 123 / 222,
        heightFactor: 122 / 174,
        child: Image.asset(
          'assets/images/profile_screen/check_badge.png',
          width: 26.r,
          semanticLabel: 'Verification badge',
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          textDirection: direction,
          textScaler: textScaler,
          locale: locale,
          maxLines: 1,
        );
        var totalStatsWidth = 0.0;
        for (final (count, label) in stats) {
          painter.text = TextSpan(
            text: count,
            style: resolve(AppTypography.profileStatValue),
          );
          painter.layout();
          final countW = painter.width.ceilToDouble();

          painter.text = TextSpan(
            text: label,
            style: resolve(AppTypography.profileStatLabel),
          );
          painter.layout();
          final labelW = painter.width.ceilToDouble();

          totalStatsWidth += math.max(countW, labelW);
        }
        painter.dispose();

        final singleRowStatsFit =
            totalStatsWidth + (stats.length - 1) * 4.0 <= constraints.maxWidth;

        final statWidgets = [
          for (final (count, label) in stats)
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(count, style: AppTypography.profileStatValue),
                const SizedBox(height: 2),
                Text(label, style: AppTypography.profileStatLabel),
              ],
            ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    displayName,
                    style: AppTypography.profileDisplayName,
                  ),
                ),
                SizedBox(width: 4.w),
                badge,
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: singleRowStatsFit
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: statWidgets,
                    )
                  : Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 4.w,
                      runSpacing: 6,
                      children: statWidgets,
                    ),
            ),
          ],
        );
      },
    );
  }
}
