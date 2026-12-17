import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Res/app_typography.dart';
import '../../../Res/reel_formatters.dart';

class ProfileDashboardCard extends StatelessWidget {
  const ProfileDashboardCard({
    super.key,
    required this.onTap,
    required this.viewsLast30Days,
    this.isSample = false,
  });

  final VoidCallback onTap;
  final int? viewsLast30Days;
  final bool isSample;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFF2F3F6),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your dashboard',
                        style: AppTypography.profileDashboardTitle,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        viewsLast30Days == null
                            ? 'No analytics available'
                            : '${formatReelViews(viewsLast30Days!)} views in the last 30 days.',
                        style: AppTypography.profileDashboardSubtitle,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                ClipRect(
                  child: Align(
                    // The 68 × 66 dot is offset within the 156 × 126 PNG.
                    alignment: const Alignment(9 / 44, 0.3),
                    widthFactor: 68 / 156,
                    heightFactor: 66 / 126,
                    child: Image.asset(
                      'assets/images/profile_screen/blue_dot.png',
                      width: 8.r * 156 / 68,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
