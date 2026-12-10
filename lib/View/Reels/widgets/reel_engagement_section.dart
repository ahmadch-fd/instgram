import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Models/reel.dart';
import '../../../Res/app_typography.dart';
import '../../../Res/reel_formatters.dart';
import 'reel_insights_section_heading.dart';
import 'reel_like_timing_section.dart';

class ReelEngagementSection extends StatelessWidget {
  const ReelEngagementSection({super.key, required this.reel});

  final Reel reel;

  @override
  Widget build(BuildContext context) {
    final metrics = reel.metrics;
    final follows = reel.insights.follows;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReelInsightsSectionHeading('Actions after viewing'),
        SizedBox(height: 24.w),
        _EngagementMetricRow(
          key: const ValueKey('engagement-row-Follows'),
          label: 'Follows',
          value: _formatCount(follows),
        ),
        SizedBox(height: 32.w),
        const ReelInsightsSectionHeading('Interactions'),
        SizedBox(height: 24.w),
        for (final (index, metric) in [
          ('Likes', metrics.likes),
          ('Comments', metrics.comments),
          ('Reposts', metrics.reposts),
          ('Shares', metrics.shares),
          ('Saves', metrics.saves),
        ].indexed) ...[
          _EngagementMetricRow(
            key: ValueKey('engagement-row-${metric.$1}'),
            label: metric.$1,
            value: _formatCount(metric.$2),
          ),
          if (index != 4) SizedBox(height: 20.w),
        ],
        SizedBox(height: 32.w),
        ReelLikeTimingSection(reel: reel),
      ],
    );
  }

  String _formatCount(int? count) =>
      count == null ? '—' : formatReelMetric(count);
}

class _EngagementMetricRow extends StatelessWidget {
  const _EngagementMetricRow({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTypography.reelImpactLabel;
    final valueStyle = AppTypography.reelImpactRate;
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final labelPainter = TextPainter(
      text: TextSpan(text: label, style: labelStyle),
      textDirection: direction,
      textScaler: textScaler,
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final labelWidth = labelPainter.width.ceilToDouble();
    labelPainter.dispose();
    final valuePainter = TextPainter(
      text: TextSpan(text: value, style: valueStyle),
      textDirection: direction,
      textScaler: textScaler,
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final valueWidth = valuePainter.width.ceilToDouble();
    valuePainter.dispose();

    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = 12.w;
        if (constraints.maxWidth < labelWidth + gap + valueWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: labelStyle),
              SizedBox(height: 4.w),
              Text(value, style: valueStyle, textAlign: TextAlign.end),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: Text(label, style: labelStyle)),
            SizedBox(width: gap),
            Text(value, style: valueStyle, textAlign: TextAlign.end),
          ],
        );
      },
    );
  }
}
