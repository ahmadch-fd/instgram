import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Models/reel.dart';
import '../../../Res/app_typography.dart';
import 'reel_insights_section_heading.dart';

class ReelAudienceSection extends StatelessWidget {
  const ReelAudienceSection({
    super.key,
    this.reel,
    this.heading = 'Who viewed your reel',
    this.breakdown,
    this.totalCount,
    this.detailsState,
    this.demographics,
    this.isSample,
    this.selectedCategory = ReelAudienceCategory.country,
    this.onCategoryChanged,
  });

  final Reel? reel;
  final String heading;
  final ReelAudienceBreakdown? breakdown;
  final int? totalCount;
  final ReelAudienceDetailsState? detailsState;
  final Map<ReelAudienceCategory, List<ReelAudienceDemographic>>? demographics;
  final bool? isSample;
  final ReelAudienceCategory selectedCategory;
  final ValueChanged<ReelAudienceCategory>? onCategoryChanged;

  static const _withheldDetailsMessage =
      'Audience demographics, such as top locations, age ranges and gender, '
      'are not available because fewer than 100 accounts interacted with your '
      'content during the selected time period.';
  static const _unavailableDetailsMessage =
      'Audience details are unavailable for this period';

  @override
  Widget build(BuildContext context) {
    final insights = reel?.insights;
    final audienceBreakdown = breakdown ?? insights?.audienceBreakdown;
    final audienceDetailsState =
        detailsState ??
        insights?.audienceDetailsState ??
        ReelAudienceDetailsState.unavailable;
    final audienceDemographics =
        demographics ?? insights?.audienceDemographics ?? const {};
    final followersPercentage = audienceBreakdown?.followersPercentage;
    final nonFollowersPercentage = audienceBreakdown?.nonFollowersPercentage;
    final isRecordedZero =
        audienceBreakdown != null &&
        audienceBreakdown.total == 0 &&
        audienceBreakdown.followers == 0 &&
        audienceBreakdown.nonFollowers == 0;
    final effectiveTotal =
        audienceBreakdown?.total ?? totalCount ?? reel?.viewCount;
    final hasTotalWithoutSplit =
        (followersPercentage == null || nonFollowersPercentage == null) &&
        !isRecordedZero &&
        effectiveTotal != null &&
        effectiveTotal > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReelInsightsSectionHeading(heading),
        SizedBox(height: 32.w),
        if (followersPercentage != null && nonFollowersPercentage != null) ...[
          _AudiencePercentageRow(
            label: 'Followers',
            percentage: followersPercentage,
            color: AppTypography.reelChartAccentColor,
          ),
          SizedBox(height: 20.w),
          _AudiencePercentageRow(
            label: 'Non-followers',
            percentage: nonFollowersPercentage,
            color: AppTypography.reelChartSecondaryAccentColor,
          ),
        ] else if (isRecordedZero) ...[
          const _AudiencePercentageRow(
            label: 'Followers',
            percentage: 0,
            color: AppTypography.reelChartAccentColor,
          ),
          SizedBox(height: 20.w),
          const _AudiencePercentageRow(
            label: 'Non-followers',
            percentage: 0,
            color: AppTypography.reelChartSecondaryAccentColor,
          ),
        ] else if (hasTotalWithoutSplit)
          const _AudienceUnavailableBar()
        else
          Text(
            'No audience breakdown available',
            style: AppTypography.reelSummaryLabel,
          ),
        SizedBox(height: 32.w),
        const ReelInsightsSectionHeading('Audience details'),
        SizedBox(height: 16.w),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.w,
          children: [
            for (final category in ReelAudienceCategory.values)
              ChoiceChip(
                key: ValueKey('audience-category-${category.name}'),
                label: Text(category.label),
                labelStyle: AppTypography.profileAction,
                selected: category == selectedCategory,
                onSelected: onCategoryChanged == null
                    ? null
                    : (selected) {
                        if (selected) onCategoryChanged!(category);
                      },
                showCheckmark: false,
                backgroundColor: Colors.white,
                selectedColor: const Color(0xFFF3F5F8),
                shape: const StadiumBorder(),
                side: category == selectedCategory
                    ? BorderSide.none
                    : const BorderSide(color: Color(0xFFDADCE0)),
                elevation: 0,
                pressElevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.w),
                labelPadding: EdgeInsets.zero,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                visualDensity: VisualDensity.standard,
              ),
          ],
        ),
        SizedBox(height: 16.w),
        _buildAudienceDetails(audienceDetailsState, audienceDemographics),
      ],
    );
  }

  Widget _buildAudienceDetails(
    ReelAudienceDetailsState state,
    Map<ReelAudienceCategory, List<ReelAudienceDemographic>> demographics,
  ) {
    switch (state) {
      case ReelAudienceDetailsState.withheldForLowInteractions:
        return Text(
          _withheldDetailsMessage,
          style: AppTypography.reelSummaryLabel,
        );
      case ReelAudienceDetailsState.available:
        final categoryDemographics =
            demographics[selectedCategory] ?? const <ReelAudienceDemographic>[];
        if (categoryDemographics.isNotEmpty) {
          final sorted = _sortDemographics(
            selectedCategory,
            categoryDemographics,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, detail) in sorted.indexed) ...[
                _AudiencePercentageRow(
                  label: detail.label,
                  percentage: detail.percentage,
                  color: AppTypography.reelChartAccentColor,
                  keyPrefix: 'audience-detail-${selectedCategory.name}',
                ),
                if (index != sorted.length - 1) SizedBox(height: 16.w),
              ],
            ],
          );
        }
      case ReelAudienceDetailsState.unavailable:
        return Text(
          _unavailableDetailsMessage,
          style: AppTypography.reelSummaryLabel,
        );
    }
    return Text(
      _unavailableDetailsMessage,
      style: AppTypography.reelSummaryLabel,
    );
  }

  List<ReelAudienceDemographic> _sortDemographics(
    ReelAudienceCategory category,
    List<ReelAudienceDemographic> demographics,
  ) {
    final sorted = List<ReelAudienceDemographic>.of(demographics);
    switch (category) {
      case ReelAudienceCategory.country:
        sorted.sort(
          (first, second) => second.percentage.compareTo(first.percentage),
        );
      case ReelAudienceCategory.age:
        sorted.sort(
          (first, second) =>
              _ageStart(first.label).compareTo(_ageStart(second.label)),
        );
      case ReelAudienceCategory.gender:
        break;
    }
    return sorted;
  }

  int _ageStart(String label) =>
      int.tryParse(RegExp(r'^\s*\d+').firstMatch(label)?.group(0) ?? '') ??
      1 << 30;
}

class _AudiencePercentageRow extends StatelessWidget {
  const _AudiencePercentageRow({
    required this.label,
    required this.percentage,
    required this.color,
    this.keyPrefix = 'audience',
  });

  final String label;
  final double percentage;
  final Color color;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final percentageText = '${percentage.toStringAsFixed(1)}%';
    final percentageStyle = AppTypography.reelImpactRate;
    final textPainter = TextPainter(
      text: TextSpan(
        text: percentageText,
        style: DefaultTextStyle.of(context).style.merge(percentageStyle),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final percentageWidth = textPainter.width.ceilToDouble();
    textPainter.dispose();

    Widget track() => ClipRRect(
      borderRadius: BorderRadius.circular(4.r),
      child: SizedBox(
        key: ValueKey('$keyPrefix-track-$label'),
        height: 8,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: AppTypography.reelChartTrackColor),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                key: ValueKey('$keyPrefix-fraction-$label'),
                widthFactor: (percentage / 100).clamp(0, 1).toDouble(),
                heightFactor: 1.0,
                child: ColoredBox(
                  key: ValueKey('$keyPrefix-fill-$label'),
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      key: ValueKey('$keyPrefix-row-$label'),
      container: true,
      label: '$label, ${percentage.toStringAsFixed(1)} percent',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.reelImpactLabel),
          SizedBox(height: 8.w),
          LayoutBuilder(
            builder: (context, constraints) {
              final gap = 12.w;
              final canShowSideBySide =
                  constraints.maxWidth >= percentageWidth + gap + 80.w;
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
                  Text(percentageText, style: percentageStyle),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AudienceUnavailableBar extends StatelessWidget {
  const _AudienceUnavailableBar();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('audience-split-unavailable'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: const SizedBox(
            height: 8,
            width: double.infinity,
            child: ColoredBox(color: Color(0xFF9A9AA3)),
          ),
        ),
        SizedBox(height: 8.w),
        Text(
          'Audience split unavailable',
          style: AppTypography.reelSummaryLabel,
        ),
      ],
    );
  }
}
