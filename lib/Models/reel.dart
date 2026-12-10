import 'reel_view_history.dart';

final class Reel {
  const Reel({
    required this.id,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.viewCount,
    this.durationSeconds,
    this.title,
    this.publishedAt,
    this.username,
    this.caption,
    this.audioTitle,
    this.avatarAsset,
    this.artworkAsset,
    this.isDemo = false,
    this.metrics = const ReelMetrics(),
    this.insights = const ReelInsights(),
    this.periodMetrics = const {},
  });

  final String id;
  final String videoUrl;
  final String thumbnailUrl;
  final int viewCount;
  final int? durationSeconds;
  final String? title;
  final DateTime? publishedAt;
  final String? username;
  final String? caption;
  final String? audioTitle;
  final String? avatarAsset;
  final String? artworkAsset;
  final bool isDemo;
  final ReelMetrics metrics;
  final ReelInsights insights;
  final Map<int, ReelPeriodMetrics> periodMetrics;

  ReelPeriodMetrics? metricsForPeriod(int days) => periodMetrics[days];
}

final class ReelPeriodMetrics {
  const ReelPeriodMetrics({
    this.views,
    this.viewers,
    this.follows,
    this.likes,
    this.comments,
    this.shares,
  });

  final int? views;
  final int? viewers;
  final int? follows;
  final int? likes;
  final int? comments;
  final int? shares;
}

final class ReelInsights {
  const ReelInsights({
    this.viewers,
    this.averageWatchTimeSeconds,
    this.likeTimingSeries,
    this.follows,
    this.viewHistory,
    this.skipRate,
    this.shareRate,
    this.likeRate,
    this.saveRate,
    this.repostRate,
    this.commentRate,
    this.viewSources,
    this.audienceBreakdown,
    this.audienceDetailsState = ReelAudienceDetailsState.unavailable,
    this.audienceDemographics = const {},
  });

  final int? viewers;
  final int? averageWatchTimeSeconds;
  final ReelLikeTimingSeries? likeTimingSeries;
  final int? follows;
  final ReelViewHistory? viewHistory;
  final ReelViewImpact? skipRate;
  final ReelViewImpact? shareRate;
  final ReelViewImpact? likeRate;
  final ReelViewImpact? saveRate;
  final ReelViewImpact? repostRate;
  final ReelViewImpact? commentRate;
  final List<ReelViewSource>? viewSources;
  final ReelAudienceBreakdown? audienceBreakdown;
  final ReelAudienceDetailsState? audienceDetailsState;
  final Map<ReelAudienceCategory, List<ReelAudienceDemographic>>
  audienceDemographics;
}

final class ReelLikeTimingPoint {
  const ReelLikeTimingPoint({
    required this.elapsedSeconds,
    required this.percentage,
  });

  final double elapsedSeconds;
  final double percentage;
}

final class ReelLikeTimingSeries {
  const ReelLikeTimingSeries({required this.points});

  final List<ReelLikeTimingPoint> points;
}

final class ReelAudienceBreakdown {
  const ReelAudienceBreakdown({
    required this.followers,
    required this.nonFollowers,
    required this.total,
  });

  final int followers;
  final int nonFollowers;
  final int total;

  bool get isComplete =>
      total > 0 &&
      followers >= 0 &&
      nonFollowers >= 0 &&
      followers + nonFollowers == total;

  double? get followersPercentage =>
      isComplete ? followers * 100 / total : null;

  double? get nonFollowersPercentage =>
      isComplete ? nonFollowers * 100 / total : null;
}

enum ReelAudienceDetailsState {
  available,
  withheldForLowInteractions,
  unavailable,
}

enum ReelAudienceCategory {
  age('Age'),
  country('Country'),
  gender('Gender');

  const ReelAudienceCategory(this.label);

  final String label;
}

final class ReelAudienceDemographic {
  const ReelAudienceDemographic({
    required this.label,
    required this.percentage,
  });

  final String label;
  final double percentage;
}

final class ReelViewSource {
  const ReelViewSource({required this.label, required this.percentage});

  final String label;
  final double percentage;
}

enum ReelImpactComparison { higher, lower }

final class ReelViewImpact {
  const ReelViewImpact({this.rate, this.comparison});

  final double? rate;
  final ReelImpactComparison? comparison;
}

final class ReelMetrics {
  const ReelMetrics({
    this.likes,
    this.comments,
    this.reposts,
    this.shares,
    this.saves,
  });

  final int? likes;
  final int? comments;
  final int? reposts;
  final int? shares;
  final int? saves;
}
