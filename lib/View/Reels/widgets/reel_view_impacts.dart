import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Models/reel.dart';
import '../../../Res/app_typography.dart';
import 'reel_asset_icon.dart';
import 'reel_insights_section_heading.dart';

class ReelViewImpacts extends StatelessWidget {
  const ReelViewImpacts({super.key, required this.reel});

  final Reel reel;

  static const _clockAsset =
      'assets/images/reels_screen/Minimalist Black Dotted Clock Icon.png';
  static const _clockCanvas = Size(1261, 1247);
  static const _clockInk = Rect.fromLTWH(106, 157, 1054, 944);
  static const _higherColor = Color(0xFF37875B);
  static const _badgeColor = Color(0xFFF3F5F8);

  @override
  Widget build(BuildContext context) {
    final metrics = [
      _ImpactMetric('Skip rate', reel.insights.skipRate, clock: true),
      _ImpactMetric('Share rate', reel.insights.shareRate, icon: ReelIcon.send),
      _ImpactMetric('Like rate', reel.insights.likeRate, icon: ReelIcon.heart),
      _ImpactMetric(
        'Save rate',
        reel.insights.saveRate,
        icon: ReelIcon.bookmark,
      ),
      _ImpactMetric(
        'Repost rate',
        reel.insights.repostRate,
        icon: ReelIcon.repost,
      ),
      _ImpactMetric(
        'Comment rate',
        reel.insights.commentRate,
        icon: ReelIcon.comment,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReelInsightsSectionHeading('What impacts your views'),
        const SizedBox(height: 8),
        Text(
          'Rates are listed in order of importance to reach.',
          style: AppTypography.reelSummaryLabel,
        ),
        const SizedBox(height: 16),
        for (var index = 0; index < metrics.length; index++) ...[
          _ImpactRow(metric: metrics[index]),
          if (index != metrics.length - 1) const SizedBox(height: 16),
        ],
        if (reel.isDemo) ...[
          const SizedBox(height: 8),
          Text('Sample metrics', style: AppTypography.reelSummaryLabel),
        ],
      ],
    );
  }

  static String _formatRate(double? rate) =>
      rate == null ? '—' : '${rate.toStringAsFixed(1)}%';
}

final class _ImpactMetric {
  const _ImpactMetric(this.label, this.impact, {this.icon, this.clock = false});

  final String label;
  final ReelViewImpact? impact;
  final ReelIcon? icon;
  final bool clock;
}

class _ImpactRow extends StatelessWidget {
  const _ImpactRow({required this.metric});

  final _ImpactMetric metric;

  @override
  Widget build(BuildContext context) {
    final badgeSize = 48.r;
    final gap = 12.w;
    final labelStyle = AppTypography.reelImpactLabel;
    final valueStyle = AppTypography.reelImpactRate;
    final comparison = metric.impact?.comparison;
    final comparisonText = switch (comparison) {
      ReelImpactComparison.higher => 'Higher',
      ReelImpactComparison.lower => 'Lower',
      null => null,
    };
    final comparisonColor =
        comparison == ReelImpactComparison.higher &&
            (metric.label == 'Share rate' || metric.label == 'Save rate')
        ? ReelViewImpacts._higherColor
        : AppTypography.reelImpactComparison.color;
    final rateText = ReelViewImpacts._formatRate(metric.impact?.rate);
    final valueWidth = _measureValueWidth(
      context,
      rateText,
      comparisonText,
      valueStyle,
      comparisonColor,
    );

    return LayoutBuilder(
      key: ValueKey('impact-row-${metric.label}'),
      builder: (context, constraints) {
        final availableForText = constraints.maxWidth - badgeSize - gap;
        final useThreeColumns = availableForText >= valueWidth + 72.w;
        final badge = SizedBox.square(
          dimension: badgeSize,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: ReelViewImpacts._badgeColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: metric.clock
                  ? _DottedClockIcon(size: badgeSize)
                  : ReelAssetIcon(
                      metric.icon!,
                      scale:
                          24 /
                          math.max(
                            metric.icon!.ink.width,
                            metric.icon!.ink.height,
                          ) *
                          metric.icon!.ink.width /
                          metric.icon!.width,
                      color: const Color(0xFF171717),
                    ),
            ),
          ),
        );
        final label = Text(metric.label, style: labelStyle);
        final value = _ImpactValue(
          rate: rateText,
          comparison: comparisonText,
          comparisonColor: comparisonColor,
        );

        if (useThreeColumns) {
          return SizedBox(
            width: constraints.maxWidth,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                badge,
                SizedBox(width: gap),
                Expanded(child: label),
                SizedBox(width: gap),
                SizedBox(
                  width: valueWidth,
                  child: Align(alignment: Alignment.centerRight, child: value),
                ),
              ],
            ),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            badge,
            SizedBox(width: gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  label,
                  Align(alignment: Alignment.centerRight, child: value),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  double _measureValueWidth(
    BuildContext context,
    String rate,
    String? comparison,
    TextStyle rateStyle,
    Color? comparisonColor,
  ) {
    final defaults = DefaultTextStyle.of(context).style;
    final scaler = MediaQuery.textScalerOf(context);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: scaler,
      locale: Localizations.maybeLocaleOf(context),
    );
    painter
      ..text = TextSpan(text: rate, style: defaults.merge(rateStyle))
      ..layout();
    var width = painter.width;
    if (comparison != null) {
      painter
        ..text = TextSpan(
          text: comparison,
          style: defaults.merge(
            AppTypography.reelImpactComparison.copyWith(color: comparisonColor),
          ),
        )
        ..layout();
      width = math.max(width, painter.width);
    }
    painter.dispose();
    return width.ceilToDouble();
  }
}

class _ImpactValue extends StatelessWidget {
  const _ImpactValue({
    required this.rate,
    required this.comparison,
    required this.comparisonColor,
  });

  final String rate;
  final String? comparison;
  final Color? comparisonColor;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(rate, style: AppTypography.reelImpactRate),
      if (comparison case final text?)
        Text(
          text,
          style: AppTypography.reelImpactComparison.copyWith(
            color: comparisonColor,
          ),
        ),
    ],
  );
}

class _DottedClockIcon extends StatelessWidget {
  const _DottedClockIcon({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scale = 24.r / ReelViewImpacts._clockInk.width;
    final canvasWidth = ReelViewImpacts._clockCanvas.width * scale;
    final canvasHeight = ReelViewImpacts._clockCanvas.height * scale;
    final visibleHeight = ReelViewImpacts._clockInk.height * scale;

    return ClipRect(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            Positioned(
              left: (size - 24.r) / 2 - ReelViewImpacts._clockInk.left * scale,
              top:
                  (size - visibleHeight) / 2 -
                  ReelViewImpacts._clockInk.top * scale,
              child: Image.asset(
                ReelViewImpacts._clockAsset,
                width: canvasWidth,
                height: canvasHeight,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
