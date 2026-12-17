import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../Models/dashboard_summary.dart';
import '../../Models/reel_view_history.dart';
import '../../Repository/dashboard_summary_repository.dart';
import '../../Repository/qa_season_2_seed.dart';
import '../../Res/app_typography.dart';
import '../../Res/reel_formatters.dart';
import '../../View_Model/provider/dashboard_summary_provider.dart';
import '../../View_Model/provider/profile_provider.dart';
import 'dashboard_home_page.dart';
import 'widgets/dashboard_audience_tab.dart';
import 'widgets/dashboard_content_reel_list.dart';
import '../Reels/widgets/reel_views_chart.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.summaryRepository});

  final DashboardSummaryRepository? summaryRepository;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  static const _tabs = ['Home', 'Performance', 'Content', 'Audience'];

  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var isQaSeason2 = false;
    var resolvedRepository = widget.summaryRepository;
    if (resolvedRepository == null) {
      ProfileProvider? profileProvider;
      try {
        profileProvider = context.watch<ProfileProvider>();
      } on ProviderNotFoundException {
        profileProvider = null;
      }
      isQaSeason2 = profileProvider?.activeProfile?.id == qaSeason2ProfileId;
      if (isQaSeason2) {
        resolvedRepository = QaSeason2Seed.summaryRepository();
      }
    }
    return ChangeNotifierProvider(
      key: ValueKey(
        widget.summaryRepository ??
            (isQaSeason2 ? qaSeason2ProfileId : 'default_dashboard'),
      ),
      create: (_) => DashboardSummaryProvider(
        repository: resolvedRepository ?? DashboardSummaryRepository.demo(),
      ),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DashboardHeader(),
                _DashboardTabs(controller: _tabController, labels: _tabs),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      const DashboardHomePage(),
                      const _PerformanceTabPage(),
                      for (final label in _tabs.skip(2))
                        if (label == 'Content')
                          const _DashboardContentTab()
                        else if (label == 'Audience')
                          const _DashboardAudienceTab()
                        else
                          _DashboardTabPage(label: label),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardTabs extends StatelessWidget {
  const _DashboardTabs({required this.controller, required this.labels});

  final TabController controller;
  final List<String> labels;

  static const _selectedColor = Color(0xFF171717);
  static const _unselectedColor = Color(0xFF73777F);

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.profileAction;
    return LayoutBuilder(
      builder: (context, constraints) {
        final labelStyle = DefaultTextStyle.of(context).style.merge(style);
        final measuredStyle = MediaQuery.boldTextOf(context)
            ? labelStyle.copyWith(fontWeight: FontWeight.bold)
            : labelStyle;
        final painter = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.maybeLocaleOf(context),
          maxLines: 1,
        );
        var widestLabel = 0.0;
        var tallestLabel = 0.0;
        for (final label in labels) {
          painter.text = TextSpan(text: label, style: measuredStyle);
          painter.layout();
          widestLabel = math.max(widestLabel, painter.width.ceilToDouble());
          tallestLabel = math.max(tallestLabel, painter.height.ceilToDouble());
        }
        painter.dispose();

        const horizontalPadding = 8.0;
        final scrollable =
            constraints.maxWidth / labels.length <
            widestLabel + 2 * horizontalPadding;
        return TabBar(
          controller: controller,
          isScrollable: scrollable,
          tabAlignment: scrollable ? TabAlignment.start : TabAlignment.fill,
          labelStyle: style,
          unselectedLabelStyle: style,
          labelColor: _selectedColor,
          unselectedLabelColor: _unselectedColor,
          labelPadding: const EdgeInsets.symmetric(
            horizontal: horizontalPadding,
          ),
          indicator: UnderlineTabIndicator(
            borderSide: const BorderSide(color: _selectedColor, width: 2),
            insets: EdgeInsets.symmetric(horizontal: 8.w),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorWeight: 2,
          dividerColor: const Color(0xFFE7E7E7),
          dividerHeight: 1,
          tabs: [
            for (final label in labels)
              Tab(
                height: math.max(48, tallestLabel + 16),
                child: Text(label, maxLines: 1, softWrap: false),
              ),
          ],
        );
      },
    );
  }
}

class _DashboardTabPage extends StatelessWidget {
  const _DashboardTabPage({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: PageStorageKey('dashboard-${label.toLowerCase()}'),
      children: const <Widget>[],
    );
  }
}

class _DashboardContentTab extends StatelessWidget {
  const _DashboardContentTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardSummaryProvider>(
      builder: (context, provider, _) => ListView(
        key: const PageStorageKey('dashboard-content'),
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DashboardContentFilters(provider: provider),
                SizedBox(height: 12.h),
                DashboardContentReelList(provider: provider),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardAudienceTab extends StatelessWidget {
  const _DashboardAudienceTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardSummaryProvider>(
      builder: (context, provider, _) =>
          DashboardAudienceTab(provider: provider),
    );
  }
}

class _DashboardContentFilters extends StatelessWidget {
  const _DashboardContentFilters({required this.provider});

  final DashboardSummaryProvider provider;

  @override
  Widget build(BuildContext context) {
    final selectedContentFilter = provider.selectedContentFilter;
    final contentStyle = AppTypography.profileStatValue.copyWith(
      fontSize: 16,
      color: const Color(0xFF171717),
    );
    final periodStyle = AppTypography.dashboardPeriodSelector;
    final boldText = MediaQuery.boldTextOf(context);
    final measuredContentStyle = boldText
        ? contentStyle.copyWith(fontWeight: FontWeight.bold)
        : contentStyle;
    final measuredPeriodStyle = boldText
        ? periodStyle.copyWith(fontWeight: FontWeight.bold)
        : periodStyle;
    final horizontalPadding = 8.w;
    final labelChevronGap = 4.w;
    final chevronWidth = 22.r;
    final selectorGap = 12.w;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final painter = TextPainter(
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              locale: Localizations.maybeLocaleOf(context),
              maxLines: 1,
            );
            painter.text = TextSpan(
              text: selectedContentFilter.label,
              style: measuredContentStyle,
            );
            painter.layout();
            final contentLabelWidth = painter.width.ceilToDouble();
            painter.text = TextSpan(
              text: provider.contentPeriod.label,
              style: measuredPeriodStyle,
            );
            painter.layout();
            final periodLabelWidth = painter.width.ceilToDouble();
            painter.dispose();

            final contentControlWidth = math.max(
              48.0,
              contentLabelWidth +
                  labelChevronGap +
                  chevronWidth +
                  horizontalPadding * 2,
            );
            final periodControlWidth = math.max(
              48.0,
              periodLabelWidth +
                  labelChevronGap +
                  chevronWidth +
                  horizontalPadding * 2,
            );
            final singleRowFits =
                contentControlWidth + selectorGap + periodControlWidth <=
                constraints.maxWidth;

            Widget contentPicker({required bool wrapLabel}) =>
                PopupMenuButton<DashboardContentFilter>(
                  key: const ValueKey('dashboard-content-type-picker'),
                  tooltip: 'Select content type',
                  padding: EdgeInsets.zero,
                  onSelected: provider.selectContentFilter,
                  itemBuilder: (context) => [
                    for (final filter in DashboardContentFilter.values)
                      PopupMenuItem(
                        key: ValueKey(
                          'dashboard-content-filter-option-${filter.name}',
                        ),
                        value: filter,
                        child: Text(
                          filter.label,
                          style: AppTypography.dashboardPeriodMenu,
                        ),
                      ),
                  ],
                  child: Semantics(
                    button: true,
                    label: 'Content type, ${selectedContentFilter.label}',
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: 48,
                        minWidth: 48,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (wrapLabel)
                              Flexible(
                                child: Text(
                                  selectedContentFilter.label,
                                  style: contentStyle,
                                ),
                              )
                            else
                              Text(
                                selectedContentFilter.label,
                                style: contentStyle,
                              ),
                            SizedBox(width: labelChevronGap),
                            Icon(
                              key: const ValueKey(
                                'dashboard-content-type-chevron',
                              ),
                              Icons.keyboard_arrow_down,
                              size: chevronWidth,
                              color: const Color(0xFF171717),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );

            Widget periodPicker({required bool wrapLabel}) =>
                DashboardPeriodPicker(
                  key: const ValueKey('dashboard-content-period-picker'),
                  period: provider.contentPeriod,
                  supportedPeriods: provider.supportedPeriods,
                  onSelected: provider.selectContentPeriod,
                  labelStyle: periodStyle,
                  horizontalPadding: horizontalPadding,
                  wrapLabel: wrapLabel,
                );

            if (singleRowFits) {
              return Row(
                key: const ValueKey('dashboard-content-filter-row'),
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  contentPicker(wrapLabel: false),
                  SizedBox(width: selectorGap),
                  periodPicker(wrapLabel: false),
                ],
              );
            }

            return Column(
              key: const ValueKey('dashboard-content-filter-stacked'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                    child: contentPicker(wrapLabel: true),
                  ),
                ),
                SizedBox(height: 8.h),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                    child: periodPicker(wrapLabel: true),
                  ),
                ),
              ],
            );
          },
        ),
        SizedBox(height: 8.h),
        _DashboardContentSortStrip(
          selectedOption: provider.selectedContentSort,
          onSelected: provider.selectContentSort,
        ),
      ],
    );
  }
}

class _DashboardContentSortStrip extends StatelessWidget {
  const _DashboardContentSortStrip({
    required this.selectedOption,
    required this.onSelected,
  });

  final DashboardContentSortOption selectedOption;
  final ValueChanged<DashboardContentSortOption> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('dashboard-content-sort-strip'),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (index, option)
              in DashboardContentSortOption.values.indexed) ...[
            if (index > 0) SizedBox(width: 8.w),
            _DashboardContentSortChip(
              key: ValueKey('dashboard-content-sort-${option.name}'),
              option: option,
              selected: option == selectedOption,
              onTap: () => onSelected(option),
            ),
          ],
        ],
      ),
    );
  }
}

class _DashboardContentSortChip extends StatelessWidget {
  const _DashboardContentSortChip({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final DashboardContentSortOption option;
  final bool selected;
  final VoidCallback onTap;

  static const _selectedSurface = Color(0xFFF2F3F5);
  static const _outlineColor = Color(0xFFD4D5D8);

  @override
  Widget build(BuildContext context) {
    final shape = const StadiumBorder().copyWith(
      side: BorderSide(
        color: selected ? Colors.transparent : _outlineColor,
        width: 1,
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: Material(
        color: selected ? _selectedSurface : Colors.white,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Center(
                child: Text(
                  option.label,
                  style: AppTypography.profileDisplayName.copyWith(
                    color: const Color(0xFF171717),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PerformanceTabPage extends StatelessWidget {
  const _PerformanceTabPage();

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardSummaryProvider>(
      builder: (context, provider, _) {
        final rawSummary = provider.summary;
        final summary = (rawSummary != null && !rawSummary.isSample)
            ? rawSummary
            : null;
        return ColoredBox(
          key: const ValueKey('dashboard-performance-background'),
          color: const Color(0xFFF2F3F5),
          child: ListView(
            key: const PageStorageKey('dashboard-performance'),
            children: [
              DecoratedBox(
                key: const ValueKey('dashboard-performance-panel'),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(16.r),
                    bottomRight: Radius.circular(16.r),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PerformanceHeader(provider: provider),
                    if (summary == null)
                      const _PerformanceUnavailable()
                    else ...[
                      _PerformanceMetricSelector(
                        summary: summary,
                        selectedMetric: provider.selectedPerformanceMetric,
                        onSelected: provider.selectPerformanceMetric,
                      ),
                      _PerformanceTrendSection(
                        summary: summary,
                        period: provider.period,
                        metric: provider.selectedPerformanceMetric,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(
                key: const ValueKey('dashboard-performance-section-gap'),
                height: 10.h,
              ),
              DecoratedBox(
                key: const ValueKey('dashboard-content-type-panel'),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16.r),
                    topRight: Radius.circular(16.r),
                  ),
                ),
                child: _ViewsByContentTypePanel(
                  summary: summary,
                  selectedFilter: provider.selectedInteractionFilter,
                  onFilterSelected: provider.selectInteractionFilter,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PerformanceHeader extends StatelessWidget {
  const _PerformanceHeader({required this.provider});

  final DashboardSummaryProvider provider;

  @override
  Widget build(BuildContext context) {
    final headingStyle = AppTypography.profileStatValue.copyWith(
      fontSize: 16,
      color: const Color(0xFF171717),
    );
    final periodStyle = AppTypography.dashboardPeriodSelector;
    final boldText = MediaQuery.boldTextOf(context);
    final measuredHeadingStyle = boldText
        ? headingStyle.copyWith(fontWeight: FontWeight.bold)
        : headingStyle;
    final measuredPeriodStyle = boldText
        ? periodStyle.copyWith(fontWeight: FontWeight.bold)
        : periodStyle;
    final textScaler = MediaQuery.textScalerOf(context);
    final horizontalPadding = 12.w;
    final labelChevronGap = 4.w;
    final chevronWidth = 22.r;
    final selectorGap = 12.w;

    return Padding(
      key: const ValueKey('dashboard-performance-header'),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final painter = TextPainter(
            textDirection: Directionality.of(context),
            textScaler: textScaler,
            locale: Localizations.maybeLocaleOf(context),
            maxLines: 1,
          );
          painter.text = TextSpan(
            text: 'All content',
            style: measuredHeadingStyle,
          );
          painter.layout();
          final headingWidth = painter.width.ceilToDouble();
          painter.text = TextSpan(
            text: provider.period.label,
            style: measuredPeriodStyle,
          );
          painter.layout();
          final periodLabelWidth = painter.width.ceilToDouble();
          painter.dispose();

          final periodButtonWidth = math.max(
            48.0,
            periodLabelWidth +
                labelChevronGap +
                chevronWidth +
                horizontalPadding * 2,
          );
          final singleRowFits =
              headingWidth + selectorGap + periodButtonWidth <=
              constraints.maxWidth;
          Widget performancePicker({required bool wrapLabel}) {
            return DashboardPeriodPicker(
              key: const ValueKey('dashboard-performance-period-selector'),
              period: provider.period,
              supportedPeriods: provider.supportedPeriods,
              onSelected: provider.selectPeriod,
              labelStyle: measuredPeriodStyle,
              horizontalPadding: horizontalPadding,
              wrapLabel: wrapLabel,
            );
          }

          if (singleRowFits) {
            return Row(
              key: const ValueKey('dashboard-performance-header-row'),
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text('All content', style: measuredHeadingStyle),
                ),
                SizedBox(width: selectorGap),
                performancePicker(wrapLabel: false),
              ],
            );
          }

          return Column(
            key: const ValueKey('dashboard-performance-header-stacked'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('All content', style: measuredHeadingStyle),
              SizedBox(height: 8.h),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                  child: performancePicker(wrapLabel: true),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PerformanceMetricSelector extends StatelessWidget {
  const _PerformanceMetricSelector({
    required this.summary,
    required this.selectedMetric,
    required this.onSelected,
  });

  final DashboardSummary summary;
  final DashboardPerformanceMetric selectedMetric;
  final ValueChanged<DashboardPerformanceMetric> onSelected;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(16);
    final labelStyle = AppTypography.dashboardMetricLabel;
    final valueStyle = AppTypography.dashboardMetricValue;
    final comparisonStyle = AppTypography.dashboardMetricComparison;
    final largeText = textScale > 20;
    final gap = 12.w;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showLargeCards = constraints.maxWidth < 350 || largeText;
          final cardWidth = showLargeCards
              ? math.min(300.0, constraints.maxWidth * 0.84)
              : math.min(220.0, (constraints.maxWidth - gap) / 2);

          return SingleChildScrollView(
            key: const ValueKey('dashboard-performance-metric-selector'),
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, metric)
                      in DashboardPerformanceMetric.values.indexed) ...[
                    if (index > 0) SizedBox(width: gap),
                    SizedBox(
                      width: cardWidth,
                      child: _PerformanceMetricCard(
                        key: ValueKey(
                          'dashboard-performance-metric-${metric.name}',
                        ),
                        metric: metric,
                        value: formatReelMetric(
                          summary.performanceMetricValue(metric),
                        ),
                        comparison: _performanceComparison(
                          summary.performanceMetricChange(metric),
                          summary.performanceMetricComparisonLabel(metric),
                        ),
                        labelStyle: labelStyle,
                        valueStyle: valueStyle,
                        comparisonStyle: comparisonStyle,
                        selected: metric == selectedMetric,
                        onTap: () => onSelected(metric),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PerformanceMetricCard extends StatelessWidget {
  const _PerformanceMetricCard({
    super.key,
    required this.metric,
    required this.value,
    required this.comparison,
    required this.labelStyle,
    required this.valueStyle,
    required this.comparisonStyle,
    required this.selected,
    required this.onTap,
  });

  final DashboardPerformanceMetric metric;
  final String value;
  final String? comparison;
  final TextStyle labelStyle;
  final TextStyle valueStyle;
  final TextStyle comparisonStyle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16.r);
    return Material(
      color: const Color(0xFFF2F3F5),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? const Color(0xFF171717) : Colors.transparent,
          width: 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(metric.label, style: labelStyle),
              SizedBox(height: 6.h),
              Text(value, style: valueStyle),
              if (comparison != null) ...[
                SizedBox(height: 2.h),
                Text(comparison!, style: comparisonStyle),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewsByContentTypePanel extends StatelessWidget {
  const _ViewsByContentTypePanel({
    required this.summary,
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  final DashboardSummary? summary;
  final DashboardInteractionFilter selectedFilter;
  final ValueChanged<DashboardInteractionFilter> onFilterSelected;

  static const _followersColor = AppTypography.reelChartAccentColor;
  static const _nonFollowersColor = AppTypography.reelChartSecondaryAccentColor;
  static const _trackColor = AppTypography.reelChartTrackColor;

  @override
  Widget build(BuildContext context) {
    final titleStyle = AppTypography.dashboardSummaryHeading;
    final labelStyle = AppTypography.profileDisplayName.copyWith(
      color: const Color(0xFF171717),
    );
    final countStyle = AppTypography.profileStatValue.copyWith(
      fontSize: 13,
      color: const Color(0xFF171717),
    );
    final legendStyle = AppTypography.dashboardMetricComparison;
    final rows = [
      for (final type in DashboardContentType.values)
        (type: type, data: summary?.contentTypeViewsFor(type)),
    ];
    final availableTotals = rows
        .map((row) => row.data?.total)
        .whereType<int>()
        .toList();
    final maxTotal = availableTotals.isEmpty
        ? 0
        : availableTotals.reduce(math.max);

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final countColumnWidth = _countColumnWidth(context, rows, countStyle);
          final totalsBelowTrack =
              constraints.maxWidth - countColumnWidth - 12.w < 112.w;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Views by content type', style: titleStyle),
                  ),
                  SizedBox(width: 8.w),
                  SizedBox.square(
                    key: const ValueKey('dashboard-content-type-info-slot'),
                    dimension: 48,
                    child: Center(
                      child: _DashboardInfoAssetIcon(
                        visibleDiameter: 18,
                        color: const Color(0xFF171717),
                      ),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 16.w,
                runSpacing: 8.h,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _ContentTypeLegendItem(
                    label: 'Followers',
                    color: _followersColor,
                    textStyle: legendStyle,
                  ),
                  _ContentTypeLegendItem(
                    label: 'Non-followers',
                    color: _nonFollowersColor,
                    textStyle: legendStyle,
                  ),
                ],
              ),
              for (final (index, row) in rows.indexed)
                _ContentTypeViewsRow(
                  key: ValueKey('dashboard-content-type-${row.type.name}'),
                  type: row.type,
                  data: row.data,
                  maxTotal: maxTotal,
                  countStyle: countStyle,
                  labelStyle: labelStyle,
                  countColumnWidth: countColumnWidth,
                  totalsBelowTrack: totalsBelowTrack,
                  topSpacing: index == 0 ? 16.h : 20.h,
                  followersColor: _followersColor,
                  nonFollowersColor: _nonFollowersColor,
                  trackColor: _trackColor,
                ),
              SizedBox(height: 24.h),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Interactions by content type',
                      style: titleStyle,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  SizedBox.square(
                    key: const ValueKey('dashboard-interactions-info-slot'),
                    dimension: 48,
                    child: Center(
                      child: _DashboardInfoAssetIcon(
                        visibleDiameter: 18,
                        color: const Color(0xFF171717),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              _InteractionFilterStrip(
                selectedFilter: selectedFilter,
                onFilterSelected: onFilterSelected,
              ),
              _InteractionContentTypeBreakdown(
                summary: summary,
                selectedFilter: selectedFilter,
                followersColor: _followersColor,
                nonFollowersColor: _nonFollowersColor,
                trackColor: _trackColor,
              ),
              _ProfileActivitySection(summary: summary),
            ],
          );
        },
      ),
    );
  }

  double _countColumnWidth(
    BuildContext context,
    List<({DashboardContentType type, DashboardContentTypeViews? data})> rows,
    TextStyle style,
  ) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    var widest = 0.0;
    for (final row in rows) {
      painter.text = TextSpan(
        text: formatReelMetric(row.data?.total),
        style: style,
      );
      painter.layout();
      widest = math.max(widest, painter.width);
    }
    painter.dispose();
    return math.max(40.w, widest + 2.w);
  }
}

class _ProfileActivitySection extends StatelessWidget {
  const _ProfileActivitySection({required this.summary});

  final DashboardSummary? summary;

  @override
  Widget build(BuildContext context) {
    final titleStyle = AppTypography.dashboardSummaryHeading;
    final labelStyle = AppTypography.profileDisplayName.copyWith(
      color: const Color(0xFF171717),
    );
    final valueStyle = AppTypography.profileStatValue.copyWith(
      fontSize: 14,
      color: const Color(0xFF171717),
    );
    final rows = <({String key, String label, int? value, String asset})>[
      (
        key: 'profile-visits',
        label: 'Profile visits',
        value: summary?.profileVisits,
        asset: 'assets/images/reels_screen/Profile Icon (1).png',
      ),
      (
        key: 'bio-link-taps',
        label: 'Bio link taps',
        value: summary?.bioLinkTaps,
        asset: 'assets/images/reels_screen/External Link Icon.png',
      ),
    ];
    final countColumnWidth = _countColumnWidth(context, rows, valueStyle);

    return Padding(
      padding: EdgeInsets.only(top: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Profile activity', style: titleStyle)),
              SizedBox(width: 8.w),
              SizedBox.square(
                key: const ValueKey('dashboard-profile-activity-info-slot'),
                dimension: 48,
                child: Center(
                  child: _DashboardInfoAssetIcon(
                    visibleDiameter: 18,
                    color: const Color(0xFF171717),
                  ),
                ),
              ),
            ],
          ),
          for (final row in rows)
            _ProfileActivityRow(
              key: ValueKey('dashboard-profile-activity-${row.key}'),
              id: row.key,
              label: row.label,
              value: row.value,
              asset: row.asset,
              valueColumnWidth: countColumnWidth,
              labelStyle: labelStyle,
              valueStyle: valueStyle,
              topSpacing: 16.h,
            ),
        ],
      ),
    );
  }

  double _countColumnWidth(
    BuildContext context,
    List<({String key, String label, int? value, String asset})> rows,
    TextStyle style,
  ) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    var widest = 0.0;
    for (final row in rows) {
      painter.text = TextSpan(text: formatReelMetric(row.value), style: style);
      painter.layout();
      widest = math.max(widest, painter.width);
    }
    painter.dispose();
    return math.max(48.w, widest + 2.w);
  }
}

class _ProfileActivityRow extends StatelessWidget {
  const _ProfileActivityRow({
    super.key,
    required this.id,
    required this.label,
    required this.value,
    required this.asset,
    required this.valueColumnWidth,
    required this.labelStyle,
    required this.valueStyle,
    required this.topSpacing,
  });

  final String id;
  final String label;
  final int? value;
  final String asset;
  final double valueColumnWidth;
  final TextStyle labelStyle;
  final TextStyle valueStyle;
  final double topSpacing;

  @override
  Widget build(BuildContext context) {
    final displayValue = formatReelMetric(value);
    final count = Text(
      displayValue,
      key: ValueKey('dashboard-profile-activity-count-$id'),
      textAlign: TextAlign.end,
      style: valueStyle,
      semanticsLabel: value == null
          ? '$label unavailable'
          : '${formatReelMetric(value)} $label',
    );

    return Padding(
      padding: EdgeInsets.only(top: topSpacing),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final labelWidth =
              constraints.maxWidth - 48.w - 12.w - 12.w - valueColumnWidth;
          final countBelowLabel = labelWidth < 112.w;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              DecoratedBox(
                key: ValueKey('dashboard-profile-activity-icon-circle-$id'),
                decoration: const BoxDecoration(
                  color: Color(0xFFF2F3F5),
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: 48,
                  child: Center(
                    child: Image.asset(
                      asset,
                      key: ValueKey('dashboard-profile-activity-icon-$id'),
                      // The assets' transparent borders make this a ~24dp glyph.
                      width: 32,
                      height: 32,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              if (countBelowLabel)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(label, style: labelStyle),
                      SizedBox(height: 4.h),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: count,
                      ),
                    ],
                  ),
                )
              else ...[
                Expanded(child: Text(label, style: labelStyle)),
                SizedBox(width: 12.w),
                SizedBox(
                  width: valueColumnWidth,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: count,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _InteractionFilterStrip extends StatelessWidget {
  const _InteractionFilterStrip({
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  final DashboardInteractionFilter selectedFilter;
  final ValueChanged<DashboardInteractionFilter> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('dashboard-interaction-filter-strip'),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (index, filter)
              in DashboardInteractionFilter.values.indexed) ...[
            if (index > 0) SizedBox(width: 8.w),
            _InteractionFilterChip(
              filter: filter,
              selected: filter == selectedFilter,
              onTap: () => onFilterSelected(filter),
            ),
          ],
        ],
      ),
    );
  }
}

class _InteractionFilterChip extends StatelessWidget {
  const _InteractionFilterChip({
    required this.filter,
    required this.selected,
    required this.onTap,
  });

  final DashboardInteractionFilter filter;
  final bool selected;
  final VoidCallback onTap;

  static const _foreground = Color(0xFF171717);
  static const _selectedSurface = Color(0xFFF2F3F5);
  static const _outline = Color(0xFFD8DADE);

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(999.r);
    final iconAsset = filter.iconAsset;

    return Semantics(
      key: ValueKey('dashboard-interaction-filter-${filter.name}'),
      button: true,
      selected: selected,
      label: filter.label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Material(
          color: selected ? _selectedSurface : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? Colors.transparent : _outline,
              width: 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (iconAsset != null) ...[
                    Image.asset(
                      'assets/images/reels_screen/$iconAsset',
                      width: 18.r,
                      height: 18.r,
                      fit: BoxFit.contain,
                      color: _foreground,
                      colorBlendMode: BlendMode.srcIn,
                    ),
                    SizedBox(width: 6.w),
                  ],
                  Text(
                    filter.label,
                    style: AppTypography.profileDisplayName.copyWith(
                      color: _foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InteractionContentTypeBreakdown extends StatelessWidget {
  const _InteractionContentTypeBreakdown({
    required this.summary,
    required this.selectedFilter,
    required this.followersColor,
    required this.nonFollowersColor,
    required this.trackColor,
  });

  final DashboardSummary? summary;
  final DashboardInteractionFilter selectedFilter;
  final Color followersColor;
  final Color nonFollowersColor;
  final Color trackColor;

  static const _unavailableSplitColor = Color(0xFF9A9AA3);

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final type in DashboardContentType.values)
        (type: type, data: summary?.interactionsFor(selectedFilter, type)),
    ];
    final availableTotals = rows
        .map((row) => row.data?.totalCount)
        .whereType<int>()
        .toList();
    final maxTotal = availableTotals.isEmpty
        ? 0
        : availableTotals.reduce(math.max);
    final labelStyle = AppTypography.profileDisplayName.copyWith(
      color: const Color(0xFF171717),
    );
    final countStyle = AppTypography.profileStatValue.copyWith(
      fontSize: 13,
      color: const Color(0xFF171717),
    );
    final legendStyle = AppTypography.dashboardMetricComparison;

    return Padding(
      padding: EdgeInsets.only(top: 8.h),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final countColumnWidth = _countColumnWidth(context, rows, countStyle);
          final totalsBelowTrack =
              constraints.maxWidth - countColumnWidth - 12.w < 112.w;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 16.w,
                runSpacing: 8.h,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _ContentTypeLegendItem(
                    label: 'Followers',
                    color: followersColor,
                    textStyle: legendStyle,
                    keyPrefix: 'dashboard-interaction-legend',
                  ),
                  _ContentTypeLegendItem(
                    label: 'Non-followers',
                    color: nonFollowersColor,
                    textStyle: legendStyle,
                    keyPrefix: 'dashboard-interaction-legend',
                  ),
                ],
              ),
              for (final (index, row) in rows.indexed)
                _InteractionContentTypeRow(
                  key: ValueKey(
                    'dashboard-interaction-content-type-${row.type.name}',
                  ),
                  type: row.type,
                  data: row.data,
                  maxTotal: maxTotal,
                  countStyle: countStyle,
                  labelStyle: labelStyle,
                  countColumnWidth: countColumnWidth,
                  totalsBelowTrack: totalsBelowTrack,
                  topSpacing: index == 0 ? 16.h : 20.h,
                  followersColor: followersColor,
                  nonFollowersColor: nonFollowersColor,
                  trackColor: trackColor,
                  unavailableSplitColor: _unavailableSplitColor,
                ),
            ],
          );
        },
      ),
    );
  }

  double _countColumnWidth(
    BuildContext context,
    List<
      ({DashboardContentType type, DashboardContentTypeInteractionCounts? data})
    >
    rows,
    TextStyle style,
  ) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    var widest = 0.0;
    for (final row in rows) {
      final total = row.data?.totalCount;
      painter.text = TextSpan(
        text: total == null ? '—' : formatReelViews(total),
        style: style,
      );
      painter.layout();
      widest = math.max(widest, painter.width);
    }
    painter.dispose();
    return math.max(40.w, widest + 2.w);
  }
}

class _InteractionContentTypeRow extends StatelessWidget {
  const _InteractionContentTypeRow({
    super.key,
    required this.type,
    required this.data,
    required this.maxTotal,
    required this.countStyle,
    required this.labelStyle,
    required this.countColumnWidth,
    required this.totalsBelowTrack,
    required this.topSpacing,
    required this.followersColor,
    required this.nonFollowersColor,
    required this.trackColor,
    required this.unavailableSplitColor,
  });

  final DashboardContentType type;
  final DashboardContentTypeInteractionCounts? data;
  final int maxTotal;
  final TextStyle countStyle;
  final TextStyle labelStyle;
  final double countColumnWidth;
  final bool totalsBelowTrack;
  final double topSpacing;
  final Color followersColor;
  final Color nonFollowersColor;
  final Color trackColor;
  final Color unavailableSplitColor;

  @override
  Widget build(BuildContext context) {
    final total = data?.totalCount;
    final audienceSplitUnavailable =
        total != null && total > 0 && !(data?.hasAudienceSplit ?? false);
    final count = Text(
      total == null ? '—' : formatReelViews(total),
      key: ValueKey('dashboard-interaction-count-${type.name}'),
      semanticsLabel: total == null
          ? 'Interactions for ${type.label} unavailable'
          : '${formatReelMetric(total)} interaction${total == 1 ? '' : 's'} '
                'for ${type.label}'
                '${audienceSplitUnavailable ? '; audience split unavailable' : ''}',
      textAlign: TextAlign.end,
      style: countStyle,
    );
    final track = _InteractionContentTypeTrack(
      type: type,
      data: data,
      maxTotal: maxTotal,
      followersColor: followersColor,
      nonFollowersColor: nonFollowersColor,
      trackColor: trackColor,
      unavailableSplitColor: unavailableSplitColor,
    );

    return Padding(
      padding: EdgeInsets.only(top: topSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(type.label, style: labelStyle),
          SizedBox(height: 8.h),
          if (totalsBelowTrack) ...[
            track,
            SizedBox(height: 6.h),
            Align(alignment: AlignmentDirectional.centerEnd, child: count),
          ] else
            Row(
              children: [
                Expanded(child: track),
                SizedBox(width: 12.w),
                SizedBox(width: countColumnWidth, child: count),
              ],
            ),
          if (audienceSplitUnavailable) ...[
            SizedBox(height: 6.h),
            Text(
              'Audience split unavailable',
              style: AppTypography.reelSummaryLabel,
            ),
          ],
        ],
      ),
    );
  }
}

class _InteractionContentTypeTrack extends StatelessWidget {
  const _InteractionContentTypeTrack({
    required this.type,
    required this.data,
    required this.maxTotal,
    required this.followersColor,
    required this.nonFollowersColor,
    required this.trackColor,
    required this.unavailableSplitColor,
  });

  final DashboardContentType type;
  final DashboardContentTypeInteractionCounts? data;
  final int maxTotal;
  final Color followersColor;
  final Color nonFollowersColor;
  final Color trackColor;
  final Color unavailableSplitColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      key: ValueKey('dashboard-interaction-track-${type.name}'),
      borderRadius: BorderRadius.circular(4.r),
      child: SizedBox(
        height: 10.h,
        child: ColoredBox(
          color: trackColor,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final total = data?.totalCount;
              if (total == null || total <= 0 || maxTotal <= 0) {
                return const SizedBox.expand();
              }
              final width = constraints.maxWidth;
              final fillWidth = math
                  .max(3.0, width * total / maxTotal)
                  .clamp(0.0, width)
                  .toDouble();
              final counts = data!;
              if (!counts.hasAudienceSplit) {
                return Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(
                    key: ValueKey('dashboard-interaction-neutral-${type.name}'),
                    width: fillWidth,
                    height: constraints.maxHeight,
                    child: ColoredBox(color: unavailableSplitColor),
                  ),
                );
              }
              final followers = counts.followers!;
              final nonFollowers = counts.nonFollowers!;
              final followerWidth = followers <= 0
                  ? 0.0
                  : math
                        .max(3.0, width * followers / maxTotal)
                        .clamp(0.0, width)
                        .toDouble();
              final nonFollowerWidth = nonFollowers <= 0
                  ? 0.0
                  : math
                        .max(3.0, width * nonFollowers / maxTotal)
                        .clamp(0.0, width - followerWidth)
                        .toDouble();

              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (followers > 0)
                    SizedBox(
                      key: ValueKey(
                        'dashboard-interaction-followers-${type.name}',
                      ),
                      width: followerWidth,
                      height: constraints.maxHeight,
                      child: ColoredBox(color: followersColor),
                    ),
                  if (nonFollowers > 0)
                    SizedBox(
                      key: ValueKey(
                        'dashboard-interaction-non-followers-${type.name}',
                      ),
                      width: nonFollowerWidth,
                      height: constraints.maxHeight,
                      child: ColoredBox(color: nonFollowersColor),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ContentTypeLegendItem extends StatelessWidget {
  const _ContentTypeLegendItem({
    required this.label,
    required this.color,
    required this.textStyle,
    this.keyPrefix = 'dashboard-content-type-legend',
  });

  final String label;
  final Color color;
  final TextStyle textStyle;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          key: ValueKey(
            '$keyPrefix-${label.toLowerCase().replaceAll(' ', '-')}',
          ),
          width: 8.r,
          height: 8.r,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 6.w),
        Flexible(child: Text(label, style: textStyle)),
      ],
    );
  }
}

class _ContentTypeViewsRow extends StatelessWidget {
  const _ContentTypeViewsRow({
    super.key,
    required this.type,
    required this.data,
    required this.maxTotal,
    required this.countStyle,
    required this.labelStyle,
    required this.countColumnWidth,
    required this.totalsBelowTrack,
    required this.topSpacing,
    required this.followersColor,
    required this.nonFollowersColor,
    required this.trackColor,
  });

  final DashboardContentType type;
  final DashboardContentTypeViews? data;
  final int maxTotal;
  final TextStyle countStyle;
  final TextStyle labelStyle;
  final double countColumnWidth;
  final bool totalsBelowTrack;
  final double topSpacing;
  final Color followersColor;
  final Color nonFollowersColor;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    final total = data?.total;
    final audienceSplitUnavailable =
        total != null && total > 0 && !(data?.hasAudienceSplit ?? false);
    final count = Text(
      formatReelMetric(total),
      key: ValueKey('dashboard-content-type-count-${type.name}'),
      semanticsLabel: total == null
          ? '${type.label} views unavailable'
          : '${formatReelMetric(total)} ${type.label.toLowerCase()} views',
      textAlign: TextAlign.end,
      style: countStyle,
    );
    final track = _ContentTypeTrack(
      type: type,
      data: data,
      maxTotal: maxTotal,
      followersColor: followersColor,
      nonFollowersColor: nonFollowersColor,
      trackColor: trackColor,
    );

    return Padding(
      padding: EdgeInsets.only(top: topSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(type.label, style: labelStyle),
          SizedBox(height: 8.h),
          if (totalsBelowTrack) ...[
            track,
            SizedBox(height: 6.h),
            Align(alignment: AlignmentDirectional.centerEnd, child: count),
          ] else
            Row(
              children: [
                Expanded(child: track),
                SizedBox(width: 12.w),
                SizedBox(width: countColumnWidth, child: count),
              ],
            ),
          if (audienceSplitUnavailable) ...[
            SizedBox(height: 6.h),
            Text(
              'Audience split unavailable',
              style: AppTypography.reelSummaryLabel,
            ),
          ],
        ],
      ),
    );
  }
}

class _ContentTypeTrack extends StatelessWidget {
  const _ContentTypeTrack({
    required this.type,
    required this.data,
    required this.maxTotal,
    required this.followersColor,
    required this.nonFollowersColor,
    required this.trackColor,
  });

  final DashboardContentType type;
  final DashboardContentTypeViews? data;
  final int maxTotal;
  final Color followersColor;
  final Color nonFollowersColor;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      key: ValueKey('dashboard-content-type-track-${type.name}'),
      borderRadius: BorderRadius.circular(4.r),
      child: SizedBox(
        height: 10.h,
        child: ColoredBox(
          color: trackColor,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final total = data?.total;
              if (total == null || total <= 0 || maxTotal <= 0) {
                return const SizedBox.expand();
              }
              final width = constraints.maxWidth;
              final viewsData = data!;
              if (!viewsData.hasAudienceSplit) {
                return Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(
                    key: ValueKey(
                      'dashboard-content-type-neutral-${type.name}',
                    ),
                    width: math
                        .max(3.0, width * total / maxTotal)
                        .clamp(0.0, width)
                        .toDouble(),
                    height: constraints.maxHeight,
                    child: const ColoredBox(color: Color(0xFF9A9AA3)),
                  ),
                );
              }
              final followers = viewsData.followers!;
              final nonFollowers = viewsData.nonFollowers!;
              final followerWidth = followers <= 0
                  ? 0.0
                  : math
                        .max(3.0, width * followers / maxTotal)
                        .clamp(0.0, width)
                        .toDouble();
              final nonFollowerWidth = nonFollowers <= 0
                  ? 0.0
                  : math
                        .max(3.0, width * nonFollowers / maxTotal)
                        .clamp(0.0, width - followerWidth)
                        .toDouble();
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (followers > 0)
                    SizedBox(
                      key: ValueKey(
                        'dashboard-content-type-followers-${type.name}',
                      ),
                      width: followerWidth,
                      height: constraints.maxHeight,
                      child: ColoredBox(color: followersColor),
                    ),
                  if (nonFollowers > 0)
                    SizedBox(
                      key: ValueKey(
                        'dashboard-content-type-non-followers-${type.name}',
                      ),
                      width: nonFollowerWidth,
                      height: constraints.maxHeight,
                      child: ColoredBox(color: nonFollowersColor),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PerformanceUnavailable extends StatelessWidget {
  const _PerformanceUnavailable();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Text(
        'No analytics available',
        style: AppTypography.dashboardMetricComparison,
      ),
    );
  }
}

class _PerformanceTrendSection extends StatelessWidget {
  const _PerformanceTrendSection({
    required this.summary,
    required this.period,
    required this.metric,
  });

  final DashboardSummary summary;
  final DashboardSummaryPeriod period;
  final DashboardPerformanceMetric metric;

  @override
  Widget build(BuildContext context) {
    final points = summary.performanceMetricTrend(metric);
    final allPoints = [
      for (final candidate in DashboardPerformanceMetric.values)
        ...?summary.performanceMetricTrend(candidate),
    ];
    final latestPointDate = allPoints.isEmpty
        ? null
        : allPoints
              .map((point) => point.date)
              .reduce((latest, date) => date.isAfter(latest) ? date : latest);
    DateTime? dateOnly(DateTime? date) =>
        date == null ? null : DateTime.utc(date.year, date.month, date.day);

    final end = dateOnly(summary.trendEnd ?? latestPointDate);
    final start =
        dateOnly(summary.trendStart) ??
        end?.subtract(Duration(days: period.days - 1));
    final datedPoints = points?.map((point) {
      final date = dateOnly(point.date)!;
      return (date: date, point: point);
    }).toList();
    final periodPoints = datedPoints == null || start == null || end == null
        ? const <ReelViewPoint>[]
        : datedPoints
              .where(
                (entry) =>
                    !entry.date.isBefore(start) && !entry.date.isAfter(end),
              )
              .map((entry) => entry.point)
              .toList(growable: false);

    return Padding(
      padding: EdgeInsets.only(top: 16.h, bottom: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8.w,
              runSpacing: 4.h,
              children: [
                Text(
                  '${metric.label} trend',
                  style: AppTypography.reelSummaryHeading,
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          if (periodPoints.isEmpty || start == null || end == null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                'No trend data for this period.',
                style: AppTypography.dashboardMetricComparison,
              ),
            )
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: ReelViewsChart(
                key: ValueKey(('performance-trend', metric, period)),
                points: periodPoints,
                start: start,
                end: end,
                metricLabel: metric.label,
                allowHorizontalDrag: false,
                strokeWidth: 2,
                maxDateIntervals: 2,
                semanticsLabel: '${metric.label} trend chart',
              ),
            ),
        ],
      ),
    );
  }
}

String? _performanceComparison(double? percent, String? periodLabel) {
  if (percent == null || periodLabel == null) return null;
  final prefix = percent > 0 ? '+' : '';
  return '$prefix${percent.toStringAsFixed(1)}% vs. $periodLabel';
}

class _DashboardInfoAssetIcon extends StatelessWidget {
  const _DashboardInfoAssetIcon({
    required this.visibleDiameter,
    required this.color,
  });

  static const _assetCanvas = Size(1262, 1246);
  static const _circleBounds = Size(796, 816);

  final double visibleDiameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scale =
        visibleDiameter / ((_circleBounds.width + _circleBounds.height) / 2);
    return Image.asset(
      'assets/images/reels_screen/White Information Icon Circle.png',
      width: _assetCanvas.width * scale,
      height: _assetCanvas.height * scale,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      semanticLabel: 'Information',
    );
  }
}

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  static const _foreground = Color(0xFF171717);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox.square(
                key: const ValueKey('dashboard-back-slot'),
                dimension: 48,
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).maybePop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 48,
                    height: 48,
                  ),
                  icon: Icon(Icons.arrow_back, size: 24.r, color: _foreground),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Text(
                    'Your dashboard',
                    style: AppTypography.dashboardTitle,
                  ),
                ),
              ),
              SizedBox.square(
                key: const ValueKey('dashboard-share-slot'),
                dimension: 48,
                child: Center(
                  child: Icon(
                    Icons.ios_share,
                    size: 24.r,
                    color: _foreground,
                    semanticLabel: 'Share',
                  ),
                ),
              ),
              SizedBox.square(
                key: const ValueKey('dashboard-info-slot'),
                dimension: 48,
                child: Center(
                  child: const _DashboardInfoAssetIcon(
                    visibleDiameter: 26,
                    color: _foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
