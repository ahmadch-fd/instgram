import 'package:material_ui/material_ui.dart';

import '../../../Models/reel.dart';
import '../../../Res/app_typography.dart';
import '../../../Res/reel_formatters.dart';
import 'reel_insights_section_heading.dart';

class ReelInsightsSummary extends StatelessWidget {
  const ReelInsightsSummary({super.key, required this.reel});

  final Reel reel;

  static const _gap = 12.0;
  static const _cardPadding = 16.0;

  @override
  Widget build(BuildContext context) {
    final insights = reel.insights;
    final watchTime = insights.averageWatchTimeSeconds;
    final metrics = [
      ('Views', formatReelMetric(reel.viewCount)),
      ('Viewers', formatReelMetric(insights.viewers)),
      (
        'Average watch time',
        watchTime == null ? formatReelMetric(null) : '${watchTime}s',
      ),
      ('Follows', formatReelMetric(insights.follows)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReelInsightsSectionHeading('Summary'),
        const SizedBox(height: _gap),
        LayoutBuilder(
          builder: (context, constraints) {
            final columnTextWidth =
                (constraints.maxWidth - _gap) / 2 - 2 * _cardPadding;
            final useTwoColumns =
                columnTextWidth > 0 &&
                _fitsTwoColumns(context, metrics, columnTextWidth);
            final cards = [
              for (final (label, value) in metrics)
                _SummaryCard(label: label, value: value, padding: _cardPadding),
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _gap,
              children: useTwoColumns
                  ? [
                      for (var index = 0; index < cards.length; index += 2)
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: _gap,
                            children: [
                              Expanded(child: cards[index]),
                              Expanded(child: cards[index + 1]),
                            ],
                          ),
                        ),
                    ]
                  : cards,
            );
          },
        ),
      ],
    );
  }

  bool _fitsTwoColumns(
    BuildContext context,
    List<(String, String)> metrics,
    double width,
  ) {
    final defaults = DefaultTextStyle.of(context).style;
    final bold = MediaQuery.boldTextOf(context);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );

    bool fits(String text, TextStyle style, int lines) {
      final effectiveStyle = defaults.merge(style);
      painter
        ..text = TextSpan(
          text: text,
          style: bold
              ? effectiveStyle.copyWith(fontWeight: FontWeight.bold)
              : effectiveStyle,
        )
        ..maxLines = lines
        ..layout(maxWidth: width);
      return !painter.didExceedMaxLines &&
          painter.minIntrinsicWidth.ceilToDouble() <= width &&
          (lines > 1 || painter.maxIntrinsicWidth.ceilToDouble() <= width);
    }

    final allFit = metrics.every(
      (metric) =>
          fits(metric.$1, AppTypography.reelSummaryLabel, 2) &&
          fits(metric.$2, AppTypography.reelSummaryValue, 1),
    );
    painter.dispose();
    return allFit;
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.padding,
  });

  final String label;
  final String value;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xFFF3F5F8),
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(label, style: AppTypography.reelSummaryLabel),
            Text(value, style: AppTypography.reelSummaryValue),
          ],
        ),
      ),
    );
  }
}
