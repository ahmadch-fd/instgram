import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../Models/reel.dart';
import '../../Repository/profile_reels_repository.dart';
import '../../Res/app_typography.dart';
import '../../Res/reel_formatters.dart';
import 'widgets/reel_asset_icon.dart';
import 'widgets/reel_audience_section.dart';
import 'widgets/reel_engagement_section.dart';
import 'widgets/reel_insights_summary.dart';
import 'widgets/reel_view_impacts.dart';
import 'widgets/reel_views_over_time.dart';
import 'widgets/reel_view_sources_section.dart';
import 'widgets/reel_watch_duration_section.dart';

enum ReelInsightsEntryMode { dashboard, viewer }

class ReelInsightsScreen extends StatefulWidget {
  const ReelInsightsScreen({
    super.key,
    required this.reel,
    this.reelId,
    this.entryMode = ReelInsightsEntryMode.dashboard,
  });

  final Reel reel;
  final String? reelId;
  final ReelInsightsEntryMode entryMode;

  @override
  State<ReelInsightsScreen> createState() => _ReelInsightsScreenState();
}

class _ReelInsightsScreenState extends State<ReelInsightsScreen> {
  static const _tabs = ['Overview', 'Engagement', 'Audience'];

  var _overviewFilter = ReelAudienceFilter.all;
  var _audienceCategory = ReelAudienceCategory.country;
  late final List<Reel> _stripReels;
  late final ScrollController _stripController;
  late int _selectedIndex;
  late Reel _selectedReel;
  var _programmaticStripScroll = false;

  @override
  void initState() {
    super.initState();
    final initialIndex = demoProfileReels.indexWhere(
      (reel) => reel.id == (widget.reelId ?? widget.reel.id),
    );
    if (initialIndex < 0) {
      _stripReels = [widget.reel, ...demoProfileReels];
      _selectedIndex = 0;
    } else {
      _stripReels = demoProfileReels;
      _selectedIndex = initialIndex;
    }
    _selectedReel = widget.reel;
    _stripController = ScrollController()..addListener(_handleStripScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _centerSelectedReel();
    });
  }

  @override
  void dispose() {
    _stripController
      ..removeListener(_handleStripScroll)
      ..dispose();
    super.dispose();
  }

  double get _stripItemExtent => 120.w;

  void _handleStripScroll() {
    if (_programmaticStripScroll || !_stripController.hasClients) return;
    final centeredIndex = (_stripController.offset / _stripItemExtent)
        .round()
        .clamp(0, _stripReels.length - 1)
        .toInt();
    if (centeredIndex != _selectedIndex) {
      setState(() {
        _selectedIndex = centeredIndex;
        _selectedReel = _stripReels[centeredIndex];
      });
    }
  }

  void _selectReel(int index) {
    if (index < 0 || index >= _stripReels.length) return;
    if (index != _selectedIndex) {
      setState(() {
        _selectedIndex = index;
        _selectedReel = _stripReels[index];
      });
    }
    _centerSelectedReel(animate: true);
  }

  void _handleStripScrollEnd() {
    if (_programmaticStripScroll) return;
    _handleStripScroll();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_programmaticStripScroll) {
        _centerSelectedReel(animate: true);
      }
    });
  }

  void _centerSelectedReel({bool animate = false}) {
    if (!_stripController.hasClients) return;
    final position = _stripController.position;
    final target = (_selectedIndex * _stripItemExtent)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    if (animate) {
      _programmaticStripScroll = true;
      _stripController
          .animateTo(
            target,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          )
          .whenComplete(() {
            if (!mounted) return;
            _programmaticStripScroll = false;
            _handleStripScroll();
          });
    } else {
      _stripController.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reel = _selectedReel;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: DefaultTabController(
            length: _tabs.length,
            child: NestedScrollView(
              headerSliverBuilder: (context, _) => [
                SliverToBoxAdapter(
                  child: _InsightsHeader(entryMode: widget.entryMode),
                ),
                SliverPadding(
                  padding: const EdgeInsets.only(top: 16),
                  sliver: SliverToBoxAdapter(
                    child: widget.entryMode == ReelInsightsEntryMode.viewer
                        ? _SingleReelPreview(reel: reel)
                        : _InsightsReelStrip(
                            reels: _stripReels,
                            selectedIndex: _selectedIndex,
                            controller: _stripController,
                            onSelected: _selectReel,
                            onScrollEnd: _handleStripScrollEnd,
                          ),
                  ),
                ),
                SliverToBoxAdapter(child: _InsightsEngagement(reel: reel)),
              ],
              body: LayoutBuilder(
                builder: (context, constraints) => Column(
                  children: [
                    // NestedScrollView can expose only a sliver of the body
                    // while the shared content scrolls past the viewport.
                    ClipRect(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: constraints.maxHeight,
                        ),
                        child: const _InsightsTabs(labels: _tabs),
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          for (final label in _tabs)
                            _InsightsTabPage(
                              reel: reel,
                              label: label,
                              audienceCategory: _audienceCategory,
                              onAudienceCategoryChanged: (category) {
                                setState(() => _audienceCategory = category);
                              },
                              overview: label == 'Overview'
                                  ? ReelViewsOverTime(
                                      reel: reel,
                                      filter: _overviewFilter,
                                      onFilterChanged: (filter) {
                                        setState(
                                          () => _overviewFilter = filter,
                                        );
                                      },
                                    )
                                  : null,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InsightsTabs extends StatelessWidget {
  const _InsightsTabs({required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.profileDisplayName;
    const horizontalPadding = 8.0;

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

        final scrollable =
            constraints.maxWidth / labels.length <
            widestLabel + 2 * horizontalPadding;
        return TabBar(
          isScrollable: scrollable,
          tabAlignment: scrollable ? TabAlignment.start : TabAlignment.fill,
          labelStyle: style,
          unselectedLabelStyle: style,
          labelColor: style.color,
          unselectedLabelColor: const Color(0xFF626262),
          labelPadding: const EdgeInsets.symmetric(
            horizontal: horizontalPadding,
          ),
          indicatorSize: TabBarIndicatorSize.label,
          indicatorColor: style.color,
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

class _InsightsTabPage extends StatelessWidget {
  const _InsightsTabPage({
    required this.reel,
    required this.label,
    required this.audienceCategory,
    required this.onAudienceCategoryChanged,
    this.overview,
  });

  final Reel reel;
  final String label;
  final ReelAudienceCategory audienceCategory;
  final ValueChanged<ReelAudienceCategory> onAudienceCategoryChanged;
  final ReelViewsOverTime? overview;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: PageStorageKey((reel.id, label)),
      padding: EdgeInsets.fromLTRB(
        16,
        24,
        16,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        if (overview case final viewsOverTime?) ...[
          ReelInsightsSummary(reel: reel),
          const SizedBox(height: 24),
          viewsOverTime,
          const SizedBox(height: 24),
          ReelViewImpacts(reel: reel),
          const SizedBox(height: 24),
          ReelWatchDurationSection(reel: reel),
          const SizedBox(height: 24),
          ReelViewSourcesSection(reel: reel),
        ] else if (label == 'Engagement')
          ReelEngagementSection(reel: reel)
        else if (label == 'Audience')
          ReelAudienceSection(
            reel: reel,
            selectedCategory: audienceCategory,
            onCategoryChanged: onAudienceCategoryChanged,
          )
        else
          Text(
            'No additional ${label.toLowerCase()} data for this reel.',
            style: AppTypography.profileStatLabel,
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}

class _InsightsEngagement extends StatelessWidget {
  const _InsightsEngagement({required this.reel});

  final Reel reel;

  @override
  Widget build(BuildContext context) {
    final metrics = reel.metrics;
    final style = AppTypography.reelInsightsMetric;
    final iconSize = 24.r;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 20, 16.w, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (icon, label, count) in [
            (ReelIcon.heart, 'likes', metrics.likes),
            (ReelIcon.comment, 'comments', metrics.comments),
            (ReelIcon.repost, 'reposts', metrics.reposts),
            (ReelIcon.send, 'shares', metrics.shares),
            (ReelIcon.bookmark, 'saves', metrics.saves),
          ])
            Expanded(
              child: Semantics(
                label: count == null
                    ? '$label unavailable'
                    : '${formatReelMetric(count)} $label',
                excludeSemantics: true,
                child: Column(
                  children: [
                    SizedBox.square(
                      dimension: iconSize,
                      child: Center(
                        child: ReelAssetIcon(
                          icon,
                          scale:
                              24 /
                              math.max(icon.ink.width, icon.ink.height) *
                              icon.ink.width /
                              icon.width,
                          color: style.color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      count == null ? '—' : formatReelViews(count),
                      style: style,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InsightsReelStrip extends StatelessWidget {
  const _InsightsReelStrip({
    required this.reels,
    required this.selectedIndex,
    required this.controller,
    required this.onSelected,
    required this.onScrollEnd,
  });

  static const _playBadgeAsset =
      'assets/images/reels_screen/White Rounded Rectangle with Black Play Triangle.png';

  final List<Reel> reels;
  final int selectedIndex;
  final ScrollController controller;
  final ValueChanged<int> onSelected;
  final VoidCallback onScrollEnd;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemExtent = 120.w;
        final sidePadding = math
            .max(0.0, (constraints.maxWidth - itemExtent) / 2)
            .toDouble();
        return SizedBox(
          height: 160.h,
          child: NotificationListener<ScrollEndNotification>(
            onNotification: (_) {
              onScrollEnd();
              return false;
            },
            child: ListView.builder(
              key: const ValueKey('insights-reel-strip'),
              controller: controller,
              scrollDirection: Axis.horizontal,
              itemExtent: itemExtent,
              padding: EdgeInsets.symmetric(horizontal: sidePadding),
              itemCount: reels.length,
              itemBuilder: (context, index) {
                final reel = reels[index];
                final selected = index == selectedIndex;
                return SizedBox(
                  key: ValueKey('insights-reel-cell-${reel.id}'),
                  width: itemExtent,
                  child: Center(
                    child: Semantics(
                      button: true,
                      selected: selected,
                      label: 'Select reel ${index + 1}',
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          key: ValueKey('insights-reel-select-${reel.id}'),
                          onTap: () => onSelected(index),
                          borderRadius: BorderRadius.circular(8.r),
                          child: AnimatedContainer(
                            key: ValueKey('insights-reel-card-${reel.id}'),
                            duration: const Duration(milliseconds: 160),
                            curve: Curves.easeOut,
                            width: selected ? 112.w : 96.w,
                            height: selected ? 148.h : 132.h,
                            padding: EdgeInsets.all(selected ? 1.5 : 0),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF2F3F6),
                              borderRadius: BorderRadius.circular(8.r),
                              border: selected
                                  ? Border.all(
                                      color: const Color(0xFFBFC1C5),
                                      width: 1.5,
                                    )
                                  : null,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(7.r),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.network(
                                    reel.thumbnailUrl,
                                    key: ValueKey(
                                      'insights-reel-image-${reel.id}',
                                    ),
                                    fit: BoxFit.cover,
                                    alignment: Alignment.center,
                                    frameBuilder: (context, image, frame, _) =>
                                        frame == null
                                        ? const ColoredBox(
                                            color: Color(0xFFF2F3F6),
                                          )
                                        : image,
                                    errorBuilder: (_, _, _) => ColoredBox(
                                      color: const Color(0xFFF2F3F6),
                                      child: Center(
                                        child: Icon(
                                          key: ValueKey(
                                            'insights-reel-image-fallback-${reel.id}',
                                          ),
                                          Icons.image_not_supported_outlined,
                                          color: const Color(0xFF626262),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 5,
                                    bottom: 5,
                                    child: Image.asset(
                                      key: ValueKey(
                                        'insights-reel-play-badge-${reel.id}',
                                      ),
                                      _playBadgeAsset,
                                      width: 14,
                                      height: 17,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _InsightsHeader extends StatelessWidget {
  const _InsightsHeader({required this.entryMode});

  final ReelInsightsEntryMode entryMode;
  static const _slotSize = 48.0;
  static const _tabOptions = ['Overview', 'Engagement', 'Audience'];

  @override
  Widget build(BuildContext context) {
    final isViewerEntry = entryMode == ReelInsightsEntryMode.viewer;
    final titleStyle = AppTypography.reelInsightsTitle.copyWith(
      fontSize: isViewerEntry ? 18 : 22,
      color: const Color(0xFF171717),
    );
    return ColoredBox(
      key: const ValueKey('reel-insights-header'),
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            key: const ValueKey('reel-insights-toolbar'),
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox.square(
                    dimension: _slotSize,
                    child: IconButton(
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).maybePop(),
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.arrow_back,
                        size: 24,
                        color: Color(0xFF171717),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      isViewerEntry ? 'Reel insights' : 'Insights',
                      style: titleStyle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isViewerEntry) ...[
                    SizedBox.square(
                      dimension: _slotSize,
                      child: IconButton(
                        key: const ValueKey('reel-insights-trend-action'),
                        tooltip: 'Overview',
                        onPressed: () =>
                            DefaultTabController.of(context).animateTo(0),
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.trending_up_rounded,
                          size: 24,
                          color: Color(0xFF171717),
                        ),
                      ),
                    ),
                    SizedBox.square(
                      dimension: _slotSize,
                      child: PopupMenuButton<String>(
                        key: const ValueKey('reel-insights-more-action'),
                        tooltip: 'More options',
                        icon: const Icon(
                          Icons.more_vert,
                          size: 24,
                          color: Color(0xFF171717),
                        ),
                        onSelected: (label) {
                          final index = _tabOptions.indexOf(label);
                          if (index >= 0) {
                            DefaultTabController.of(context).animateTo(index);
                          }
                        },
                        itemBuilder: (context) => [
                          for (final label in _tabOptions)
                            PopupMenuItem(value: label, child: Text(label)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const ColoredBox(
            key: ValueKey('reel-insights-toolbar-divider'),
            color: Color(0xFFEDEDED),
            child: SizedBox(height: 1, width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _SingleReelPreview extends StatelessWidget {
  const _SingleReelPreview({required this.reel});

  final Reel reel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: constraints.maxWidth,
        child: FractionallySizedBox(
          widthFactor: 0.76,
          child: AspectRatio(
            key: const ValueKey('reel-insights-single-preview'),
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Image.network(
                reel.thumbnailUrl,
                key: ValueKey('reel-insights-single-preview-image-${reel.id}'),
                fit: BoxFit.cover,
                alignment: Alignment.center,
                semanticLabel: 'Reel preview',
                frameBuilder: (context, image, frame, _) => frame == null
                    ? const ColoredBox(color: Color(0xFFF2F3F6))
                    : image,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: Color(0xFFF2F3F6),
                  child: Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: Color(0xFF626262),
                      semanticLabel: 'Reel preview unavailable',
                    ),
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
