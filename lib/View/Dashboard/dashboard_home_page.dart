import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../Models/dashboard_summary.dart';
import '../../Res/app_typography.dart';
import '../../Res/reel_formatters.dart';
import '../../View_Model/provider/dashboard_summary_provider.dart';
import '../Reels/widgets/reel_views_chart.dart';

class DashboardHomePage extends StatelessWidget {
  const DashboardHomePage({super.key});

  @override
  Widget build(BuildContext context) => const _DashboardHomeContent();
}

class _DashboardHomeContent extends StatelessWidget {
  const _DashboardHomeContent();

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardSummaryProvider>(
      builder: (context, summaryProvider, _) {
        final rawSummary = summaryProvider.summary;
        final summary = (rawSummary != null && !rawSummary.isSample)
            ? rawSummary
            : null;
        return ColoredBox(
          key: const ValueKey('dashboard-home-background'),
          color: Colors.white,
          child: ListView(
            key: const PageStorageKey('dashboard-home'),
            children: [
              _SummaryPanel(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SummaryHeader(provider: summaryProvider),
                      SizedBox(height: 8.h),
                      if (summary == null)
                        const _UnavailableSummary()
                      else
                        _SummaryCards(
                          summary: summary,
                          period: summaryProvider.period,
                        ),
                    ],
                  ),
                ),
              ),
              const _DashboardToolsPanel(),
            ],
          ),
        );
      },
    );
  }
}

class _DashboardToolsPanel extends StatelessWidget {
  const _DashboardToolsPanel();

  static const _tools =
      <
        ({
          String label,
          IconData? icon,
          String? assetPath,
          Rect? inkBounds,
          Color? iconColor,
        })
      >[
        (
          label: 'Account Status',
          icon: Icons.check_circle,
          assetPath: null,
          inkBounds: null,
          iconColor: Color(0xFF168B4F),
        ),
        (
          label: 'Ad tools',
          icon: Icons.trending_up,
          assetPath: null,
          inkBounds: null,
          iconColor: null,
        ),
        (
          label: 'Monetization',
          icon: null,
          assetPath: 'assets/images/dashboard1/Money Banknote.png',
          inkBounds: Rect.fromLTWH(46, 108, 420, 305),
          iconColor: null,
        ),
        (
          label: 'Monthly recap',
          icon: null,
          assetPath: 'assets/images/dashboard1/History Clock.png',
          inkBounds: Rect.fromLTWH(56, 46, 399, 420),
          iconColor: null,
        ),
        (
          label: 'Scheduled content',
          icon: null,
          assetPath: 'assets/images/dashboard1/Calendar.png',
          inkBounds: Rect.fromLTWH(46, 46, 420, 420),
          iconColor: null,
        ),
        (
          label: 'Trial reels',
          icon: null,
          assetPath: 'assets/images/dashboard1/Dashed Circle Play.png',
          inkBounds: Rect.fromLTWH(46, 46, 420, 420),
          iconColor: null,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTypography.profileDisplayName;
    final textScaler = MediaQuery.textScalerOf(context);
    final boldText = MediaQuery.boldTextOf(context);
    final measuredLabelStyle = boldText
        ? labelStyle.copyWith(fontWeight: FontWeight.bold)
        : labelStyle;
    final tilePadding = 12.w;
    final spacing = 12.w;

    return DecoratedBox(
      key: const ValueKey('dashboard-tools-panel'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16.r),
          topRight: Radius.circular(16.r),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tools',
                      style: AppTypography.dashboardSummaryHeading,
                    ),
                  ),
                  SizedBox.square(
                    dimension: 48,
                    child: Center(
                      child: Icon(
                        Icons.chevron_right,
                        size: 24.r,
                        color: const Color(0xFF171717),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            LayoutBuilder(
              builder: (context, constraints) {
                final painter = TextPainter(
                  textDirection: Directionality.of(context),
                  textScaler: textScaler,
                  locale: Localizations.maybeLocaleOf(context),
                );
                var widestWordWidth = 0.0;
                for (final tool in _tools) {
                  for (final word in tool.label.split(RegExp(r'\s+'))) {
                    painter.text = TextSpan(
                      text: word,
                      style: measuredLabelStyle,
                    );
                    painter.layout();
                    widestWordWidth = math.max(
                      widestWordWidth,
                      painter.width.ceilToDouble(),
                    );
                  }
                }
                var columns = 1;
                for (final candidate in const [3, 2, 1]) {
                  final candidateWidth =
                      (constraints.maxWidth - spacing * (candidate - 1)) /
                      candidate;
                  if (candidateWidth - tilePadding * 2 >= widestWordWidth &&
                      candidateWidth >= 92) {
                    columns = candidate;
                    break;
                  }
                }
                final tileWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                var maxLabelHeight = 0.0;
                for (final tool in _tools) {
                  painter.text = TextSpan(
                    text: tool.label,
                    style: measuredLabelStyle,
                  );
                  painter.layout(maxWidth: tileWidth - tilePadding * 2);
                  maxLabelHeight = math.max(
                    maxLabelHeight,
                    painter.height.ceilToDouble(),
                  );
                }
                painter.dispose();
                final tileHeight = math.max(
                  108.h,
                  tilePadding * 2 + maxLabelHeight + 16.h + 24.r,
                );

                return GridView.builder(
                  key: const ValueKey('dashboard-tools-grid'),
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                    mainAxisExtent: tileHeight,
                  ),
                  itemCount: _tools.length,
                  itemBuilder: (context, index) {
                    final tool = _tools[index];
                    return _DashboardToolTile(
                      key: ValueKey(
                        'dashboard-tool-${tool.label.toLowerCase().replaceAll(' ', '-')}',
                      ),
                      label: tool.label,
                      icon: tool.icon,
                      assetPath: tool.assetPath,
                      inkBounds: tool.inkBounds,
                      iconColor: tool.iconColor,
                      labelStyle: labelStyle,
                      padding: tilePadding,
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardToolTile extends StatelessWidget {
  const _DashboardToolTile({
    super.key,
    required this.label,
    required this.icon,
    required this.assetPath,
    required this.inkBounds,
    required this.iconColor,
    required this.labelStyle,
    required this.padding,
  });

  final String label;
  final IconData? icon;
  final String? assetPath;
  final Rect? inkBounds;
  final Color? iconColor;
  final TextStyle labelStyle;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final toolKey = label.toLowerCase().replaceAll(' ', '-');
    final toolIcon = assetPath != null && inkBounds != null
        ? _DashboardToolAssetIcon(assetPath: assetPath!, inkBounds: inkBounds!)
        : Icon(icon, size: 24.r, color: iconColor ?? const Color(0xFF171717));

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF2F3F5),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: labelStyle),
            const Spacer(),
            SizedBox(
              key: ValueKey('dashboard-tool-icon-$toolKey'),
              child: toolIcon,
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardToolAssetIcon extends StatelessWidget {
  const _DashboardToolAssetIcon({
    required this.assetPath,
    required this.inkBounds,
  });

  static const _canvasSize = 512.0;

  final String assetPath;
  final Rect inkBounds;

  @override
  Widget build(BuildContext context) {
    final size = 24.r;
    final scale = size / math.max(inkBounds.width, inkBounds.height);
    final imageSize = _canvasSize * scale;
    return SizedBox(
      width: inkBounds.width * scale,
      height: inkBounds.height * scale,
      child: ClipRect(
        child: Stack(
          children: [
            Positioned(
              left: -inkBounds.left * scale,
              top: -inkBounds.top * scale,
              child: Image.asset(
                assetPath,
                width: imageSize,
                height: imageSize,
                fit: BoxFit.contain,
                cacheWidth: (imageSize * MediaQuery.devicePixelRatioOf(context))
                    .ceil(),
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryPanel extends StatelessWidget {
  const _SummaryPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('dashboard-summary-panel'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16.r),
          bottomRight: Radius.circular(16.r),
        ),
      ),
      child: child,
    );
  }
}

class DashboardPeriodPicker extends StatelessWidget {
  const DashboardPeriodPicker({
    super.key,
    required this.period,
    required this.supportedPeriods,
    required this.onSelected,
    this.labelStyle,
    this.horizontalPadding = 0,
    this.wrapLabel = false,
  });

  final DashboardSummaryPeriod period;
  final List<DashboardSummaryPeriod> supportedPeriods;
  final ValueChanged<DashboardSummaryPeriod> onSelected;
  final TextStyle? labelStyle;
  final double horizontalPadding;
  final bool wrapLabel;

  @override
  Widget build(BuildContext context) {
    final style = labelStyle ?? AppTypography.dashboardPeriodSelector;
    final label = Text(period.label, style: style, softWrap: wrapLabel);
    return PopupMenuButton<DashboardSummaryPeriod>(
      tooltip: 'Select reporting period',
      padding: EdgeInsets.zero,
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final supportedPeriod in supportedPeriods)
          PopupMenuItem(
            value: supportedPeriod,
            child: Text(
              supportedPeriod.label,
              style: AppTypography.dashboardPeriodMenu,
            ),
          ),
      ],
      child: Semantics(
        button: true,
        label: 'Reporting period, ${period.label}',
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (wrapLabel) Flexible(child: label) else label,
                SizedBox(width: 4.w),
                Icon(
                  key: const ValueKey('dashboard-period-chevron'),
                  Icons.keyboard_arrow_down,
                  size: 22.r,
                  color: const Color(0xFF707782),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.provider});

  final DashboardSummaryProvider provider;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final boldText = MediaQuery.boldTextOf(context);
    final headingStyle = AppTypography.dashboardSummaryHeading;
    final periodStyle = AppTypography.dashboardPeriodSelector;
    final measuredHeadingStyle = boldText
        ? headingStyle.copyWith(fontWeight: FontWeight.bold)
        : headingStyle;
    final measuredPeriodStyle = boldText
        ? periodStyle.copyWith(fontWeight: FontWeight.bold)
        : periodStyle;
    final gap = 12.w;

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: textScaler,
          locale: Localizations.maybeLocaleOf(context),
          maxLines: 1,
        );
        painter.text = TextSpan(text: 'Summary', style: measuredHeadingStyle);
        painter.layout();
        final headingWidth = painter.width.ceilToDouble();

        painter.text = TextSpan(
          text: provider.period.label,
          style: measuredPeriodStyle,
        );
        painter.layout();
        final periodWidth = painter.width.ceilToDouble();
        painter.dispose();

        final pickerWidth = math.max(48.0, periodWidth + 4.w + 22.r);
        final singleRowFits =
            headingWidth + gap + pickerWidth <= constraints.maxWidth;

        if (singleRowFits) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: Text('Summary', style: headingStyle)),
              DashboardPeriodPicker(
                period: provider.period,
                supportedPeriods: provider.supportedPeriods,
                onSelected: provider.selectPeriod,
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Summary', style: headingStyle),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                child: DashboardPeriodPicker(
                  period: provider.period,
                  supportedPeriods: provider.supportedPeriods,
                  onSelected: provider.selectPeriod,
                  wrapLabel: true,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SummaryCards extends StatelessWidget {
  const _SummaryCards({required this.summary, required this.period});

  final DashboardSummary summary;
  final DashboardSummaryPeriod period;

  bool _columnsFit(BuildContext context, double maxWidth) {
    if (maxWidth < 350) return false;
    final textScaler = MediaQuery.textScalerOf(context);
    if (textScaler.scale(16) <= 18) return true;
    final leftInner = (maxWidth - 12.w) * 11 / 20 - 32.w;
    final rightInner = (maxWidth - 12.w) * 9 / 20 - 32.w;
    if (leftInner <= 0 || rightInner <= 0) return false;

    final boldText = MediaQuery.boldTextOf(context);
    TextStyle resolve(TextStyle s) =>
        boldText ? s.copyWith(fontWeight: FontWeight.bold) : s;

    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: textScaler,
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    );

    bool fits(String text, TextStyle style, double width) {
      painter.text = TextSpan(text: text, style: resolve(style));
      painter.layout();
      return painter.width.ceilToDouble() <= width;
    }

    final viewsValueFits = fits(
      formatReelMetric(summary.views),
      AppTypography.dashboardMetricValue,
      leftInner,
    );
    final followersValueFits = fits(
      formatReelMetric(summary.followers),
      AppTypography.dashboardMetricValue,
      rightInner,
    );
    final netFollowersValueFits = fits(
      formatReelMetric(summary.netFollowers),
      AppTypography.dashboardMetricValue,
      rightInner,
    );
    final netFollowersLabelFits = fits(
      'Net followers',
      AppTypography.dashboardMetricLabel,
      rightInner,
    );
    painter.dispose();

    return viewsValueFits &&
        followersValueFits &&
        netFollowersValueFits &&
        netFollowersLabelFits;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = !_columnsFit(context, constraints.maxWidth);
        final points = summary.viewsTrend;
        final viewsWidth = stacked
            ? constraints.maxWidth
            : (constraints.maxWidth - 12.w) * 11 / 20;
        final chartWidth = viewsWidth - 32.w;
        final chartHeight = points == null || points.isEmpty
            ? 0.0
            : ReelViewsChart.heightForWidth(
                context,
                width: chartWidth,
                points: points,
                start: points.first.date,
                end: points.last.date,
                compact: true,
              );
        final viewsCard = _ViewsMetricCard(
          summary: summary,
          period: period,
          chartHeight: chartHeight,
        );
        final followersCard = _MetricCard(
          key: const ValueKey('dashboard-followers-card'),
          label: 'Followers',
          value: formatReelMetric(summary.followers),
          comparison: _comparison(
            summary.followersChangePercent,
            summary.followersComparisonLabel,
          ),
        );
        final netFollowersCard = _MetricCard(
          key: const ValueKey('dashboard-net-followers-card'),
          label: 'Net followers',
          value: formatReelMetric(summary.netFollowers),
        );

        if (stacked) {
          return Column(
            key: const ValueKey('dashboard-summary-stacked'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              viewsCard,
              SizedBox(height: 12.h),
              followersCard,
              SizedBox(height: 12.h),
              netFollowersCard,
            ],
          );
        }

        return IntrinsicHeight(
          key: const ValueKey('dashboard-summary-columns'),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 11, child: viewsCard),
              SizedBox(width: 12.w),
              Expanded(
                flex: 9,
                child: Column(
                  children: [
                    Expanded(child: followersCard),
                    SizedBox(height: 12.h),
                    Expanded(child: netFollowersCard),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    super.key,
    required this.label,
    required this.value,
    this.comparison,
    this.child,
    this.labelStyle,
    this.comparisonStyle,
    this.comparisonGap = 2,
  });

  final String label;
  final String value;
  final String? comparison;
  final Widget? child;
  final TextStyle? labelStyle;
  final TextStyle? comparisonStyle;
  final double comparisonGap;

  @override
  Widget build(BuildContext context) {
    return _CardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: labelStyle ?? AppTypography.dashboardMetricLabel),
          SizedBox(height: 6.h),
          Text(value, style: AppTypography.dashboardMetricValue),
          if (comparison != null) ...[
            SizedBox(height: comparisonGap.h),
            Text(
              comparison!,
              style: comparisonStyle ?? AppTypography.dashboardMetricComparison,
            ),
          ],
          if (child != null) ...[SizedBox(height: 12.h), child!],
        ],
      ),
    );
  }
}

class _ViewsMetricCard extends StatelessWidget {
  const _ViewsMetricCard({
    required this.summary,
    required this.period,
    required this.chartHeight,
  });

  final DashboardSummary summary;
  final DashboardSummaryPeriod period;
  final double chartHeight;

  @override
  Widget build(BuildContext context) {
    final points = summary.viewsTrend;
    return _MetricCard(
      key: const ValueKey('dashboard-views-card'),
      label: 'Views',
      value: formatReelMetric(summary.views),
      labelStyle: AppTypography.dashboardViewsLabel,
      comparisonStyle: AppTypography.dashboardViewsComparison,
      comparisonGap: 4,
      comparison: _comparison(
        summary.viewsChangePercent,
        summary.viewsComparisonLabel,
      ),
      child: points == null || points.isEmpty
          ? const _EmptyTrend()
          : SizedBox(
              height: chartHeight,
              child: ReelViewsChart(
                key: ValueKey(('dashboard-views-trend', period)),
                points: points,
                start: points.first.date,
                end: points.last.date,
                compact: true,
                semanticsLabel: 'Views trend chart',
              ),
            ),
    );
  }
}

class _CardSurface extends StatelessWidget {
  const _CardSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF2F3F5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Padding(padding: EdgeInsets.all(16.w), child: child),
    );
  }
}

class _EmptyTrend extends StatelessWidget {
  const _EmptyTrend();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 28.h),
      child: Text(
        'Views trend data unavailable',
        style: AppTypography.dashboardMetricComparison,
      ),
    );
  }
}

class _UnavailableSummary extends StatelessWidget {
  const _UnavailableSummary();

  @override
  Widget build(BuildContext context) {
    return _CardSurface(
      child: Text(
        'No analytics available',
        style: AppTypography.dashboardMetricComparison,
      ),
    );
  }
}

String? _comparison(double? percent, String? periodLabel) {
  if (percent == null || periodLabel == null) return null;
  final prefix = percent > 0 ? '+' : '';
  return '$prefix${percent.toStringAsFixed(1)}% vs. $periodLabel';
}
