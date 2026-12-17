import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Models/reel.dart';
import '../../../Res/app_typography.dart';
import 'reel_insights_section_heading.dart';

class ReelViewSourcesSection extends StatelessWidget {
  const ReelViewSourcesSection({super.key, required this.reel});

  final Reel reel;

  @override
  Widget build(BuildContext context) {
    final sources = reel.insights.viewSources;
    final orderedSources = sources == null
        ? <ReelViewSource>[]
        : List<ReelViewSource>.of(sources);
    orderedSources.sort(
      (first, second) => second.percentage.compareTo(first.percentage),
    );
    final percentageStyle = AppTypography.reelImpactLabel;
    final maxPercentageWidth = orderedSources.isEmpty
        ? 0.0
        : _measureMaxPercentageWidth(context, orderedSources, percentageStyle);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReelInsightsSectionHeading('Top sources of views'),
        SizedBox(height: 24.w),
        if (orderedSources.isEmpty)
          Text(
            'No source data available',
            style: AppTypography.reelSummaryLabel,
          )
        else
          for (var index = 0; index < orderedSources.length; index++) ...[
            _ViewSourceRow(
              key: ValueKey('view-source-${orderedSources[index].label}'),
              source: orderedSources[index],
              percentageColumnWidth: maxPercentageWidth,
            ),
            if (index != orderedSources.length - 1) SizedBox(height: 16.w),
          ],
        SizedBox(height: 24.w),
        Text('Ad', style: AppTypography.reelSummaryHeading),
        SizedBox(
          key: const ValueKey('boost-this-reel-disabled-row'),
          width: double.infinity,
          child: Semantics(
            container: true,
            button: true,
            enabled: false,
            label: 'Boost this reel',
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Icon(
                    Icons.trending_up_rounded,
                    size: 24.r,
                    color: const Color(0xFF626262),
                    semanticLabel: null,
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Text(
                      'Boost this reel',
                      style: AppTypography.profileDisplayName.copyWith(
                        color: const Color(0xFF626262),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 24.r,
                    color: const Color(0xFF626262),
                    semanticLabel: null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  double _measureMaxPercentageWidth(
    BuildContext context,
    List<ReelViewSource> sources,
    TextStyle style,
  ) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    var widest = 0.0;
    for (final source in sources) {
      painter.text = TextSpan(
        text: '${source.percentage.toStringAsFixed(1)}%',
        style: DefaultTextStyle.of(context).style.merge(style),
      );
      painter.layout();
      widest = math.max(widest, painter.width.ceilToDouble());
    }
    painter.dispose();
    return widest;
  }
}

class _ViewSourceRow extends StatelessWidget {
  const _ViewSourceRow({
    super.key,
    required this.source,
    required this.percentageColumnWidth,
  });

  final ReelViewSource source;
  final double percentageColumnWidth;

  @override
  Widget build(BuildContext context) {
    final percentageText = '${source.percentage.toStringAsFixed(1)}%';
    final percentageStyle = AppTypography.reelImpactLabel;
    final progress = (source.percentage / 100).clamp(0.0, 1.0).toDouble();

    Widget track() => ClipRRect(
      borderRadius: BorderRadius.circular(4.r),
      child: SizedBox(
        key: ValueKey('view-source-track-${source.label}'),
        height: 8,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: AppTypography.reelChartTrackColor),
            if (progress > 0)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: progress,
                  heightFactor: 1.0,
                  child: ColoredBox(
                    key: ValueKey('view-source-fill-${source.label}'),
                    color: AppTypography.reelChartAccentColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(source.label, style: percentageStyle),
        SizedBox(height: 8.w),
        LayoutBuilder(
          builder: (context, constraints) {
            final gap = 12.w;
            final canShowSideBySide =
                constraints.maxWidth >= percentageColumnWidth + gap + 80.w;
            if (!canShowSideBySide) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  track(),
                  SizedBox(height: 4.w),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(percentageText, style: percentageStyle),
                  ),
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: track()),
                SizedBox(width: gap),
                SizedBox(
                  width: percentageColumnWidth,
                  child: Text(
                    percentageText,
                    textAlign: TextAlign.end,
                    style: percentageStyle,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
