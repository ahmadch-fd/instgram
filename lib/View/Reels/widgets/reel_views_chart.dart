import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../Models/reel_view_history.dart';
import '../../../Res/app_typography.dart';
import '../../../Res/reel_formatters.dart';

class ReelViewsChart extends StatefulWidget {
  const ReelViewsChart({
    super.key,
    required this.points,
    required this.start,
    required this.end,
    this.semanticsLabel = 'Cumulative views chart',
    this.metricLabel = 'views',
    this.compact = false,
    this.allowHorizontalDrag = true,
    this.strokeWidth = 3,
    this.maxDateIntervals = 3,
  });

  final List<ReelViewPoint> points;
  final DateTime start;
  final DateTime end;
  final String semanticsLabel;
  final String metricLabel;
  final bool compact;
  final bool allowHorizontalDrag;
  final double strokeWidth;
  final int maxDateIntervals;

  static double heightForWidth(
    BuildContext context, {
    required double width,
    required List<ReelViewPoint> points,
    required DateTime start,
    required DateTime end,
    bool compact = false,
  }) {
    final maximum = points.map((point) => point.views).reduce(math.max);
    return _ChartLayout(
      context,
      width: width,
      start: start,
      end: end,
      maximum: maximum,
      compact: compact,
    ).height;
  }

  @override
  State<ReelViewsChart> createState() => _ReelViewsChartState();
}

class _ReelViewsChartState extends State<ReelViewsChart> {
  ReelViewPoint? _highlight;

  @override
  void didUpdateWidget(covariant ReelViewsChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points != widget.points ||
        oldWidget.start != widget.start ||
        oldWidget.end != widget.end ||
        oldWidget.metricLabel != widget.metricLabel) {
      _highlight = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final points = [...widget.points]
          ..sort((first, second) => first.date.compareTo(second.date));
        final layout = _ChartLayout(
          context,
          width: constraints.maxWidth,
          start: widget.start,
          end: widget.end,
          maximum: points.map((point) => point.views).reduce(math.max),
          compact: widget.compact,
          maxDateIntervals: widget.maxDateIntervals,
        );
        final highlighted = _highlight;
        void selectAt(double plotX) {
          final x = layout.plot.left + plotX;
          final point = points.reduce((best, candidate) {
            return (layout.x(candidate.date) - x).abs() <
                    (layout.x(best.date) - x).abs()
                ? candidate
                : best;
          });
          if (_highlight != point) setState(() => _highlight = point);
        }

        final valueText = highlighted == null
            ? null
            : formatReelMetric(highlighted.views);
        final dateText = highlighted == null
            ? null
            : layout.dateLabel(highlighted.date);
        final valueStyle = AppTypography.profileDisplayName.copyWith(
          fontSize: 14,
          color: const Color(0xFF171717),
        );
        final dateStyle = AppTypography.chartAxisLabel;
        var tooltipWidth = 0.0;
        var tooltipLeft = 0.0;
        if (valueText != null && dateText != null) {
          final valuePainter = TextPainter(
            text: TextSpan(text: valueText, style: valueStyle),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: layout.plot.width - 24);
          final datePainter = TextPainter(
            text: TextSpan(text: dateText, style: dateStyle),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: layout.plot.width - 24);
          final contentWidth = math.max(valuePainter.width, datePainter.width);
          tooltipWidth = math.min(layout.plot.width, contentWidth + 24);
          tooltipLeft = (layout.x(highlighted!.date) - tooltipWidth / 2)
              .clamp(layout.plot.left, layout.plot.right - tooltipWidth)
              .toDouble();
          valuePainter.dispose();
          datePainter.dispose();
        }

        return SizedBox(
          width: layout.width,
          height: layout.height,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _ViewsPainter(
                    layout,
                    points,
                    highlighted,
                    strokeWidth: widget.strokeWidth,
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: layout.plot,
                child: Semantics(
                  container: true,
                  label: widget.semanticsLabel,
                  child: GestureDetector(
                    key: const ValueKey('reel-views-plot'),
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) => selectAt(details.localPosition.dx),
                    onHorizontalDragStart: widget.allowHorizontalDrag
                        ? (details) => selectAt(details.localPosition.dx)
                        : null,
                    onHorizontalDragUpdate: widget.allowHorizontalDrag
                        ? (details) => selectAt(details.localPosition.dx)
                        : null,
                    onLongPressStart: (details) =>
                        selectAt(details.localPosition.dx),
                    onLongPressMoveUpdate: (details) =>
                        selectAt(details.localPosition.dx),
                  ),
                ),
              ),
              if (layout.compact)
                Positioned(
                  left: layout.plot.left,
                  right: layout.width - layout.plot.right,
                  top: layout.plot.bottom + 8,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        layout.dateLabel(widget.start),
                        style: layout.labelStyle,
                        maxLines: 1,
                        softWrap: false,
                      ),
                      Text(
                        layout.dateLabel(widget.end),
                        style: layout.labelStyle,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ],
                  ),
                ),
              if (valueText != null && dateText != null)
                Positioned(
                  key: const ValueKey('reel-views-tooltip'),
                  left: tooltipLeft,
                  top: layout.plot.top + 4,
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
                          label: '$valueText on $dateText',
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                valueText,
                                textAlign: TextAlign.center,
                                style: valueStyle,
                              ),
                              Text(
                                dateText,
                                textAlign: TextAlign.center,
                                style: dateStyle,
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

class _ChartLayout {
  _ChartLayout(
    BuildContext context, {
    required this.width,
    required this.start,
    required this.end,
    required int maximum,
    this.compact = false,
    this.maxDateIntervals = 3,
  }) : localizations = MaterialLocalizations.of(context),
       textDirection = Directionality.of(context),
       textScaler = MediaQuery.textScalerOf(context),
       labelStyle = AppTypography.chartAxisLabel.copyWith(
         fontWeight: MediaQuery.boldTextOf(context) ? FontWeight.bold : null,
       ) {
    final labelHeight = measure('0').height;
    if (compact) {
      topValue = math.max(1, (maximum * 1.1).ceil());
      values = const [];
      plot = Rect.fromLTWH(0, 0, width, 96);
      height = plot.bottom + 8 + labelHeight + 4;
    } else {
      final plotHeight = (width * 0.48).clamp(150.0, 260.0);
      if (maximum == 0) {
        topValue = 1;
        values = const [0];
      } else {
        final maxIntervals = (plotHeight / (labelHeight + 12)).floor().clamp(
          1,
          4,
        );
        final interval = _tickInterval((maximum / maxIntervals).ceil());
        topValue = math.max(1, (maximum / interval).ceil()) * interval;
        values = [
          for (var value = 0; value <= topValue; value += interval) value,
        ];
      }
      final labelWidth = values
          .map((value) => measure(formatReelViews(value)).width)
          .reduce(math.max);
      final left = math.min(width * 0.5, labelWidth + 9);
      plot = Rect.fromLTRB(
        left,
        labelHeight / 2 + 3,
        width - 3,
        labelHeight / 2 + 3 + plotHeight,
      );
      height = plot.bottom + 8 + labelHeight + 4;
    }
  }

  final double width;
  final DateTime start;
  final DateTime end;
  final bool compact;
  final int maxDateIntervals;
  final MaterialLocalizations localizations;
  final TextDirection textDirection;
  final TextScaler textScaler;
  final TextStyle labelStyle;
  late final Rect plot;
  late final int topValue;
  late final List<int> values;
  late final double height;

  static int _tickInterval(int minimum) {
    var magnitude = 1;
    while (minimum > 10 * magnitude) {
      magnitude *= 10;
    }
    return [
      1,
      2,
      5,
      10,
    ].map((step) => step * magnitude).firstWhere((step) => step >= minimum);
  }

  String dateLabel(DateTime date) => start.year == end.year
      ? localizations.formatShortMonthDay(date)
      : localizations.formatCompactDate(date);

  double x(DateTime date) {
    final days = end.difference(start).inDays;
    return days == 0
        ? plot.center.dx
        : plot.left + plot.width * date.difference(start).inDays / days;
  }

  double y(int views) => plot.bottom - plot.height * views / topValue;

  TextPainter text(String label) => TextPainter(
    text: TextSpan(text: label, style: labelStyle),
    textDirection: textDirection,
    textScaler: textScaler,
    maxLines: 1,
  )..layout();

  Size measure(String label) {
    final painter = text(label);
    final size = painter.size;
    painter.dispose();
    return size;
  }

  // Keep the endpoints when there is room, then add evenly spaced calendar dates.
  List<(String, double)> get dateTicks {
    final days = end.difference(start).inDays;
    for (
      var intervals = math.min(maxDateIntervals, days);
      intervals >= 1;
      intervals--
    ) {
      final ticks = <(String, double)>[];
      var previousRight = -8.0;
      for (var index = 0; index <= intervals; index++) {
        final date = start.add(
          Duration(days: (days * index / intervals).round()),
        );
        final label = dateLabel(date);
        final labelWidth = measure(label).width;
        final left = _dateLabelLeft(date, labelWidth);
        if (left < previousRight + 8) break;
        ticks.add((label, left));
        previousRight = left + labelWidth;
      }
      if (ticks.length == intervals + 1) return ticks;
    }
    final label = dateLabel(start);
    return [(label, _dateLabelLeft(start, measure(label).width))];
  }

  double _dateLabelLeft(DateTime date, double labelWidth) =>
      (x(date) - labelWidth / 2)
          .clamp(0.0, math.max(0.0, width - labelWidth))
          .toDouble();
}

class _ViewsPainter extends CustomPainter {
  const _ViewsPainter(
    this.layout,
    this.points,
    this.highlighted, {
    required this.strokeWidth,
  });

  final _ChartLayout layout;
  final List<ReelViewPoint> points;
  final ReelViewPoint? highlighted;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = layout.plot;
    if (!layout.compact) {
      final grid = Paint()
        ..color = AppTypography.reelChartGridlineColor
        ..strokeWidth = 1;
      canvas.drawRect(
        plot,
        Paint()..color = AppTypography.reelChartSurfaceColor,
      );
      for (final value in layout.values) {
        final y = layout.y(value);
        canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
        final text = layout.text(formatReelViews(value));
        text.paint(
          canvas,
          Offset(plot.left - 9 - text.width, y - text.height / 2),
        );
        text.dispose();
      }
      for (final (label, left) in layout.dateTicks) {
        final text = layout.text(label);
        text.paint(canvas, Offset(left, plot.bottom + 8));
        text.dispose();
      }
    }

    final line = Paint()
      ..color = AppTypography.reelChartAccentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = layout.compact ? 1.5 : strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (points.length >= 2) {
      final path = Path()
        ..moveTo(layout.x(points.first.date), layout.y(points.first.views));
      for (final point in points.skip(1)) {
        path.lineTo(layout.x(point.date), layout.y(point.views));
      }
      canvas.drawPath(path, line);
    }

    final point = highlighted;
    if (point != null) {
      final x = layout.x(point.date);
      final y = layout.y(point.views);
      final guide = Paint()
        ..color = AppTypography.reelChartGuideColor
        ..strokeWidth = 1.5;
      for (var dy = plot.top; dy < plot.bottom; dy += 7) {
        canvas.drawLine(
          Offset(x, dy),
          Offset(x, math.min(dy + 4, plot.bottom)),
          guide,
        );
      }
      canvas.drawCircle(Offset(x, y), 5, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(x, y), 4, Paint()..color = line.color);
    }
  }

  @override
  bool shouldRepaint(_ViewsPainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.points != points ||
      oldDelegate.highlighted != highlighted;
}
