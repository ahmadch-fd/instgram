import 'package:material_ui/material_ui.dart';

abstract final class AppTypography {
  // Profile sizes are logical pixels. Flutter applies system text scaling.
  static const profileUsername = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 22,
    fontWeight: FontWeight.w500,
    fontStyle: FontStyle.normal,
    letterSpacing: 0,
    height: 1.15,
    color: Color(0xFF181818),
  );

  static const profileDisplayName = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0,
    color: Color(0xFF181818),
  );

  static const profileStatValue = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0,
    color: Color(0xFF181818),
  );

  static const profileStatLabel = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 14.5,
    fontWeight: FontWeight.w400,
    height: 1.2,
    letterSpacing: 0,
    color: Color(0xFF181818),
  );

  static const profileBio = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 15.5,
    fontWeight: FontWeight.w400,
    height: 1.2,
    letterSpacing: 0,
    color: Color(0xFF181818),
    fontFamilyFallback: [
      'Noto Color Emoji',
      'Segoe UI Emoji',
      'Apple Color Emoji',
    ],
  );

  static final profileHashtags = profileBio.copyWith(
    color: const Color(0xFF464B92),
  );

  static final profileNote = profileStatLabel.copyWith(
    fontSize: 11.5,
    color: const Color(0xFF535662),
  );

  static final profileAddBanners = profileDisplayName.copyWith(
    fontSize: 13,
    color: const Color(0xFF626262),
  );

  static final profileDashboardTitle = profileDisplayName.copyWith(
    fontSize: 16,
  );

  static final profileDashboardSubtitle = profileStatLabel.copyWith(
    fontSize: 14,
    color: const Color(0xFF626262),
  );

  static final profileAction = profileDisplayName.copyWith(fontSize: 14.5);

  static final profileReelViewCount = profileStatLabel.copyWith(
    fontSize: 12,
    color: Colors.white,
  );

  static final profileSampleReels = profileReelViewCount.copyWith(
    fontSize: 11.5,
    color: const Color(0xFF626262),
  );

  static final reelViewerTitle = profileDisplayName.copyWith(
    fontSize: 18,
    color: Colors.white,
  );

  static final reelViewerAuthor = profileDisplayName.copyWith(
    color: Colors.white,
  );

  static final reelViewerCaption = profileStatLabel.copyWith(
    fontSize: 14,
    color: Colors.white,
  );

  static final reelViewerSecondary = profileReelViewCount.copyWith(
    color: const Color(0xFFE2DDEC),
  );

  static final reelViewerAction = profileDisplayName.copyWith(
    fontSize: 13,
    color: Colors.white,
  );
}
