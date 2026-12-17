import 'package:material_ui/material_ui.dart';

import '../../../Models/reel.dart';
import '../../../Models/reel_view_history.dart';
import '../../../Res/app_typography.dart';
import '../../../Res/reel_formatters.dart';
import 'reel_insights_section_heading.dart';
import 'reel_views_chart.dart';

enum ReelAudienceFilter {
  all('All'),
  followers('Followers'),
  nonFollowers('Non-followers');

  const ReelAudienceFilter(this.label);

  final String label;
}

class ReelViewsOverTime extends StatelessWidget {
  const ReelViewsOverTime({
    super.key,
    required this.reel,
    required this.filter,
    required this.onFilterChanged,
  });

  final Reel reel;
  final ReelAudienceFilter filter;
  final ValueChanged<ReelAudienceFilter> onFilterChanged;

  List<ReelViewPoint> _distinctSortedPoints(List<ReelViewPoint>? raw) {
    if (raw == null || raw.isEmpty) return const [];
    final byDate = <DateTime, int>{};
    for (final point in raw) {
      if (point.views < 0) continue;
      final day = DateTime.utc(
        point.date.year,
        point.date.month,
        point.date.day,
      );
      byDate[day] = point.views;
    }
    final dates = byDate.keys.toList()..sort();
    return [for (final d in dates) ReelViewPoint(d, byDate[d]!)];
  }

  @override
  Widget build(BuildContext context) {
    final history = reel.insights.viewHistory;
    final rawPoints = switch (filter) {
      ReelAudienceFilter.all => history?.all,
      ReelAudienceFilter.followers => history?.followers,
      ReelAudienceFilter.nonFollowers => history?.nonFollowers,
    };
    final points = _distinctSortedPoints(rawPoints);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReelInsightsSectionHeading('Views over time'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in ReelAudienceFilter.values)
              ChoiceChip(
                label: Text(option.label),
                labelStyle: AppTypography.profileAction,
                selected: option == filter,
                onSelected: (selected) {
                  if (selected) onFilterChanged(option);
                },
                showCheckmark: false,
                backgroundColor: Colors.white,
                selectedColor: const Color(0xFFF3F5F8),
                shape: const StadiumBorder(),
                side: option == filter
                    ? BorderSide.none
                    : const BorderSide(color: Color(0xFFDADCE0)),
                elevation: 0,
                pressElevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                labelPadding: EdgeInsets.zero,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                visualDensity: VisualDensity.standard,
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (reel.isDemo)
          Text('No analytics available', style: AppTypography.reelSummaryLabel)
        else if (points.isEmpty)
          Text(
            'No dated views available.',
            key: const ValueKey('reel-views-empty-state'),
            style: AppTypography.reelSummaryLabel,
          )
        else if (points.length == 1)
          _SingleObservationCard(point: points.single)
        else
          ReelViewsChart(
            key: ValueKey((reel.id, filter, history)),
            points: points,
            start: points.first.date,
            end: points.last.date,
          ),
      ],
    );
  }
}

class _SingleObservationCard extends StatelessWidget {
  const _SingleObservationCard({required this.point});

  final ReelViewPoint point;

  @override
  Widget build(BuildContext context) {
    final dateText = MaterialLocalizations.of(context)
        .formatMediumDate(point.date.toLocal());
    final valueText = '${formatReelMetric(point.views)} views';
    return Container(
      key: const ValueKey('reel-views-single-observation'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE6E8EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            valueText,
            style: AppTypography.profileDisplayName.copyWith(
              fontSize: 15,
              color: const Color(0xFF171717),
            ),
          ),
          const SizedBox(height: 4),
          Text(dateText, style: AppTypography.reelSummaryLabel),
          const SizedBox(height: 8),
          Text(
            'Add another dated observation to see a trend.',
            style: AppTypography.reelSummaryLabel.copyWith(
              color: const Color(0xFF5F6672),
            ),
          ),
        ],
      ),
    );
  }
}
