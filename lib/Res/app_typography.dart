import 'package:material_ui/material_ui.dart';

abstract final class AppTypography {
  static const reelChartAccentColor = Color(0xFFC000A8);
  static const reelChartSecondaryAccentColor = Color(0xFF464B92);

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
    color: reelChartSecondaryAccentColor,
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

  static final dashboardTitle = profileStatValue.copyWith(
    fontSize: 20,
    color: const Color(0xFF171717),
  );

  static final profileDashboardSubtitle = profileStatLabel.copyWith(
    fontSize: 14,
    color: const Color(0xFF626262),
  );

  static final profileAction = profileDisplayName.copyWith(fontSize: 14.5);

  static final dashboardSummaryHeading = profileStatValue.copyWith(
    fontSize: 20,
  );
  static final dashboardPeriodSelector = profileStatValue.copyWith(
    fontSize: 16,
    color: const Color(0xFF707782),
  );
  static final dashboardPeriodMenu = profileStatLabel.copyWith(fontSize: 16);
  static final dashboardMetricLabel = profileStatLabel.copyWith(
    fontSize: 14.5,
    color: const Color(0xFF707782),
  );
  static final dashboardMetricValue = profileStatValue.copyWith(fontSize: 24);
  static final dashboardMetricComparison = profileStatLabel.copyWith(
    fontSize: 14,
    color: const Color(0xFF707782),
  );
  static final dashboardViewsLabel = dashboardMetricLabel.copyWith(
    fontSize: 13,
  );
  static final dashboardViewsComparison = dashboardMetricComparison.copyWith(
    fontSize: 12,
  );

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
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static final reelInsightsTitle = profileStatValue.copyWith(fontSize: 20);

  static final reelInsightsMetric = profileDisplayName.copyWith(fontSize: 14);
  static final reelSummaryHeading = profileDisplayName.copyWith(
    fontSize: 17,
    color: const Color(0xFF171717),
  );
  static final reelSummaryLabel = profileStatLabel.copyWith(
    fontSize: 13,
    color: const Color(0xFF5F6874),
  );
  static final reelSummaryValue = reelInsightsTitle.copyWith(
    color: const Color(0xFF171717),
  );
  static final reelImpactLabel = profileDisplayName.copyWith(fontSize: 15);
  static final reelImpactRate = profileStatValue.copyWith(fontSize: 17);
  static final reelImpactComparison = profileStatLabel.copyWith(
    fontSize: 12,
    color: const Color(0xFF626262),
  );

  static final reelViewerAuthor = profileDisplayName.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static final reelViewerCaption = profileStatLabel.copyWith(
    fontSize: 14,
    color: Colors.white,
  );

  static final reelViewerSecondary = profileReelViewCount.copyWith(
    color: const Color(0xFFE2DDEC),
  );

  static final reelViewerMetric = profileDisplayName.copyWith(
    fontSize: 13,
    color: Colors.white,
  );

  static final reelViewerAction = profileDisplayName.copyWith(
    fontSize: 13,
    color: Colors.white,
  );
}
