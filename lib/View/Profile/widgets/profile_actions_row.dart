import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Res/app_typography.dart';

class ProfileActionsRow extends StatelessWidget {
  const ProfileActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: const Color(0xFFF2F3F6),
      borderRadius: BorderRadius.circular(8.r),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6.w,
          children: [
            for (final label in ['Edit profile', 'Share profile'])
              Expanded(
                child: DecoratedBox(
                  decoration: decoration,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 36),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 6,
                      ),
                      child: Center(
                        child: Text(
                          label,
                          style: AppTypography.profileAction,
                          textAlign: TextAlign.center,
                        ),
                      ),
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
