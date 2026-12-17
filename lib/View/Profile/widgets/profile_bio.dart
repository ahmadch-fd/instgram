import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Res/app_typography.dart';

class ProfileBio extends StatelessWidget {
  const ProfileBio({
    super.key,
    this.bio = '🎥 Bringing GTA 6 to Life with AI',
    this.hashtags = '#gtavi #ai',
  });

  final String bio;
  final String hashtags;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(bio, style: AppTypography.profileBio),
          if (hashtags.trim().isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(hashtags, style: AppTypography.profileHashtags),
          ],
          const SizedBox(height: 12),
          _buildAddBannersPill(),
        ],
      ),
    );
  }

  Widget _buildAddBannersPill() {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DecoratedBox(
        decoration: const ShapeDecoration(
          color: Colors.white,
          shape: StadiumBorder(side: BorderSide(color: Color(0xFFE3E3E3))),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add,
                size: 15.r,
                color: AppTypography.profileAddBanners.color,
              ),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  'Add banners',
                  style: AppTypography.profileAddBanners,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
