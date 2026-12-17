import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Models/reel.dart';
import '../../../Res/app_typography.dart';
import '../reel_viewer_screen.dart';
import 'reel_insights_section_heading.dart';
import 'reel_poster_image.dart';

class ReelLikeTimingSection extends StatelessWidget {
  const ReelLikeTimingSection({super.key, required this.reel});

  final Reel reel;

  @override
  Widget build(BuildContext context) {
    final series = reel.insights.likeTimingSeries;
    final durationSeconds = reel.durationSeconds;
    final hasData =
        series != null &&
        series.points.isNotEmpty &&
        durationSeconds != null &&
        durationSeconds > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReelInsightsSectionHeading('When people liked your reel'),
        SizedBox(height: 16.w),
        Center(
          child: Semantics(
            button: true,
            label: 'Play reel preview',
            child: SizedBox(
              key: const ValueKey('reel-like-timing-preview'),
              width: 100.w,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Material(
                  color: const Color(0xFFF2F3F6),
                  borderRadius: BorderRadius.circular(8.r),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => ReelViewerScreen(reel: reel),
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ReelPosterImage(
                          thumbnailUrl: reel.thumbnailUrl,
                          imageKey: ValueKey(
                            'reel-like-timing-preview-image-${reel.id}',
                          ),
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                          waitForFirstFrame: true,
                          placeholder: const ColoredBox(
                            color: Color(0xFFF2F3F6),
                          ),
                        ),
                        const ColoredBox(color: Color(0x26000000)),
                        const Center(
                          child: Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 16.w),
        if (hasData) ...[
          if (series.seriesType case final type?) ...[
            Text(
              switch (type) {
                ReelLikeTimingSeriesType.share =>
                  'Share of likes at each timestamp',
                ReelLikeTimingSeriesType.cumulative => 'Cumulative % of likes',
              },
              key: const ValueKey('like-timing-series-type-label'),
              style: AppTypography.reelSummaryLabel,
            ),
            SizedBox(height: 8.w),
          ],
          ReelLikeTimingChart(
            key: ValueKey(('reel-like-timing-chart', reel.id)),
            points: series.points,
            durationSeconds: durationSeconds,
            seriesType: series.seriesType,
          ),
        ] else
          Text(
            'Like timing data is not available for this reel.',
            style: AppTypography.reelSummaryLabel,
          ),
      ],
    );
  }
}

class ReelLikeTimingChart extends StatefulWidget {
  const ReelLikeTimingChart({
    super.key,
    required this.points,
    required this.durationSeconds,
    this.seriesType,
  });

  static const accentColor = AppTypography.reelChartAccentColor;
  static const gridlineColor = AppTypography.reelChartGridlineColor;

  final List<ReelLikeTimingPoint> points;
  final int durationSeconds;
  final ReelLikeTimingSeriesType? seriesType;

  @override
  State<ReelLikeTimingChart> createState() => _ReelLikeTimingChartState();
}

class _ReelLikeTimingChartState extends State<ReelLikeTimingChart> {
  ReelLikeTimingPoint? _highlight;

  @override
  void didUpdateWidget(covariant ReelLikeTimingChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points != widget.points ||
        oldWidget.durationSeconds != widget.durationSeconds ||
        oldWidget.seriesType != widget.seriesType) {
      _highlight = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final points =
        widget.points
            .where(
              (point) =>
                  point.elapsedSeconds.isFinite &&
                  point.elapsedSeconds >= 0 &&
                  point.elapsedSeconds <= widget.durationSeconds &&
                  point.percentage.isFinite &&
                  point.percentage >= 0,
            )
            .toList()
          ..sort(
            (first, second) =>
                first.elapsedSeconds.compareTo(second.elapsedSeconds),
          );
    if (points.isEmpty) {
      return Text(
        'Like timing data is not available for this reel.',
        style: AppTypography.reelSummaryLabel,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = _LikeTimingChartLayout(
          context,
          width: constraints.maxWidth,
          durationSeconds: widget.durationSeconds,
          points: points,
        );
        final highlighted = _highlight;

        void selectAt(double plotX) {
          final elapsed = (plotX / layout.plot.width * widget.durationSeconds)
              .clamp(0, widget.durationSeconds)
              .toDouble();
          final nearest = points.reduce((best, candidate) {
            return (candidate.elapsedSeconds - elapsed).abs() <
                    (best.elapsedSeconds - elapsed).abs()
                ? candidate
                : best;
          });
          if (_highlight != nearest) setState(() => _highlight = nearest);
        }

        final valueText = highlighted == null
            ? null
            : switch (widget.seriesType) {
                ReelLikeTimingSeriesType.share =>
                  '${_formatPercentage(highlighted.percentage)} of likes',
                ReelLikeTimingSeriesType.cumulative =>
                  '${_formatPercentage(highlighted.percentage)} cumulative',
                null => _formatPercentage(highlighted.percentage),
              };
        final timeText = highlighted == null
            ? null
            : _formatElapsed(highlighted.elapsedSeconds);
        final valueStyle = AppTypography.profileDisplayName.copyWith(
          fontSize: 14,
          color: const Color(0xFF171717),
        );
        final timeStyle = AppTypography.chartAxisLabel;
        var tooltipWidth = 0.0;
        var tooltipLeft = 0.0;
        var tooltipTop = 0.0;
        if (valueText != null && timeText != null) {
          final maxContent = math.max(0.0, layout.plot.width - 24);
          final valuePainter = TextPainter(
            text: TextSpan(text: valueText, style: valueStyle),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: maxContent);
          final timePainter = TextPainter(
            text: TextSpan(text: timeText, style: timeStyle),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: maxContent);
          final contentWidth = math.max(valuePainter.width, timePainter.width);
          final contentHeight = valuePainter.height + timePainter.height;
          tooltipWidth = math.min(layout.plot.width, contentWidth + 24);
          tooltipLeft =
              (layout.x(highlighted!.elapsedSeconds) - tooltipWidth / 2)
                  .clamp(layout.plot.left, layout.plot.right - tooltipWidth)
                  .toDouble();
          tooltipTop = math.max(
            0,
            layout.y(highlighted.percentage) - contentHeight - 20,
          );
          valuePainter.dispose();
          timePainter.dispose();
        }

        return SizedBox(
          key: const ValueKey('reel-like-timing-chart'),
          width: layout.width,
          height: _LikeTimingChartLayout.height,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _LikeTimingPainter(layout, points, highlighted),
                ),
              ),
              Positioned.fromRect(
                rect: layout.plot,
                child: Semantics(
                  container: true,
                  label: 'Like timing chart',
                  child: GestureDetector(
                    key: const ValueKey('reel-like-timing-plot'),
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) => selectAt(details.localPosition.dx),
                    onHorizontalDragStart: (details) =>
                        selectAt(details.localPosition.dx),
                    onHorizontalDragUpdate: (details) =>
                        selectAt(details.localPosition.dx),
                    onLongPressStart: (details) =>
                        selectAt(details.localPosition.dx),
                    onLongPressMoveUpdate: (details) =>
                        selectAt(details.localPosition.dx),
                  ),
                ),
              ),
              if (valueText != null && timeText != null)
                Positioned(
                  key: const ValueKey('reel-like-timing-tooltip'),
                  left: tooltipLeft,
                  top: tooltipTop,
                  width: tooltipWidth,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppTypography.reelChartSurfaceColor,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [
                          BoxShadow(
                            color: AppTypography.reelChartTooltipShadowColor,
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Semantics(
                          liveRegion: true,
                          label: '$valueText at $timeText',
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                valueText,
                                textAlign: TextAlign.center,
                                style: valueStyle,
                              ),
                              Text(
                                timeText,
                                textAlign: TextAlign.center,
                                style: timeStyle,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _LikeTimingChartLayout {
  _LikeTimingChartLayout(
    BuildContext context, {
    required this.width,
    required this.durationSeconds,
    required List<ReelLikeTimingPoint> points,
  }) : textDirection = Directionality.of(context),
       textScaler = MediaQuery.textScalerOf(context),
       labelStyle = AppTypography.chartAxisLabel.copyWith(
         fontWeight: MediaQuery.boldTextOf(context) ? FontWeight.bold : null,
       ) {
    final maximum = points.map((point) => point.percentage).reduce(math.max);
    final interval = _tickInterval(maximum);
    topValue = maximum == 0 ? 1 : (maximum / interval).ceil() * interval;
    final rawTicks = [
      for (
        var value = 0.0;
        value <= topValue + interval * 0.001;
        value += interval
      )
        value,
    ];
    final labelHeight = measure('100%').height;
    final plotTop = labelHeight / 2 + 5;
    final plotBottom = height - labelHeight - 15;
    final availableHeight = math.max(1.0, plotBottom - plotTop);
    if (rawTicks.length > 2 &&
        rawTicks.length * (labelHeight + 8) > availableHeight) {
      ticks = [rawTicks.first, rawTicks.last];
    } else {
      ticks = rawTicks;
    }
    final widestLabel = ticks
        .map((value) => measure(_formatPercentage(value)).width)
        .reduce(math.max);
    plot = Rect.fromLTRB(widestLabel + 9, plotTop, width - 4, plotBottom);
  }

  static const height = 190.0;

  final double width;
  final int durationSeconds;
  final TextDirection textDirection;
  final TextScaler textScaler;
  final TextStyle labelStyle;
  late final double topValue;
  late final List<double> ticks;
  late final Rect plot;

  double x(double seconds) =>
      plot.left + plot.width * seconds / durationSeconds;

  double y(double percentage) =>
      plot.bottom - plot.height * percentage / topValue;

  TextPainter measure(String text) => TextPainter(
    text: TextSpan(text: text, style: labelStyle),
    textDirection: textDirection,
    textScaler: textScaler,
    maxLines: 1,
  )..layout();
}

class _LikeTimingPainter extends CustomPainter {
  const _LikeTimingPainter(this.layout, this.points, this.highlighted);

  final _LikeTimingChartLayout layout;
  final List<ReelLikeTimingPoint> points;
  final ReelLikeTimingPoint? highlighted;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      layout.plot,
      Paint()..color = AppTypography.reelChartSurfaceColor,
    );
    final grid = Paint()
      ..color = ReelLikeTimingChart.gridlineColor
      ..strokeWidth = 1;
    for (final percentage in layout.ticks) {
      final y = layout.y(percentage);
      canvas.drawLine(
        Offset(layout.plot.left, y),
        Offset(layout.plot.right, y),
        grid,
      );
      final label = layout.measure(_formatPercentage(percentage));
      label.paint(canvas, Offset(0, y - label.height / 2));
      label.dispose();
    }

    final start = layout.measure('0:00');
    start.paint(canvas, Offset(layout.plot.left, layout.plot.bottom + 6));
    start.dispose();
    final end = layout.measure(
      _formatElapsed(layout.durationSeconds.toDouble()),
    );
    end.paint(
      canvas,
      Offset(layout.plot.right - end.width, layout.plot.bottom + 6),
    );
    end.dispose();

    final line = Paint()
      ..color = ReelLikeTimingChart.accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(
        layout.x(points.first.elapsedSeconds),
        layout.y(points.first.percentage),
      );
    for (final point in points.skip(1)) {
      path.lineTo(layout.x(point.elapsedSeconds), layout.y(point.percentage));
    }
    canvas.drawPath(path, line);

    if (highlighted case final selected?) {
      final markerX = layout.x(selected.elapsedSeconds);
      final markerY = layout.y(selected.percentage);
      final marker = Paint()
        ..color = AppTypography.reelChartGuideColor
        ..strokeWidth = 1.5;
      for (var y = layout.plot.top; y < markerY; y += 7) {
        canvas.drawLine(
          Offset(markerX, y),
          Offset(markerX, math.min(y + 4, markerY)),
          marker,
        );
      }
      canvas.drawCircle(
        Offset(markerX, markerY),
        4,
        Paint()..color = ReelLikeTimingChart.accentColor,
      );
    }
  }

  @override
  bool shouldRepaint(_LikeTimingPainter oldDelegate) =>
      oldDelegate.layout.width != layout.width ||
      oldDelegate.layout.textScaler != layout.textScaler ||
      oldDelegate.layout.durationSeconds != layout.durationSeconds ||
      oldDelegate.points != points ||
      oldDelegate.highlighted != highlighted;
}

double _tickInterval(double maximum) {
  if (maximum <= 0) return 0.25;
  final raw = maximum / 4;
  final magnitude = math
      .pow(10, (math.log(raw) / math.ln10).floor())
      .toDouble();
  for (final factor in [1.0, 2.0, 2.5, 5.0, 10.0]) {
    final interval = factor * magnitude;
    if (raw <= interval) return interval;
  }
  return 10 * magnitude;
}

String _formatPercentage(double percentage) {
  final rounded = percentage.roundToDouble();
  return percentage == rounded
      ? '${rounded.toInt()}%'
      : '${percentage.toStringAsFixed(1)}%';
}

String _formatElapsed(double seconds) {
  final wholeSeconds = seconds.round();
  final minutes = wholeSeconds ~/ 60;
  final remainder = wholeSeconds % 60;
  return '$minutes:${remainder.toString().padLeft(2, '0')}';
}
