import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Res/app_typography.dart';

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
            final photo = _buildAvatar(context, photoSize);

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

  Widget _buildAvatar(BuildContext context, double size) {
    final colors = Theme.of(context).colorScheme;
    final photo = avatar;
    final badgeSize = math.min(22.r, size / 2);

    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipOval(
            child: photo != null
                ? Image(
                    image: photo,
                    fit: BoxFit.cover,
                    semanticLabel: 'Profile photo',
                  )
                : ColoredBox(
                    color: colors.surfaceContainerHighest,
                    child: Center(
                      child: Icon(
                        Icons.person_outline,
                        color: colors.onSurfaceVariant,
                        size: size * 0.44,
                        semanticLabel: 'Profile photo placeholder',
                      ),
                    ),
                  ),
          ),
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
    final baseSize = style.fontSize!;
    final noteScale =
        MediaQuery.textScalerOf(context).scale(baseSize) / baseSize;
    final bubbleWidth = math.min(maxWidth, 86.w * noteScale);
    final overlap = math.min(12.r, photoSize / 3);

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Positioned(bottom: 0, child: photo),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: bubbleWidth),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13.r),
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
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6),
                  child: Text(note, textAlign: TextAlign.center, style: style),
                ),
              ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 4.w,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(displayName, style: AppTypography.profileDisplayName),
            ClipRect(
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
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 4.w,
            runSpacing: 6,
            children: [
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
            ],
          ),
        ),
      ],
    );
  }
}
