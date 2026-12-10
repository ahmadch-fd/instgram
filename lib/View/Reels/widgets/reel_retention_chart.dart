import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../Res/app_typography.dart';

const _retentionDurationSeconds = 14;

class ReelRetentionChart extends StatefulWidget {
  const ReelRetentionChart({super.key});

  @override
  State<ReelRetentionChart> createState() => _ReelRetentionChartState();
}

class _ReelRetentionChartState extends State<ReelRetentionChart> {
  static const _retentionPoints = [
    (second: 0.0, percentage: 100.0),
    (second: 2.0, percentage: 100.0),
    (second: 2.8, percentage: 0.0),
    (second: 14.0, percentage: 0.0),
  ];

  var _selectedSecond = 7;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = _RetentionChartLayout(
          context,
          width: constraints.maxWidth,
        );
        final selectedPercentage = _percentageAt(_selectedSecond.toDouble());

        void selectAt(double plotX) {
          final second =
              ((plotX / layout.plot.width) * _retentionDurationSeconds)
                  .round()
                  .clamp(0, _retentionDurationSeconds);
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
                  painter: _RetentionPainter(
                    layout,
                    _retentionPoints,
                    _selectedSecond,
                  ),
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
                left: (layout.x(_selectedSecond) - 36)
                    .clamp(0.0, math.max(0, layout.width - 72))
                    .toDouble(),
                top: 0,
                child: IgnorePointer(
                  child: _RetentionTooltip(
                    percentage: selectedPercentage,
                    second: _selectedSecond,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static double _percentageAt(double second) {
    for (var index = 1; index < _retentionPoints.length; index++) {
      final previous = _retentionPoints[index - 1];
      final next = _retentionPoints[index];
      if (second <= next.second) {
        final progress =
            (second - previous.second) / (next.second - previous.second);
        return previous.percentage +
            (next.percentage - previous.percentage) * progress;
      }
    }
    return _retentionPoints.last.percentage;
  }
}

class _RetentionChartLayout {
  _RetentionChartLayout(BuildContext context, {required this.width})
    : labelStyle = AppTypography.reelSummaryLabel.copyWith(fontSize: 12),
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
  final TextStyle labelStyle;
  final TextDirection textDirection;
  final TextScaler textScaler;
  late final Rect plot;

  double x(int second) =>
      plot.left + plot.width * second / _retentionDurationSeconds;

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
  final List<({double second, double percentage})> points;
  final int selectedSecond;

  @override
  void paint(Canvas canvas, Size size) {
    const gridColor = Color(0xFFE8EBEF);
    final grid = Paint()
      ..color = gridColor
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
    final end = layout.text('0:14');
    end.paint(canvas, Offset(layout.width - end.width, layout.plot.bottom + 6));
    end.dispose();

    final retentionLine = Paint()
      ..color = AppTypography.reelChartAccentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()..moveTo(layout.x(0), layout.y(points.first.percentage));
    for (final point in points.skip(1)) {
      path.lineTo(
        layout.plot.left +
            layout.plot.width * point.second / _retentionDurationSeconds,
        layout.y(point.percentage),
      );
    }
    canvas.drawPath(path, retentionLine);

    final markerX = layout.x(selectedSecond);
    final markerEnd = layout.y(_percentageAt(selectedSecond.toDouble()));
    final markerPaint = Paint()
      ..color = const Color(0xFF8F96A0)
      ..strokeWidth = 1.5;
    for (var y = layout.plot.top; y < markerEnd; y += 7) {
      canvas.drawLine(
        Offset(markerX, y),
        Offset(markerX, math.min(y + 4, markerEnd)),
        markerPaint,
      );
    }
  }

  double _percentageAt(double second) {
    for (var index = 1; index < points.length; index++) {
      final previous = points[index - 1];
      final next = points[index];
      if (second <= next.second) {
        final progress =
            (second - previous.second) / (next.second - previous.second);
        return previous.percentage +
            (next.percentage - previous.percentage) * progress;
      }
    }
    return points.last.percentage;
  }

  @override
  bool shouldRepaint(_RetentionPainter oldDelegate) =>
      oldDelegate.layout.width != layout.width ||
      oldDelegate.layout.textScaler != layout.textScaler ||
      oldDelegate.layout.textDirection != layout.textDirection ||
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
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F000000),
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
                  style: AppTypography.reelSummaryLabel.copyWith(fontSize: 12),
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
