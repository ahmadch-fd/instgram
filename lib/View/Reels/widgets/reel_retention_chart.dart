import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../Models/reel.dart';
import '../../../Res/app_typography.dart';

const _defaultRetentionPoints = [
  ReelRetentionPoint(second: 0, percentage: 100),
  ReelRetentionPoint(second: 2, percentage: 100),
  ReelRetentionPoint(second: 2.8, percentage: 0),
  ReelRetentionPoint(second: 14, percentage: 0),
];

class ReelRetentionChart extends StatefulWidget {
  const ReelRetentionChart({super.key, this.points});

  final List<ReelRetentionPoint>? points;

  @override
  State<ReelRetentionChart> createState() => _ReelRetentionChartState();
}

class _ReelRetentionChartState extends State<ReelRetentionChart> {
  var _selectedSecond = 7;

  List<ReelRetentionPoint> get _activePoints {
    final custom = widget.points;
    if (custom == null || custom.isEmpty) return _defaultRetentionPoints;
    return [...custom]..sort((a, b) => a.second.compareTo(b.second));
  }

  int get _durationSeconds => math.max(1, _activePoints.last.second.ceil());

  @override
  void didUpdateWidget(covariant ReelRetentionChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points != widget.points) {
      _selectedSecond = _selectedSecond.clamp(0, _durationSeconds);
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = _activePoints;
    final duration = _durationSeconds;
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = _RetentionChartLayout(
          context,
          width: constraints.maxWidth,
          durationSeconds: duration,
        );
        final selectedSecond = _selectedSecond.clamp(0, duration);
        final selectedPercentage = _percentageAt(
          points,
          selectedSecond.toDouble(),
        );

        void selectAt(double plotX) {
          final second = ((plotX / layout.plot.width) * duration).round().clamp(
            0,
            duration,
          );
          if (second != _selectedSecond) {
            setState(() => _selectedSecond = second);
          }
        }

        return SizedBox(
          key: const ValueKey('reel-retention-chart'),
          width: layout.width,
          height: _RetentionChartLayout.height,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _RetentionPainter(layout, points, selectedSecond),
                ),
              ),
              Positioned.fromRect(
                rect: layout.plot,
                child: Semantics(
                  container: true,
                  label: 'Watch retention chart',
                  child: GestureDetector(
                    key: const ValueKey('reel-retention-plot'),
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) => selectAt(details.localPosition.dx),
                    onHorizontalDragStart: (details) =>
                        selectAt(details.localPosition.dx),
                    onHorizontalDragUpdate: (details) =>
                        selectAt(details.localPosition.dx),
                  ),
                ),
              ),
              Positioned(
                left: (layout.x(selectedSecond) - 36)
                    .clamp(0.0, math.max(0, layout.width - 72))
                    .toDouble(),
                top: 0,
                child: IgnorePointer(
                  child: _RetentionTooltip(
                    percentage: selectedPercentage,
                    second: selectedSecond,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static double _percentageAt(List<ReelRetentionPoint> points, double second) {
    if (points.length == 1) return points.first.percentage;
    if (second <= points.first.second) return points.first.percentage;
    for (var index = 1; index < points.length; index++) {
      final previous = points[index - 1];
      final next = points[index];
      if (second <= next.second) {
        final span = next.second - previous.second;
        if (span <= 0) return next.percentage;
        final progress = (second - previous.second) / span;
        return previous.percentage +
            (next.percentage - previous.percentage) * progress;
      }
    }
    return points.last.percentage;
  }
}

class _RetentionChartLayout {
  _RetentionChartLayout(
    BuildContext context, {
    required this.width,
    required this.durationSeconds,
  }) : labelStyle = AppTypography.chartAxisLabel,
       textDirection = Directionality.of(context),
       textScaler = MediaQuery.textScalerOf(context) {
    final label = text('100%');
    final labelWidth = label.width;
    label.dispose();
    plot = Rect.fromLTRB(
      labelWidth + 9,
      58,
      math.max(labelWidth + 10, width - 4),
      height - 27,
    );
  }

  static const height = 190.0;

  final double width;
  final int durationSeconds;
  final TextStyle labelStyle;
  final TextDirection textDirection;
  final TextScaler textScaler;
  late final Rect plot;

  double x(num second) => plot.left + plot.width * second / durationSeconds;

  double y(double percentage) => plot.bottom - plot.height * percentage / 100;

  TextPainter text(String value) => TextPainter(
    text: TextSpan(text: value, style: labelStyle),
    textDirection: textDirection,
    textScaler: textScaler,
    maxLines: 1,
  )..layout();
}

class _RetentionPainter extends CustomPainter {
  const _RetentionPainter(this.layout, this.points, this.selectedSecond);

  final _RetentionChartLayout layout;
  final List<ReelRetentionPoint> points;
  final int selectedSecond;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      layout.plot,
      Paint()..color = AppTypography.reelChartSurfaceColor,
    );
    final grid = Paint()
      ..color = AppTypography.reelChartGridlineColor
      ..strokeWidth = 1;
    for (final percentage in [100.0, 50.0, 0.0]) {
      final y = layout.y(percentage);
      canvas.drawLine(
        Offset(layout.plot.left, y),
        Offset(layout.plot.right, y),
        grid,
      );
      final label = layout.text('${percentage.toInt()}%');
      label.paint(canvas, Offset(0, y - label.height / 2));
      label.dispose();
    }

    final start = layout.text('0:00');
    start.paint(canvas, Offset(0, layout.plot.bottom + 6));
    start.dispose();
    final mins = layout.durationSeconds ~/ 60;
    final secs = (layout.durationSeconds % 60).toString().padLeft(2, '0');
    final end = layout.text('$mins:$secs');
    end.paint(canvas, Offset(layout.width - end.width, layout.plot.bottom + 6));
    end.dispose();

    final retentionLine = Paint()
      ..color = AppTypography.reelChartAccentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(
        layout.x(points.first.second),
        layout.y(points.first.percentage),
      );
    for (final point in points.skip(1)) {
      path.lineTo(layout.x(point.second), layout.y(point.percentage));
    }
    canvas.drawPath(path, retentionLine);

    final markerX = layout.x(selectedSecond);
    final markerEnd = layout.y(
      _ReelRetentionChartState._percentageAt(points, selectedSecond.toDouble()),
    );
    final markerPaint = Paint()
      ..color = AppTypography.reelChartGuideColor
      ..strokeWidth = 1.5;
    for (var y = layout.plot.top; y < markerEnd; y += 7) {
      canvas.drawLine(
        Offset(markerX, y),
        Offset(markerX, math.min(y + 4, markerEnd)),
        markerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RetentionPainter oldDelegate) =>
      oldDelegate.layout.width != layout.width ||
      oldDelegate.layout.durationSeconds != layout.durationSeconds ||
      oldDelegate.layout.textScaler != layout.textScaler ||
      oldDelegate.layout.textDirection != layout.textDirection ||
      oldDelegate.points != points ||
      oldDelegate.selectedSecond != selectedSecond;
}

class _RetentionTooltip extends StatelessWidget {
  const _RetentionTooltip({required this.percentage, required this.second});

  final double percentage;
  final int second;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: '${percentage.round()}% at 0:${second.toString().padLeft(2, '0')}',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                Text(
                  '${percentage.round()}%',
                  style: AppTypography.profileDisplayName.copyWith(
                    fontSize: 14,
                  ),
                ),
                Text(
                  '0:${second.toString().padLeft(2, '0')}',
                  style: AppTypography.chartAxisLabel,
                ),
              ],
            ),
          ),
        ),
        CustomPaint(size: const Size(12, 7), painter: _TooltipPointerPainter()),
      ],
    ),
  );
}

class _TooltipPointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_TooltipPointerPainter oldDelegate) => false;
}
