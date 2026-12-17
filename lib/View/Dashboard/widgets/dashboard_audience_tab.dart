import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Models/dashboard_summary.dart';
import '../../../Models/reel.dart';
import '../../../Models/reel_view_history.dart';
import '../../../Res/app_typography.dart';
import '../../../Res/reel_formatters.dart';
import '../../../View_Model/provider/dashboard_summary_provider.dart';
import '../dashboard_home_page.dart';

enum DashboardLocationTab { countries, cities }

class DashboardAudienceTab extends StatefulWidget {
  const DashboardAudienceTab({super.key, required this.provider});

  final DashboardSummaryProvider provider;

  @override
  State<DashboardAudienceTab> createState() => _DashboardAudienceTabState();
}

class _DashboardAudienceTabState extends State<DashboardAudienceTab> {
  static const _bgColor = Color(0xFFFFFFFF);
  static const _primaryText = Color(0xFF101010);
  static const _secondaryText = Color(0xFF737373);
  static const _trackColor = Color(0xFFE7E8EA);
  static const _separatorColor = Color(0xFFF3F4F6);
  static const _womenColor = Color(0xFFC93CC7);
  static const _menColor = Color(0xFFE587E0);
  static const _trendColor = Color(0xFFC93CC7);
  static const _selectedFilterBg = Color(0xFFF0F1F3);

  static const _ageGroups = [
    '13–17',
    '18–24',
    '25–34',
    '35–44',
    '45–54',
    '55–64',
    '65+',
  ];

  var _locationTab = DashboardLocationTab.countries;

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final rawSummary = provider.summary;
    final summary = (rawSummary != null && !rawSummary.isSample)
        ? rawSummary
        : null;

    return ColoredBox(
      key: const ValueKey('dashboard-audience-background'),
      color: _bgColor,
      child: ListView(
        key: const PageStorageKey('dashboard-audience'),
        padding: EdgeInsets.only(bottom: 24.h),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 0),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: DashboardPeriodPicker(
                key: const ValueKey('dashboard-audience-period-selector'),
                period: provider.period,
                supportedPeriods: provider.supportedPeriods,
                onSelected: provider.selectPeriod,
                labelStyle: AppTypography.dashboardPeriodSelector.copyWith(
                  color: _secondaryText,
                ),
                horizontalPadding: 8.w,
                wrapLabel: true,
              ),
            ),
          ),
          if (summary == null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 32.h),
              child: Text(
                'No analytics available',
                style: AppTypography.dashboardMetricComparison.copyWith(
                  color: _secondaryText,
                ),
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
              child: _AudienceTrendSection(
                points: summary.followersTrend,
                period: provider.period,
                lineColor: _trendColor,
                axisColor: _secondaryText,
                primaryText: _primaryText,
              ),
            ),
            Container(
              key: const ValueKey('dashboard-audience-separator'),
              height: 6.h,
              color: _separatorColor,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GenderSection(
                    demographics:
                        summary.accountAudienceDemographics[ReelAudienceCategory
                            .gender] ??
                        const [],
                    primaryText: _primaryText,
                    trackColor: _trackColor,
                    womenColor: _womenColor,
                    menColor: _menColor,
                    secondaryText: _secondaryText,
                  ),
                  SizedBox(height: 24.h),
                  _AgeRangeSection(
                    ageGroups: _ageGroups,
                    ageDemographics:
                        summary.accountAudienceDemographics[ReelAudienceCategory
                            .age] ??
                        const [],
                    genderDemographics:
                        summary.accountAudienceDemographics[ReelAudienceCategory
                            .gender] ??
                        const [],
                    ageGenderSplits: summary.accountAudienceAgeGenderSplits,
                    primaryText: _primaryText,
                    secondaryText: _secondaryText,
                    trackColor: _trackColor,
                    womenColor: _womenColor,
                    menColor: _menColor,
                  ),
                  SizedBox(height: 24.h),
                  _TopLocationsSection(
                    selectedTab: _locationTab,
                    onTabChanged: (tab) => setState(() => _locationTab = tab),
                    countries:
                        summary.accountAudienceDemographics[ReelAudienceCategory
                            .country] ??
                        const [],
                    cities: summary.accountAudienceCities,
                    primaryText: _primaryText,
                    secondaryText: _secondaryText,
                    trackColor: _trackColor,
                    barColor: _womenColor,
                    selectedFilterBg: _selectedFilterBg,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.infoTooltip,
    required this.primaryText,
  });

  final String title;
  final String infoTooltip;
  final Color primaryText;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            style: AppTypography.dashboardSummaryHeading.copyWith(
              color: primaryText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(width: 4.w),
        Tooltip(
          message: infoTooltip,
          child: Icon(
            Icons.info_outline,
            size: 18.r,
            color: primaryText,
            semanticLabel: '$title info',
          ),
        ),
      ],
    );
  }
}

class _AudienceTrendSection extends StatefulWidget {
  const _AudienceTrendSection({
    required this.points,
    required this.period,
    required this.lineColor,
    required this.axisColor,
    required this.primaryText,
  });

  final List<ReelViewPoint>? points;
  final DashboardSummaryPeriod period;
  final Color lineColor;
  final Color axisColor;
  final Color primaryText;

  @override
  State<_AudienceTrendSection> createState() => _AudienceTrendSectionState();
}

class _AudienceTrendSectionState extends State<_AudienceTrendSection> {
  ReelViewPoint? _selected;

  @override
  void didUpdateWidget(covariant _AudienceTrendSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points != widget.points ||
        oldWidget.period != widget.period) {
      _selected = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final raw = widget.points;
    if (raw == null || raw.isEmpty) {
      return Padding(
        key: const ValueKey('dashboard-audience-trend-empty'),
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Text(
          'No audience trend data available',
          style: AppTypography.dashboardMetricComparison.copyWith(
            color: widget.axisColor,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    final points = [...raw]..sort((a, b) => a.date.compareTo(b.date));
    final minVal = points.map((p) => p.views).reduce(math.min);
    final maxVal = points.map((p) => p.views).reduce(math.max);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final labelStyle = AppTypography.chartAxisLabel.copyWith(
          color: widget.axisColor,
        );
        final textScaler = MediaQuery.textScalerOf(context);
        final direction = Directionality.of(context);
        final painter = TextPainter(
          textDirection: direction,
          textScaler: textScaler,
          maxLines: 1,
        );
        String fmtY(int v) => formatReelMetric(v);
        painter.text = TextSpan(text: fmtY(maxVal), style: labelStyle);
        painter.layout();
        final yWidth = painter.width.ceilToDouble();
        final yHeight = painter.height.ceilToDouble();

        painter.text = TextSpan(
          text: _formatDayMonth(points.first.date),
          style: labelStyle,
        );
        painter.layout();
        final xHeight = painter.height.ceilToDouble();
        painter.dispose();

        final leftPad = yWidth + 10;
        const topPad = 14.0;
        final chartHeight = 152.0;
        final plot = Rect.fromLTWH(
          leftPad,
          topPad,
          math.max(20.0, width - leftPad - 6),
          chartHeight - topPad - xHeight - 10,
        );

        final startMs = points.first.date.millisecondsSinceEpoch;
        final spanMs = math.max(
          1,
          points.last.date.millisecondsSinceEpoch - startMs,
        );
        final yRange = math.max(1, maxVal - minVal);

        Offset toOffset(ReelViewPoint p) {
          final dx =
              plot.left +
              plot.width * (p.date.millisecondsSinceEpoch - startMs) / spanMs;
          final normY = maxVal == minVal ? 0.5 : (p.views - minVal) / yRange;
          final dy = plot.bottom - plot.height * normY;
          return Offset(dx, dy);
        }

        void selectAt(double localX) {
          var best = points.first;
          var bestDist = (toOffset(best).dx - localX).abs();
          for (final p in points.skip(1)) {
            final d = (toOffset(p).dx - localX).abs();
            if (d < bestDist) {
              best = p;
              bestDist = d;
            }
          }
          if (_selected != best) {
            setState(() => _selected = best);
          }
        }

        final selected = _selected;
        final selectedOffset = selected == null ? null : toOffset(selected);

        return SizedBox(
          key: const ValueKey('dashboard-audience-trend-chart'),
          width: width,
          height: chartHeight,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => selectAt(d.localPosition.dx),
            onHorizontalDragStart: (d) => selectAt(d.localPosition.dx),
            onHorizontalDragUpdate: (d) => selectAt(d.localPosition.dx),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: Size(width, chartHeight),
                  painter: _AudienceTrendPainter(
                    points: points,
                    plot: plot,
                    toOffset: toOffset,
                    minLabel: fmtY(minVal),
                    maxLabel: fmtY(maxVal),
                    startLabel: _formatDayMonth(points.first.date),
                    midLabel: points.length >= 3
                        ? _formatDayMonth(points[points.length ~/ 2].date)
                        : null,
                    endLabel: _formatDayMonth(points.last.date),
                    labelStyle: labelStyle,
                    textDirection: direction,
                    textScaler: textScaler,
                    yHeight: yHeight,
                    lineColor: widget.lineColor,
                    selectedOffset: selectedOffset,
                  ),
                ),
                if (selected != null && selectedOffset != null)
                  Positioned(
                    left: (selectedOffset.dx - 44).clamp(
                      0.0,
                      math.max(0.0, width - 88),
                    ),
                    top: math.max(0.0, selectedOffset.dy - 46),
                    child: DecoratedBox(
                      key: const ValueKey('dashboard-audience-trend-tooltip'),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: const [
                          BoxShadow(
                            color: AppTypography.reelChartTooltipShadowColor,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatReelMetric(selected.views),
                              style: AppTypography.profileDisplayName.copyWith(
                                color: widget.primaryText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _formatDayMonth(selected.date),
                              style: AppTypography.chartAxisLabel.copyWith(
                                color: widget.axisColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AudienceTrendPainter extends CustomPainter {
  _AudienceTrendPainter({
    required this.points,
    required this.plot,
    required this.toOffset,
    required this.minLabel,
    required this.maxLabel,
    required this.startLabel,
    required this.midLabel,
    required this.endLabel,
    required this.labelStyle,
    required this.textDirection,
    required this.textScaler,
    required this.yHeight,
    required this.lineColor,
    required this.selectedOffset,
  });

  final List<ReelViewPoint> points;
  final Rect plot;
  final Offset Function(ReelViewPoint) toOffset;
  final String minLabel;
  final String maxLabel;
  final String startLabel;
  final String? midLabel;
  final String endLabel;
  final TextStyle labelStyle;
  final TextDirection textDirection;
  final TextScaler textScaler;
  final double yHeight;
  final Color lineColor;
  final Offset? selectedOffset;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppTypography.reelChartGridlineColor
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(plot.left, plot.top),
      Offset(plot.right, plot.top),
      gridPaint,
    );
    canvas.drawLine(
      Offset(plot.left, plot.bottom),
      Offset(plot.right, plot.bottom),
      gridPaint,
    );

    void drawLabel(
      String text,
      Offset offset, {
      TextAlign align = TextAlign.left,
    }) {
      final tp = TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: textDirection,
        textScaler: textScaler,
        textAlign: align,
        maxLines: 1,
      )..layout();
      tp.paint(canvas, offset);
      tp.dispose();
    }

    drawLabel(maxLabel, Offset(0, plot.top - yHeight / 2));
    if (minLabel != maxLabel) {
      drawLabel(minLabel, Offset(0, plot.bottom - yHeight / 2));
    }

    final xY = plot.bottom + 8;
    drawLabel(startLabel, Offset(plot.left, xY));
    if (midLabel != null && plot.width > 180) {
      final midTp = TextPainter(
        text: TextSpan(text: midLabel!, style: labelStyle),
        textDirection: textDirection,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      midTp.paint(canvas, Offset(plot.center.dx - midTp.width / 2, xY));
      midTp.dispose();
    }
    final endTp = TextPainter(
      text: TextSpan(text: endLabel, style: labelStyle),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    endTp.paint(canvas, Offset(plot.right - endTp.width, xY));
    endTp.dispose();

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (points.length == 1) {
      final pt = toOffset(points.first);
      canvas.drawLine(
        Offset(plot.left, pt.dy),
        Offset(plot.right, pt.dy),
        linePaint,
      );
    } else {
      final path = Path()
        ..moveTo(toOffset(points.first).dx, toOffset(points.first).dy);
      for (final p in points.skip(1)) {
        final o = toOffset(p);
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(path, linePaint);
    }

    if (selectedOffset != null) {
      final guidePaint = Paint()
        ..color = AppTypography.reelChartGuideColor
        ..strokeWidth = 1.2;
      for (var y = plot.top; y < plot.bottom; y += 6) {
        canvas.drawLine(
          Offset(selectedOffset!.dx, y),
          Offset(selectedOffset!.dx, math.min(plot.bottom, y + 3)),
          guidePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AudienceTrendPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.selectedOffset != selectedOffset ||
      oldDelegate.lineColor != lineColor;
}

class _GenderSection extends StatelessWidget {
  const _GenderSection({
    required this.demographics,
    required this.primaryText,
    required this.secondaryText,
    required this.trackColor,
    required this.womenColor,
    required this.menColor,
  });

  final List<ReelAudienceDemographic> demographics;
  final Color primaryText;
  final Color secondaryText;
  final Color trackColor;
  final Color womenColor;
  final Color menColor;

  @override
  Widget build(BuildContext context) {
    final women = _findPercent(demographics, 'women');
    final men = _findPercent(demographics, 'men');

    return Column(
      key: const ValueKey('dashboard-audience-gender-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(
          title: 'Gender',
          infoTooltip: 'Estimated gender distribution of your audience.',
          primaryText: primaryText,
        ),
        SizedBox(height: 12.h),
        if (women == null && men == null)
          Text(
            'No gender data available',
            style: AppTypography.dashboardMetricComparison.copyWith(
              color: secondaryText,
            ),
          )
        else ...[
          _SingleBarRow(
            key: const ValueKey('dashboard-audience-gender-women'),
            label: 'Women',
            percentage: women ?? 0,
            barColor: womenColor,
            trackColor: trackColor,
            primaryText: primaryText,
          ),
          SizedBox(height: 14.h),
          _SingleBarRow(
            key: const ValueKey('dashboard-audience-gender-men'),
            label: 'Men',
            percentage: men ?? 0,
            barColor: menColor,
            trackColor: trackColor,
            primaryText: primaryText,
          ),
        ],
      ],
    );
  }
}

class _AgeRangeSection extends StatelessWidget {
  const _AgeRangeSection({
    required this.ageGroups,
    required this.ageDemographics,
    required this.genderDemographics,
    required this.ageGenderSplits,
    required this.primaryText,
    required this.secondaryText,
    required this.trackColor,
    required this.womenColor,
    required this.menColor,
  });

  final List<String> ageGroups;
  final List<ReelAudienceDemographic> ageDemographics;
  final List<ReelAudienceDemographic> genderDemographics;
  final Map<String, ({double women, double men})> ageGenderSplits;
  final Color primaryText;
  final Color secondaryText;
  final Color trackColor;
  final Color womenColor;
  final Color menColor;

  @override
  Widget build(BuildContext context) {
    final hasAnyAge = ageDemographics.isNotEmpty || ageGenderSplits.isNotEmpty;
    final overallWomen = _findPercent(genderDemographics, 'women') ?? 0;
    final overallMen = _findPercent(genderDemographics, 'men') ?? 0;
    final overallSum = overallWomen + overallMen;
    final defaultWomenShare = overallSum > 0 ? overallWomen / overallSum : 0.5;

    return Column(
      key: const ValueKey('dashboard-audience-age-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(
          title: 'Age range',
          infoTooltip: 'Age distribution split by Women and Men.',
          primaryText: primaryText,
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 16.w,
          runSpacing: 6.h,
          children: [
            _LegendDot(
              label: 'Women',
              color: womenColor,
              textColor: secondaryText,
            ),
            _LegendDot(label: 'Men', color: menColor, textColor: secondaryText),
          ],
        ),
        SizedBox(height: 12.h),
        if (!hasAnyAge)
          Text(
            'No age range data available',
            style: AppTypography.dashboardMetricComparison.copyWith(
              color: secondaryText,
            ),
          )
        else
          for (final (index, group) in ageGroups.indexed) ...[
            if (index > 0) SizedBox(height: 12.h),
            _buildAgeRow(group, defaultWomenShare),
          ],
      ],
    );
  }

  Widget _buildAgeRow(String group, double defaultWomenShare) {
    final normalizedKey = group.replaceAll('–', '-');
    final explicitSplit =
        ageGenderSplits[group] ?? ageGenderSplits[normalizedKey];
    final combined = explicitSplit != null
        ? explicitSplit.women + explicitSplit.men
        : _findPercent(ageDemographics, normalizedKey) ?? 0;
    final womenPct = explicitSplit != null
        ? explicitSplit.women
        : combined * defaultWomenShare;
    final menPct = explicitSplit != null
        ? explicitSplit.men
        : combined - womenPct;

    return _StackedAgeRow(
      key: ValueKey('dashboard-audience-age-$normalizedKey'),
      label: group,
      womenPercent: womenPct,
      menPercent: menPct,
      combinedPercent: combined,
      womenColor: womenColor,
      menColor: menColor,
      trackColor: trackColor,
      primaryText: primaryText,
    );
  }
}

class _TopLocationsSection extends StatelessWidget {
  const _TopLocationsSection({
    required this.selectedTab,
    required this.onTabChanged,
    required this.countries,
    required this.cities,
    required this.primaryText,
    required this.secondaryText,
    required this.trackColor,
    required this.barColor,
    required this.selectedFilterBg,
  });

  final DashboardLocationTab selectedTab;
  final ValueChanged<DashboardLocationTab> onTabChanged;
  final List<ReelAudienceDemographic> countries;
  final List<ReelAudienceDemographic> cities;
  final Color primaryText;
  final Color secondaryText;
  final Color trackColor;
  final Color barColor;
  final Color selectedFilterBg;

  @override
  Widget build(BuildContext context) {
    final activeList = [
      ...(selectedTab == DashboardLocationTab.countries ? countries : cities),
    ]..sort((a, b) => b.percentage.compareTo(a.percentage));

    return Column(
      key: const ValueKey('dashboard-audience-locations-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(
          title: 'Top locations',
          infoTooltip:
              'Top countries and cities where your audience is located.',
          primaryText: primaryText,
        ),
        SizedBox(height: 10.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            _LocationFilterChip(
              key: const ValueKey('dashboard-audience-filter-countries'),
              label: 'Countries',
              selected: selectedTab == DashboardLocationTab.countries,
              selectedBg: selectedFilterBg,
              textColor: primaryText,
              borderColor: trackColor,
              onTap: () => onTabChanged(DashboardLocationTab.countries),
            ),
            _LocationFilterChip(
              key: const ValueKey('dashboard-audience-filter-cities'),
              label: 'Cities',
              selected: selectedTab == DashboardLocationTab.cities,
              selectedBg: selectedFilterBg,
              textColor: primaryText,
              borderColor: trackColor,
              onTap: () => onTabChanged(DashboardLocationTab.cities),
            ),
          ],
        ),
        SizedBox(height: 14.h),
        if (activeList.isEmpty)
          Text(
            'No location data available',
            style: AppTypography.dashboardMetricComparison.copyWith(
              color: secondaryText,
            ),
          )
        else
          for (final (index, item) in activeList.indexed) ...[
            if (index > 0) SizedBox(height: 14.h),
            _SingleBarRow(
              key: ValueKey('dashboard-audience-location-${item.label}'),
              label: item.label,
              percentage: item.percentage,
              barColor: barColor,
              trackColor: trackColor,
              primaryText: primaryText,
            ),
          ],
      ],
    );
  }
}

class _LocationFilterChip extends StatelessWidget {
  const _LocationFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.selectedBg,
    required this.textColor,
    required this.borderColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color selectedBg;
  final Color textColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? selectedBg : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18.r),
        side: BorderSide(color: selected ? Colors.transparent : borderColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40, minWidth: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8),
            child: Text(
              label,
              style: AppTypography.profileAction.copyWith(
                color: textColor,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7.r,
          height: 7.r,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 6.w),
        Text(
          label,
          style: AppTypography.dashboardMetricComparison.copyWith(
            color: textColor,
          ),
        ),
      ],
    );
  }
}

class _SingleBarRow extends StatelessWidget {
  const _SingleBarRow({
    super.key,
    required this.label,
    required this.percentage,
    required this.barColor,
    required this.trackColor,
    required this.primaryText,
  });

  final String label;
  final double percentage;
  final Color barColor;
  final Color trackColor;
  final Color primaryText;

  @override
  Widget build(BuildContext context) {
    final clamped = percentage.clamp(0.0, 100.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: AppTypography.dashboardMetricLabel.copyWith(
            color: primaryText,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 6.h),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: SizedBox(
                  height: 7.h,
                  child: ColoredBox(
                    color: trackColor,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (clamped <= 0) return const SizedBox.shrink();
                        final w = math
                            .max(3.0, constraints.maxWidth * clamped / 100.0)
                            .clamp(0.0, constraints.maxWidth)
                            .toDouble();
                        return Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: SizedBox(
                            width: w,
                            height: constraints.maxHeight,
                            child: ColoredBox(color: barColor),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              '${clamped.toStringAsFixed(1)}%',
              style: AppTypography.dashboardMetricLabel.copyWith(
                color: primaryText,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.end,
            ),
          ],
        ),
      ],
    );
  }
}

class _StackedAgeRow extends StatelessWidget {
  const _StackedAgeRow({
    super.key,
    required this.label,
    required this.womenPercent,
    required this.menPercent,
    required this.combinedPercent,
    required this.womenColor,
    required this.menColor,
    required this.trackColor,
    required this.primaryText,
  });

  final String label;
  final double womenPercent;
  final double menPercent;
  final double combinedPercent;
  final Color womenColor;
  final Color menColor;
  final Color trackColor;
  final Color primaryText;

  @override
  Widget build(BuildContext context) {
    final total = combinedPercent.clamp(0.0, 100.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: AppTypography.dashboardMetricLabel.copyWith(
            color: primaryText,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 6.h),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: SizedBox(
                  height: 7.h,
                  child: ColoredBox(
                    color: trackColor,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (total <= 0) return const SizedBox.shrink();
                        final maxW = constraints.maxWidth;
                        final wWidth = womenPercent <= 0
                            ? 0.0
                            : math
                                  .max(2.0, maxW * womenPercent / 100.0)
                                  .clamp(0.0, maxW)
                                  .toDouble();
                        final mWidth = menPercent <= 0
                            ? 0.0
                            : math
                                  .max(2.0, maxW * menPercent / 100.0)
                                  .clamp(0.0, maxW - wWidth)
                                  .toDouble();
                        return Row(
                          children: [
                            if (wWidth > 0)
                              SizedBox(
                                width: wWidth,
                                height: constraints.maxHeight,
                                child: ColoredBox(color: womenColor),
                              ),
                            if (mWidth > 0)
                              SizedBox(
                                width: mWidth,
                                height: constraints.maxHeight,
                                child: ColoredBox(color: menColor),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              '${total.toStringAsFixed(1)}%',
              style: AppTypography.dashboardMetricLabel.copyWith(
                color: primaryText,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.end,
            ),
          ],
        ),
      ],
    );
  }
}

double? _findPercent(List<ReelAudienceDemographic> items, String key) {
  final target = key.toLowerCase().replaceAll('–', '-');
  for (final item in items) {
    final normalized = item.label.toLowerCase().replaceAll('–', '-');
    if (normalized == target) return item.percentage;
  }
  return null;
}

const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _formatDayMonth(DateTime date) =>
    '${date.day} ${_monthNames[date.month - 1]}';
