import 'package:material_ui/material_ui.dart';

abstract final class AppTypography {
  // Sampled from Image 1's magenta line (#D300C5) and paired secondary deep purple.
  static const reelChartAccentColor = Color(0xFFD300C5);
  static const reelChartSecondaryAccentColor = Color(0xFF464B92);
  static const reelChartSurfaceColor = Colors.white;
  static const reelChartGridlineColor = Color(0xFFE8EBEF);
  static const reelChartTrackColor = Color(0xFFE7E8EA);
  static const reelChartAxisLabelColor = Color(0xFF6B727D);
  static const reelChartGuideColor = Color(0xFF8F96A0);
  static const reelChartTooltipShadowColor = Color(0x1F000000);

  // Profile sizes are logical pixels. Flutter applies system text scaling.
  static const profileUsername = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 20,
    fontWeight: FontWeight.w500,
    fontStyle: FontStyle.normal,
    letterSpacing: 0,
    height: 1.15,
    color: Color(0xFF181818),
  );

  static const profileDisplayName = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0,
    color: Color(0xFF181818),
  );

  static const profileStatValue = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 15.5,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0,
    color: Color(0xFF181818),
  );

  static const profileStatLabel = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.2,
    letterSpacing: 0,
    color: Color(0xFF181818),
  );

  static const profileBio = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 14,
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
    fontSize: 11,
    color: const Color(0xFF535662),
  );

  static final profileAddBanners = profileDisplayName.copyWith(
    fontSize: 12,
    color: const Color(0xFF626262),
  );

  static final profileDashboardTitle = profileDisplayName.copyWith(
    fontSize: 14,
  );

  static final dashboardTitle = profileStatValue.copyWith(
    fontSize: 19,
    color: const Color(0xFF171717),
  );

  static final profileDashboardSubtitle = profileStatLabel.copyWith(
    fontSize: 12,
    color: const Color(0xFF626262),
  );

  static final profileAction = profileDisplayName.copyWith(fontSize: 13.5);

  static final dashboardSummaryHeading = profileStatValue.copyWith(
    fontSize: 16,
  );
  static final dashboardPeriodSelector = profileStatValue.copyWith(
    fontSize: 13.5,
    color: const Color(0xFF707782),
  );
  static final dashboardPeriodMenu = profileStatLabel.copyWith(fontSize: 14);
  static final dashboardMetricLabel = profileStatLabel.copyWith(
    fontSize: 13,
    color: const Color(0xFF707782),
  );
  static final dashboardMetricValue = profileStatValue.copyWith(fontSize: 21);
  static final dashboardMetricComparison = profileStatLabel.copyWith(
    fontSize: 12,
    color: const Color(0xFF707782),
  );
  static final dashboardViewsLabel = dashboardMetricLabel.copyWith(
    fontSize: 12.5,
  );
  static final dashboardViewsComparison = dashboardMetricComparison.copyWith(
    fontSize: 11.5,
  );

  static final profileReelViewCount = profileStatLabel.copyWith(
    fontSize: 11.5,
    color: Colors.white,
  );

  static final profileSampleReels = profileReelViewCount.copyWith(
    fontSize: 11,
    color: const Color(0xFF626262),
  );

  static final chartAxisLabel = profileStatLabel.copyWith(
    fontSize: 11,
    color: reelChartAxisLabelColor,
  );

  static final reelViewerTitle = profileDisplayName.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static final reelInsightsTitle = profileStatValue.copyWith(fontSize: 19);

  static final reelInsightsMetric = profileDisplayName.copyWith(fontSize: 13);
  static final reelSummaryHeading = profileDisplayName.copyWith(
    fontSize: 16,
    color: const Color(0xFF171717),
  );
  static final reelSummaryLabel = profileStatLabel.copyWith(
    fontSize: 12.5,
    color: const Color(0xFF5F6874),
  );
  static final reelSummaryValue = reelInsightsTitle.copyWith(
    fontSize: 20,
    color: const Color(0xFF171717),
  );
  static final reelImpactLabel = profileDisplayName.copyWith(fontSize: 14);
  static final reelImpactRate = profileStatValue.copyWith(fontSize: 16);
  static final reelImpactComparison = profileStatLabel.copyWith(
    fontSize: 11.5,
    color: const Color(0xFF626262),
  );

  static final reelViewerAuthor = profileDisplayName.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static final reelViewerCaption = profileStatLabel.copyWith(
    fontSize: 13.5,
    color: Colors.white,
  );

  static final reelViewerSecondary = profileReelViewCount.copyWith(
    color: const Color(0xFFE2DDEC),
  );

  static final reelViewerMetric = profileDisplayName.copyWith(
    fontSize: 12.5,
    color: Colors.white,
  );

  static final reelViewerAction = profileDisplayName.copyWith(
    fontSize: 12.5,
    color: Colors.white,
  );

  static ThemeData buildTheme() {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
    );
    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        titleLarge: base.textTheme.titleLarge?.copyWith(fontSize: 19),
        titleMedium: base.textTheme.titleMedium?.copyWith(fontSize: 16),
        titleSmall: base.textTheme.titleSmall?.copyWith(fontSize: 14),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 14),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 14),
        bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 12),
        labelLarge: base.textTheme.labelLarge?.copyWith(fontSize: 13.5),
        labelMedium: base.textTheme.labelMedium?.copyWith(fontSize: 12),
        labelSmall: base.textTheme.labelSmall?.copyWith(fontSize: 11),
      ),
    );
  }
}
