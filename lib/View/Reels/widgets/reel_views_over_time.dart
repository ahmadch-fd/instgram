import 'package:material_ui/material_ui.dart';

import '../../../Models/reel.dart';
import '../../../Res/app_typography.dart';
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

  @override
  Widget build(BuildContext context) {
    final history = reel.insights.viewHistory;
    final points = switch (filter) {
      ReelAudienceFilter.all => history?.all,
      ReelAudienceFilter.followers => history?.followers,
      ReelAudienceFilter.nonFollowers => history?.nonFollowers,
    };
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
        if (points == null || points.isEmpty)
          Text(
            'No views data for this filter.',
            style: AppTypography.reelSummaryLabel,
          )
        else ...[
          ReelViewsChart(
            key: ValueKey((reel.id, filter, history)),
            points: points,
            start: history!.start!,
            end: history.end!,
          ),
          if (reel.isDemo) ...[
            const SizedBox(height: 8),
            Text('Sample metrics', style: AppTypography.reelSummaryLabel),
          ],
        ],
      ],
    );
  }
}
