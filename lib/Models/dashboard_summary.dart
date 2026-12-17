import 'reel_view_history.dart';
import 'reel.dart';

enum DashboardSummaryPeriod {
  sevenDays('7 days', 7),
  thirtyDays('30 days', 30),
  ninetyDays('90 days', 90);

  const DashboardSummaryPeriod(this.label, this.days);

  final String label;
  final int days;
}

enum DashboardPerformanceMetric {
  views('Views'),
  viewers('Viewers'),
  followerViews('Follower views'),
  nonFollowerViews('Non-follower views');

  const DashboardPerformanceMetric(this.label);

  final String label;
}

enum DashboardContentType {
  reels('Reels'),
  stories('Stories'),
  posts('Posts'),
  liveVideos('Live videos');

  const DashboardContentType(this.label);

  final String label;
}

enum DashboardContentFilter {
  allContent('All content'),
  reels('Reels', DashboardContentType.reels),
  stories('Stories', DashboardContentType.stories),
  posts('Posts', DashboardContentType.posts),
  liveVideos('Live videos', DashboardContentType.liveVideos);

  const DashboardContentFilter(this.label, [this.contentType]);

  final String label;
  final DashboardContentType? contentType;
}

enum DashboardContentSortOption {
  latest('Latest'),
  views('Views'),
  viewers('Viewers'),
  follows('Follows');

  const DashboardContentSortOption(this.label);

  final String label;
}

enum DashboardInteractionFilter {
  all('All'),
  likes('Likes', '03_heart.png'),
  comments('Comments', '04_comment.png'),
  reposts('Reposts', '05_repost.png'),
  shares('Shares', '06_send.png'),
  saves('Saves', '07_bookmark.png');

  const DashboardInteractionFilter(this.label, [this.iconAsset]);

  final String label;
  final String? iconAsset;
}

final class DashboardContentTypeViews {
  const DashboardContentTypeViews({
    int? total,
    this.followers,
    this.nonFollowers,
    // ignore: prefer_initializing_formals
  }) : _total = total;

  final int? _total;
  final int? followers;
  final int? nonFollowers;

  bool get hasAudienceSplit => followers != null && nonFollowers != null;

  int? get total {
    if (_total != null) return _total;
    if (!hasAudienceSplit) return null;
    return followers! + nonFollowers!;
  }
}

final class DashboardContentTypeInteractionCounts {
  const DashboardContentTypeInteractionCounts({
    this.total,
    this.followers,
    this.nonFollowers,
  });

  final int? total;
  final int? followers;
  final int? nonFollowers;

  bool get hasAudienceSplit => followers != null && nonFollowers != null;

  int? get totalCount {
    if (total != null) return total;
    if (!hasAudienceSplit) return null;
    return followers! + nonFollowers!;
  }
}

final class DashboardSummary {
  const DashboardSummary({
    this.views,
    this.viewers,
    this.followerViews,
    this.nonFollowerViews,
    this.viewersTrend,
    this.followerViewsTrend,
    this.nonFollowerViewsTrend,
    this.trendStart,
    this.trendEnd,
    this.contentTypeViews = const {},
    this.interactionsByContentType = const {},
    this.followers,
    this.accountAudienceBreakdown,
    this.accountAudienceDetailsState = ReelAudienceDetailsState.unavailable,
    this.accountAudienceDemographics = const {},
    this.accountAudienceCities = const [],
    this.accountAudienceAgeGenderSplits = const {},
    this.followersTrend,
    this.netFollowers,
    this.profileVisits,
    this.bioLinkTaps,
    this.viewsChangePercent,
    this.viewsComparisonLabel,
    this.viewersChangePercent,
    this.viewersComparisonLabel,
    this.followerViewsChangePercent,
    this.followerViewsComparisonLabel,
    this.nonFollowerViewsChangePercent,
    this.nonFollowerViewsComparisonLabel,
    this.followersChangePercent,
    this.followersComparisonLabel,
    this.viewsTrend,
    this.isSample = false,
  });

  final int? views;
  final int? viewers;
  final int? followerViews;
  final int? nonFollowerViews;
  final List<ReelViewPoint>? viewersTrend;
  final List<ReelViewPoint>? followerViewsTrend;
  final List<ReelViewPoint>? nonFollowerViewsTrend;
  final DateTime? trendStart;
  final DateTime? trendEnd;
  final Map<DashboardContentType, DashboardContentTypeViews> contentTypeViews;
  final Map<
    DashboardInteractionFilter,
    Map<DashboardContentType, DashboardContentTypeInteractionCounts>
  >
  interactionsByContentType;
  final int? followers;
  final ReelAudienceBreakdown? accountAudienceBreakdown;
  final ReelAudienceDetailsState accountAudienceDetailsState;
  final Map<ReelAudienceCategory, List<ReelAudienceDemographic>>
  accountAudienceDemographics;
  final List<ReelAudienceDemographic> accountAudienceCities;
  final Map<String, ({double women, double men})>
  accountAudienceAgeGenderSplits;
  final List<ReelViewPoint>? followersTrend;
  final int? netFollowers;
  final int? profileVisits;
  final int? bioLinkTaps;
  final double? viewsChangePercent;
  final String? viewsComparisonLabel;
  final double? viewersChangePercent;
  final String? viewersComparisonLabel;
  final double? followerViewsChangePercent;
  final String? followerViewsComparisonLabel;
  final double? nonFollowerViewsChangePercent;
  final String? nonFollowerViewsComparisonLabel;
  final double? followersChangePercent;
  final String? followersComparisonLabel;
  final List<ReelViewPoint>? viewsTrend;
  final bool isSample;

  List<ReelViewPoint>? performanceMetricTrend(
    DashboardPerformanceMetric metric,
  ) => switch (metric) {
    DashboardPerformanceMetric.views => viewsTrend,
    DashboardPerformanceMetric.viewers => viewersTrend,
    DashboardPerformanceMetric.followerViews => followerViewsTrend,
    DashboardPerformanceMetric.nonFollowerViews => nonFollowerViewsTrend,
  };

  int? performanceMetricValue(DashboardPerformanceMetric metric) =>
      switch (metric) {
        DashboardPerformanceMetric.views => views,
        DashboardPerformanceMetric.viewers => viewers,
        DashboardPerformanceMetric.followerViews => followerViews,
        DashboardPerformanceMetric.nonFollowerViews => nonFollowerViews,
      };

  double? performanceMetricChange(DashboardPerformanceMetric metric) =>
      switch (metric) {
        DashboardPerformanceMetric.views => viewsChangePercent,
        DashboardPerformanceMetric.viewers => viewersChangePercent,
        DashboardPerformanceMetric.followerViews => followerViewsChangePercent,
        DashboardPerformanceMetric.nonFollowerViews =>
          nonFollowerViewsChangePercent,
      };

  String? performanceMetricComparisonLabel(DashboardPerformanceMetric metric) =>
      switch (metric) {
        DashboardPerformanceMetric.views => viewsComparisonLabel,
        DashboardPerformanceMetric.viewers => viewersComparisonLabel,
        DashboardPerformanceMetric.followerViews =>
          followerViewsComparisonLabel,
        DashboardPerformanceMetric.nonFollowerViews =>
          nonFollowerViewsComparisonLabel,
      };

  DashboardContentTypeViews? contentTypeViewsFor(DashboardContentType type) =>
      contentTypeViews[type];

  DashboardContentTypeInteractionCounts? interactionsFor(
    DashboardInteractionFilter filter,
    DashboardContentType type,
  ) => interactionsByContentType[filter]?[type];
}
