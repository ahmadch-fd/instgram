import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../Models/dashboard_summary.dart';
import '../../../Models/reel.dart';
import '../../../Res/app_typography.dart';
import '../../../Res/reel_formatters.dart';
import '../../Reels/reel_insights_screen.dart';
import '../../Reels/widgets/reel_asset_icon.dart';
import '../../Reels/widgets/reel_poster_image.dart';
import '../../../View_Model/provider/dashboard_summary_provider.dart';
import '../../../View_Model/provider/profile_provider.dart';

class DashboardContentReelList extends StatelessWidget {
  const DashboardContentReelList({super.key, required this.provider});

  final DashboardSummaryProvider provider;

  ProfileProvider? _watchProfileProvider(BuildContext context) {
    try {
      return context.watch<ProfileProvider>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sourceReels =
        _watchProfileProvider(context)?.activeProfile?.reels ?? const <Reel>[];
    final reels = _filteredAndSortedReels(sourceReels);
    if (reels.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Center(
          child: Text(
            'No reels match these filters.',
            style: AppTypography.profileStatLabel.copyWith(
              color: const Color(0xFF707782),
            ),
          ),
        ),
      );
    }

    final metricColumnWidth = _sharedMetricColumnWidth(
      context,
      reels,
      provider.contentPeriod.days,
      provider.selectedContentSort,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final reel in reels)
          DashboardContentReelRow(
            key: ValueKey('dashboard-content-reel-row-${reel.id}'),
            reel: reel,
            periodDays: provider.contentPeriod.days,
            sortOption: provider.selectedContentSort,
            metricColumnWidth: metricColumnWidth,
          ),
      ],
    );
  }

  List<Reel> _filteredAndSortedReels(List<Reel> sourceReels) {
    final selectedType = provider.selectedContentFilter.contentType;
    if (selectedType != null && selectedType != DashboardContentType.reels) {
      return const [];
    }

    final period = provider.contentPeriod;
    final summaryEnd = provider.repository.summaryFor(period)?.trendEnd;
    final latestPublishedAt = sourceReels
        .map((reel) => reel.publishedAt)
        .whereType<DateTime>()
        .fold<DateTime?>(null, (latest, date) {
          if (latest == null || date.isAfter(latest)) return date;
          return latest;
        });
    final rangeEnd = summaryEnd ?? latestPublishedAt ?? DateTime.now();
    final endDate = DateTime.utc(rangeEnd.year, rangeEnd.month, rangeEnd.day);
    final rangeStart = endDate.subtract(Duration(days: period.days - 1));

    final matches = <Reel>[
      for (final reel in sourceReels)
        if (reel.publishedAt case final publishedAt?)
          if (!_isBeforeDay(publishedAt, rangeStart) &&
              !_isAfterDay(publishedAt, endDate))
            reel,
    ];

    final indexed = <({int index, Reel reel})>[
      for (final (index, reel) in matches.indexed) (index: index, reel: reel),
    ];
    indexed.sort((first, second) {
      final comparison = switch (provider.selectedContentSort) {
        DashboardContentSortOption.latest => _compareDatesDescending(
          first.reel.publishedAt,
          second.reel.publishedAt,
        ),
        _ => _compareCountsDescending(
          _metricValue(first.reel, period.days, provider.selectedContentSort),
          _metricValue(second.reel, period.days, provider.selectedContentSort),
        ),
      };
      return comparison == 0 ? first.index.compareTo(second.index) : comparison;
    });
    return [for (final item in indexed) item.reel];
  }
}

bool _isBeforeDay(DateTime first, DateTime second) =>
    DateTime.utc(first.year, first.month, first.day).isBefore(second);

bool _isAfterDay(DateTime first, DateTime second) =>
    DateTime.utc(first.year, first.month, first.day).isAfter(second);

int _compareDatesDescending(DateTime? first, DateTime? second) {
  if (first == null) return second == null ? 0 : 1;
  if (second == null) return -1;
  return second.compareTo(first);
}

int _compareCountsDescending(int? first, int? second) {
  if (first == null) return second == null ? 0 : 1;
  if (second == null) return -1;
  return second.compareTo(first);
}

int? _metricValue(
  Reel reel,
  int periodDays,
  DashboardContentSortOption option,
) {
  final metrics = reel.metricsForPeriod(periodDays);
  return switch (option) {
    DashboardContentSortOption.latest ||
    DashboardContentSortOption.views => metrics?.views,
    DashboardContentSortOption.viewers => metrics?.viewers,
    DashboardContentSortOption.follows => metrics?.follows,
  };
}

double _sharedMetricColumnWidth(
  BuildContext context,
  List<Reel> reels,
  int periodDays,
  DashboardContentSortOption option,
) {
  final metricOption = option == DashboardContentSortOption.latest
      ? DashboardContentSortOption.views
      : option;
  final valueStyle = AppTypography.profileStatValue.copyWith(fontSize: 14);
  final labelStyle = AppTypography.profileNote.copyWith(fontSize: 11);
  var width = _measureTextWidth(context, metricOption.label, labelStyle);
  for (final reel in reels) {
    final value = _metricValue(reel, periodDays, metricOption);
    final text = value == null ? '—' : formatReelViews(value);
    width = math.max(width, _measureTextWidth(context, text, valueStyle));
  }
  return width.toDouble();
}

class DashboardContentReelRow extends StatelessWidget {
  const DashboardContentReelRow({
    super.key,
    required this.reel,
    required this.periodDays,
    required this.sortOption,
    required this.metricColumnWidth,
  });

  final Reel reel;
  final int periodDays;
  final DashboardContentSortOption sortOption;
  final double metricColumnWidth;

  static const _playBadgeAsset =
      'assets/images/reels_screen/White Rounded Rectangle with Black Play Triangle.png';

  @override
  Widget build(BuildContext context) {
    final title = reel.title ?? reel.caption ?? 'Untitled reel';
    final publishedDate = _formatPublishDate(reel.publishedAt);
    final metrics = reel.isDemo ? null : reel.metricsForPeriod(periodDays);
    final metricOption = sortOption == DashboardContentSortOption.latest
        ? DashboardContentSortOption.views
        : sortOption;
    final metricLabel = metricOption.label;
    final metricValue = reel.isDemo
        ? null
        : _metricValue(reel, periodDays, metricOption);
    final displayValue = metricValue == null
        ? '—'
        : formatReelViews(metricValue);
    final metricValueStyle = AppTypography.profileStatValue.copyWith(
      fontSize: 14,
    );
    final metricLabelStyle = AppTypography.profileNote.copyWith(fontSize: 11);
    final dateStyle = AppTypography.profileNote.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: const Color(0xFF707782),
    );
    final dateColumnWidth = publishedDate == null
        ? 0.0
        : _measureTextWidth(context, '12/31', dateStyle) + 4.w;

    final metric = _ReelMetricColumn(
      value: displayValue,
      label: metricLabel,
      valueStyle: metricValueStyle,
      labelStyle: metricLabelStyle,
    );
    final semanticsLabel = [
      title,
      if (publishedDate != null) 'published $publishedDate',
      'Likes ${formatReelMetric(metrics?.likes)}',
      'Comments ${formatReelMetric(metrics?.comments)}',
      'Shares ${formatReelMetric(metrics?.shares)}',
      '$metricLabel ${formatReelMetric(metricValue)}',
    ].join(', ');

    return LayoutBuilder(
      builder: (context, constraints) {
        final thumbnailWidth = math.max(52.0, 52.w);
        final spacing = 8.w;
        final minimumTitleWidth =
            88.w * math.max(1, MediaQuery.textScalerOf(context).scale(1));
        final detailsWidthWithDate =
            constraints.maxWidth -
            thumbnailWidth -
            spacing * 3 -
            dateColumnWidth -
            metricColumnWidth;
        final showDateInColumn =
            publishedDate != null && detailsWidthWithDate >= minimumTitleWidth;
        final detailsWidthWithoutDate =
            constraints.maxWidth -
            thumbnailWidth -
            spacing * 2 -
            metricColumnWidth;
        final showMetricBesideDetails =
            detailsWidthWithoutDate >= minimumTitleWidth;
        final details = _ReelDetails(
          title: title,
          publishedDate: publishedDate,
          dateStyle: dateStyle,
          dateKey: ValueKey('dashboard-content-reel-date-${reel.id}'),
          dateBelowTitle: !showDateInColumn,
          metrics: metrics,
        );

        return Semantics(
          button: true,
          label: semanticsLabel,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: ValueKey('dashboard-content-reel-tap-${reel.id}'),
              borderRadius: BorderRadius.circular(8.r),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => ReelInsightsScreen(
                    reel: reel,
                    reelId: reel.id,
                    entryMode: ReelInsightsEntryMode.dashboard,
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _ReelThumbnail(
                      reel: reel,
                      width: thumbnailWidth,
                      height: math.max(70.0, 70.h),
                      badgeAsset: _playBadgeAsset,
                    ),
                    SizedBox(width: spacing),
                    if (showMetricBesideDetails) ...[
                      Expanded(child: details),
                      if (showDateInColumn) ...[
                        SizedBox(width: spacing),
                        SizedBox(
                          key: ValueKey(
                            'dashboard-content-reel-date-column-${reel.id}',
                          ),
                          width: dateColumnWidth,
                          child: Center(
                            child: Text(
                              publishedDate,
                              key: ValueKey(
                                'dashboard-content-reel-date-${reel.id}',
                              ),
                              style: dateStyle,
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ],
                      SizedBox(width: spacing),
                      SizedBox(
                        width: metricColumnWidth,
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: metric,
                        ),
                      ),
                    ] else
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            details,
                            SizedBox(height: 8.h),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: metric,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ReelThumbnail extends StatelessWidget {
  const _ReelThumbnail({
    required this.reel,
    required this.width,
    required this.height,
    required this.badgeAsset,
  });

  final Reel reel;
  final double width;
  final double height;
  final String badgeAsset;

  @override
  Widget build(BuildContext context) {
    const badgeWidth = 14.0;
    const badgeHeight = badgeWidth * 1402 / 1122;
    return SizedBox(
      key: ValueKey('dashboard-content-reel-thumbnail-${reel.id}'),
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ReelPosterImage(
              thumbnailUrl: reel.thumbnailUrl,
              fit: BoxFit.cover,
              placeholder: const ColoredBox(
                color: Color(0xFFF0F1F3),
                child: Center(
                  child: Icon(Icons.movie_outlined, color: Color(0xFF8A8D94)),
                ),
              ),
            ),
            PositionedDirectional(
              end: 4,
              bottom: 4,
              child: Image.asset(
                badgeAsset,
                width: badgeWidth,
                height: badgeHeight,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReelDetails extends StatelessWidget {
  const _ReelDetails({
    required this.title,
    required this.publishedDate,
    required this.dateStyle,
    required this.dateKey,
    required this.dateBelowTitle,
    required this.metrics,
  });

  final String title;
  final String? publishedDate;
  final TextStyle dateStyle;
  final Key dateKey;
  final bool dateBelowTitle;
  final ReelPeriodMetrics? metrics;

  @override
  Widget build(BuildContext context) {
    final titleStyle = AppTypography.profileDisplayName.copyWith(
      fontSize: 13.5,
    );
    final engagementStyle = AppTypography.profileNote.copyWith(fontSize: 12);
    final engagementIconColor = const Color(0xFF707782);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: titleStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (publishedDate != null && dateBelowTitle) ...[
          SizedBox(height: 2.h),
          Text(
            publishedDate!,
            key: dateKey,
            style: dateStyle,
            maxLines: 1,
            softWrap: false,
          ),
        ],
        SizedBox(height: 6.h),
        Wrap(
          spacing: 10.w,
          runSpacing: 4.h,
          children: [
            _ReelEngagementCount(
              icon: ReelIcon.heart,
              value: metrics?.likes,
              style: engagementStyle,
              iconColor: engagementIconColor,
            ),
            _ReelEngagementCount(
              icon: ReelIcon.comment,
              value: metrics?.comments,
              style: engagementStyle,
              iconColor: engagementIconColor,
            ),
            _ReelEngagementCount(
              icon: ReelIcon.send,
              value: metrics?.shares,
              style: engagementStyle,
              iconColor: engagementIconColor,
            ),
          ],
        ),
      ],
    );
  }
}

class _ReelEngagementCount extends StatelessWidget {
  const _ReelEngagementCount({
    required this.icon,
    required this.value,
    required this.style,
    required this.iconColor,
  });

  final ReelIcon icon;
  final int? value;
  final TextStyle style;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final iconScale = 0.5 + 2 / icon.width.r;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ReelAssetIcon(icon, scale: iconScale, color: iconColor),
        SizedBox(width: 4.w),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value == null ? '—' : formatCompactCount(value!),
              style: style,
              maxLines: 1,
              softWrap: false,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReelMetricColumn extends StatelessWidget {
  const _ReelMetricColumn({
    required this.value,
    required this.label,
    required this.valueStyle,
    required this.labelStyle,
  });

  final String value;
  final String label;
  final TextStyle valueStyle;
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: valueStyle, textAlign: TextAlign.end),
        Text(label, style: labelStyle, textAlign: TextAlign.end),
      ],
    );
  }
}

double _measureTextWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

String? _formatPublishDate(DateTime? date) {
  if (date == null) return null;
  return '${date.month}/${date.day}';
}
