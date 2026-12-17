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
    this.audioFilePath,
    this.audioArtist,
    this.audioCoverPath,
    this.audioDurationMs,
    this.audioStartPositionMs = 0,
    this.musicVolume = 1.0,
    this.originalVideoVolume = 1.0,
    this.avatarAsset,
    this.artworkAsset,
    this.isDemo = false,
    this.metrics = const ReelMetrics(),
    this.insights = const ReelInsights(),
    this.periodMetrics = const {},
  });

  factory Reel.fromJson(Map<String, dynamic> json) {
    final rawPeriodMetrics = json['periodMetrics'];
    final parsedPeriodMetrics = <int, ReelPeriodMetrics>{};
    if (rawPeriodMetrics is Map) {
      for (final entry in rawPeriodMetrics.entries) {
        final days = int.tryParse(entry.key.toString());
        if (days != null && entry.value is Map<String, dynamic>) {
          parsedPeriodMetrics[days] = ReelPeriodMetrics.fromJson(
            entry.value as Map<String, dynamic>,
          );
        }
      }
    }
    return Reel(
      id: json['id'] as String,
      videoUrl: json['videoUrl'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String,
      viewCount: json['viewCount'] as int,
      durationSeconds: json['durationSeconds'] as int?,
      title: json['title'] as String?,
      publishedAt: json['publishedAt'] == null
          ? null
          : DateTime.parse(json['publishedAt'] as String).toUtc(),
      username: json['username'] as String?,
      caption: json['caption'] as String?,
      audioTitle: json['audioTitle'] as String?,
      audioFilePath: json['audioFilePath'] as String?,
      audioArtist: json['audioArtist'] as String?,
      audioCoverPath: json['audioCoverPath'] as String?,
      audioDurationMs: (json['audioDurationMs'] as num?)?.toInt(),
      audioStartPositionMs:
          (json['audioStartPositionMs'] as num?)?.toInt() ?? 0,
      musicVolume: ((json['musicVolume'] as num?)?.toDouble() ?? 1.0).clamp(
        0.0,
        1.0,
      ),
      originalVideoVolume:
          ((json['originalVideoVolume'] as num?)?.toDouble() ?? 1.0).clamp(
            0.0,
            1.0,
          ),
      avatarAsset: json['avatarAsset'] as String?,
      artworkAsset: json['artworkAsset'] as String?,
      isDemo: json['isDemo'] as bool? ?? false,
      metrics: json['metrics'] is Map<String, dynamic>
          ? ReelMetrics.fromJson(json['metrics'] as Map<String, dynamic>)
          : const ReelMetrics(),
      insights: json['insights'] is Map<String, dynamic>
          ? ReelInsights.fromJson(json['insights'] as Map<String, dynamic>)
          : const ReelInsights(),
      periodMetrics: parsedPeriodMetrics,
    );
  }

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
  final String? audioFilePath;
  final String? audioArtist;
  final String? audioCoverPath;
  final int? audioDurationMs;
  final int audioStartPositionMs;
  final double musicVolume;
  final double originalVideoVolume;
  final String? avatarAsset;
  final String? artworkAsset;
  final bool isDemo;
  final ReelMetrics metrics;
  final ReelInsights insights;
  final Map<int, ReelPeriodMetrics> periodMetrics;

  ReelPeriodMetrics? metricsForPeriod(int days) => periodMetrics[days];

  bool get hasCustomAudio =>
      audioFilePath != null && audioFilePath!.trim().isNotEmpty;

  Duration? get audioDuration =>
      audioDurationMs == null ? null : Duration(milliseconds: audioDurationMs!);

  Duration get audioStartPosition =>
      Duration(milliseconds: audioStartPositionMs);

  String? get resolvedAudioCoverPath {
    final cover = audioCoverPath?.trim();
    if (cover != null && cover.isNotEmpty) return cover;
    final legacy = artworkAsset?.trim();
    if (legacy != null && legacy.isNotEmpty) return legacy;
    return null;
  }

  String get resolvedAudioLabel {
    final title = audioTitle?.trim();
    final artist = audioArtist?.trim();
    if (title != null &&
        title.isNotEmpty &&
        artist != null &&
        artist.isNotEmpty) {
      return '$title · $artist';
    }
    if (title != null && title.isNotEmpty) return title;
    if (artist != null && artist.isNotEmpty) return artist;
    return 'Original audio';
  }

  Reel copyWith({
    String? id,
    String? videoUrl,
    String? thumbnailUrl,
    int? viewCount,
    Object? durationSeconds = _unset,
    Object? title = _unset,
    Object? publishedAt = _unset,
    Object? username = _unset,
    Object? caption = _unset,
    Object? audioTitle = _unset,
    Object? audioFilePath = _unset,
    Object? audioArtist = _unset,
    Object? audioCoverPath = _unset,
    Object? audioDurationMs = _unset,
    int? audioStartPositionMs,
    double? musicVolume,
    double? originalVideoVolume,
    Object? avatarAsset = _unset,
    Object? artworkAsset = _unset,
    bool? isDemo,
    ReelMetrics? metrics,
    ReelInsights? insights,
    Map<int, ReelPeriodMetrics>? periodMetrics,
  }) => Reel(
    id: id ?? this.id,
    videoUrl: videoUrl ?? this.videoUrl,
    thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
    viewCount: viewCount ?? this.viewCount,
    durationSeconds: identical(durationSeconds, _unset)
        ? this.durationSeconds
        : durationSeconds as int?,
    title: identical(title, _unset) ? this.title : title as String?,
    publishedAt: identical(publishedAt, _unset)
        ? this.publishedAt
        : publishedAt as DateTime?,
    username: identical(username, _unset) ? this.username : username as String?,
    caption: identical(caption, _unset) ? this.caption : caption as String?,
    audioTitle: identical(audioTitle, _unset)
        ? this.audioTitle
        : audioTitle as String?,
    audioFilePath: identical(audioFilePath, _unset)
        ? this.audioFilePath
        : audioFilePath as String?,
    audioArtist: identical(audioArtist, _unset)
        ? this.audioArtist
        : audioArtist as String?,
    audioCoverPath: identical(audioCoverPath, _unset)
        ? this.audioCoverPath
        : audioCoverPath as String?,
    audioDurationMs: identical(audioDurationMs, _unset)
        ? this.audioDurationMs
        : audioDurationMs as int?,
    audioStartPositionMs: audioStartPositionMs ?? this.audioStartPositionMs,
    musicVolume: (musicVolume ?? this.musicVolume).clamp(0.0, 1.0),
    originalVideoVolume: (originalVideoVolume ?? this.originalVideoVolume)
        .clamp(0.0, 1.0),
    avatarAsset: identical(avatarAsset, _unset)
        ? this.avatarAsset
        : avatarAsset as String?,
    artworkAsset: identical(artworkAsset, _unset)
        ? this.artworkAsset
        : artworkAsset as String?,
    isDemo: isDemo ?? this.isDemo,
    metrics: metrics ?? this.metrics,
    insights: insights ?? this.insights,
    periodMetrics: periodMetrics ?? this.periodMetrics,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'videoUrl': videoUrl,
    'thumbnailUrl': thumbnailUrl,
    'viewCount': viewCount,
    'durationSeconds': durationSeconds,
    'title': title,
    'publishedAt': publishedAt?.toUtc().toIso8601String(),
    'username': username,
    'caption': caption,
    'audioTitle': audioTitle,
    'audioFilePath': audioFilePath,
    'audioArtist': audioArtist,
    'audioCoverPath': audioCoverPath,
    'audioDurationMs': audioDurationMs,
    'audioStartPositionMs': audioStartPositionMs,
    'musicVolume': musicVolume,
    'originalVideoVolume': originalVideoVolume,
    'avatarAsset': avatarAsset,
    'artworkAsset': artworkAsset,
    'isDemo': isDemo,
    'metrics': metrics.toJson(),
    'insights': insights.toJson(),
    'periodMetrics': {
      for (final entry in periodMetrics.entries)
        entry.key.toString(): entry.value.toJson(),
    },
  };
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

  factory ReelPeriodMetrics.fromJson(Map<String, dynamic> json) =>
      ReelPeriodMetrics(
        views: json['views'] as int?,
        viewers: json['viewers'] as int?,
        follows: json['follows'] as int?,
        likes: json['likes'] as int?,
        comments: json['comments'] as int?,
        shares: json['shares'] as int?,
      );

  final int? views;
  final int? viewers;
  final int? follows;
  final int? likes;
  final int? comments;
  final int? shares;

  ReelPeriodMetrics copyWith({
    Object? views = _unset,
    Object? viewers = _unset,
    Object? follows = _unset,
    Object? likes = _unset,
    Object? comments = _unset,
    Object? shares = _unset,
  }) => ReelPeriodMetrics(
    views: identical(views, _unset) ? this.views : views as int?,
    viewers: identical(viewers, _unset) ? this.viewers : viewers as int?,
    follows: identical(follows, _unset) ? this.follows : follows as int?,
    likes: identical(likes, _unset) ? this.likes : likes as int?,
    comments: identical(comments, _unset) ? this.comments : comments as int?,
    shares: identical(shares, _unset) ? this.shares : shares as int?,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'views': views,
    'viewers': viewers,
    'follows': follows,
    'likes': likes,
    'comments': comments,
    'shares': shares,
  };
}

final class ReelRetentionPoint {
  const ReelRetentionPoint({required this.second, required this.percentage});

  factory ReelRetentionPoint.fromJson(Map<String, dynamic> json) =>
      ReelRetentionPoint(
        second: (json['second'] as num).toDouble(),
        percentage: (json['percentage'] as num).toDouble(),
      );

  final double second;
  final double percentage;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'second': second,
    'percentage': percentage,
  };
}

final class ReelInsights {
  const ReelInsights({
    this.viewers,
    this.averageWatchTimeSeconds,
    this.likeTimingSeries,
    this.retentionSeries,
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

  factory ReelInsights.fromJson(Map<String, dynamic> json) {
    final demographics =
        <ReelAudienceCategory, List<ReelAudienceDemographic>>{};
    final rawDemographics = json['audienceDemographics'];
    if (rawDemographics is Map) {
      for (final category in ReelAudienceCategory.values) {
        final rawList = rawDemographics[category.name];
        if (rawList is List) {
          demographics[category] = [
            for (final item in rawList)
              if (item is Map<String, dynamic>)
                ReelAudienceDemographic.fromJson(item),
          ];
        }
      }
    }
    final stateName = json['audienceDetailsState'] as String?;
    final detailsState = ReelAudienceDetailsState.values
        .where((s) => s.name == stateName)
        .firstOrNull;
    return ReelInsights(
      viewers: json['viewers'] as int?,
      averageWatchTimeSeconds: json['averageWatchTimeSeconds'] as int?,
      likeTimingSeries: json['likeTimingSeries'] is Map<String, dynamic>
          ? ReelLikeTimingSeries.fromJson(
              json['likeTimingSeries'] as Map<String, dynamic>,
            )
          : null,
      retentionSeries: json['retentionSeries'] is List
          ? [
              for (final item in json['retentionSeries'] as List)
                if (item is Map<String, dynamic>)
                  ReelRetentionPoint.fromJson(item),
            ]
          : null,
      follows: json['follows'] as int?,
      viewHistory: json['viewHistory'] is Map<String, dynamic>
          ? ReelViewHistory.fromJson(
              json['viewHistory'] as Map<String, dynamic>,
            )
          : null,
      skipRate: json['skipRate'] is Map<String, dynamic>
          ? ReelViewImpact.fromJson(json['skipRate'] as Map<String, dynamic>)
          : null,
      shareRate: json['shareRate'] is Map<String, dynamic>
          ? ReelViewImpact.fromJson(json['shareRate'] as Map<String, dynamic>)
          : null,
      likeRate: json['likeRate'] is Map<String, dynamic>
          ? ReelViewImpact.fromJson(json['likeRate'] as Map<String, dynamic>)
          : null,
      saveRate: json['saveRate'] is Map<String, dynamic>
          ? ReelViewImpact.fromJson(json['saveRate'] as Map<String, dynamic>)
          : null,
      repostRate: json['repostRate'] is Map<String, dynamic>
          ? ReelViewImpact.fromJson(json['repostRate'] as Map<String, dynamic>)
          : null,
      commentRate: json['commentRate'] is Map<String, dynamic>
          ? ReelViewImpact.fromJson(json['commentRate'] as Map<String, dynamic>)
          : null,
      viewSources: json['viewSources'] is List
          ? [
              for (final item in json['viewSources'] as List)
                if (item is Map<String, dynamic>) ReelViewSource.fromJson(item),
            ]
          : null,
      audienceBreakdown: json['audienceBreakdown'] is Map<String, dynamic>
          ? ReelAudienceBreakdown.fromJson(
              json['audienceBreakdown'] as Map<String, dynamic>,
            )
          : null,
      audienceDetailsState:
          detailsState ?? ReelAudienceDetailsState.unavailable,
      audienceDemographics: demographics,
    );
  }

  final int? viewers;
  final int? averageWatchTimeSeconds;
  final ReelLikeTimingSeries? likeTimingSeries;
  final List<ReelRetentionPoint>? retentionSeries;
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

  ReelInsights copyWith({
    Object? viewers = _unset,
    Object? averageWatchTimeSeconds = _unset,
    Object? likeTimingSeries = _unset,
    Object? retentionSeries = _unset,
    Object? follows = _unset,
    Object? viewHistory = _unset,
    Object? skipRate = _unset,
    Object? shareRate = _unset,
    Object? likeRate = _unset,
    Object? saveRate = _unset,
    Object? repostRate = _unset,
    Object? commentRate = _unset,
    Object? viewSources = _unset,
    Object? audienceBreakdown = _unset,
    Object? audienceDetailsState = _unset,
    Map<ReelAudienceCategory, List<ReelAudienceDemographic>>?
    audienceDemographics,
  }) => ReelInsights(
    viewers: identical(viewers, _unset) ? this.viewers : viewers as int?,
    averageWatchTimeSeconds: identical(averageWatchTimeSeconds, _unset)
        ? this.averageWatchTimeSeconds
        : averageWatchTimeSeconds as int?,
    likeTimingSeries: identical(likeTimingSeries, _unset)
        ? this.likeTimingSeries
        : likeTimingSeries as ReelLikeTimingSeries?,
    retentionSeries: identical(retentionSeries, _unset)
        ? this.retentionSeries
        : retentionSeries as List<ReelRetentionPoint>?,
    follows: identical(follows, _unset) ? this.follows : follows as int?,
    viewHistory: identical(viewHistory, _unset)
        ? this.viewHistory
        : viewHistory as ReelViewHistory?,
    skipRate: identical(skipRate, _unset)
        ? this.skipRate
        : skipRate as ReelViewImpact?,
    shareRate: identical(shareRate, _unset)
        ? this.shareRate
        : shareRate as ReelViewImpact?,
    likeRate: identical(likeRate, _unset)
        ? this.likeRate
        : likeRate as ReelViewImpact?,
    saveRate: identical(saveRate, _unset)
        ? this.saveRate
        : saveRate as ReelViewImpact?,
    repostRate: identical(repostRate, _unset)
        ? this.repostRate
        : repostRate as ReelViewImpact?,
    commentRate: identical(commentRate, _unset)
        ? this.commentRate
        : commentRate as ReelViewImpact?,
    viewSources: identical(viewSources, _unset)
        ? this.viewSources
        : viewSources as List<ReelViewSource>?,
    audienceBreakdown: identical(audienceBreakdown, _unset)
        ? this.audienceBreakdown
        : audienceBreakdown as ReelAudienceBreakdown?,
    audienceDetailsState: identical(audienceDetailsState, _unset)
        ? this.audienceDetailsState
        : audienceDetailsState as ReelAudienceDetailsState?,
    audienceDemographics: audienceDemographics ?? this.audienceDemographics,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'viewers': viewers,
    'averageWatchTimeSeconds': averageWatchTimeSeconds,
    'likeTimingSeries': likeTimingSeries?.toJson(),
    'retentionSeries': retentionSeries == null
        ? null
        : [for (final p in retentionSeries!) p.toJson()],
    'follows': follows,
    'viewHistory': viewHistory?.toJson(),
    'skipRate': skipRate?.toJson(),
    'shareRate': shareRate?.toJson(),
    'likeRate': likeRate?.toJson(),
    'saveRate': saveRate?.toJson(),
    'repostRate': repostRate?.toJson(),
    'commentRate': commentRate?.toJson(),
    'viewSources': viewSources == null
        ? null
        : [for (final s in viewSources!) s.toJson()],
    'audienceBreakdown': audienceBreakdown?.toJson(),
    'audienceDetailsState': audienceDetailsState?.name,
    'audienceDemographics': {
      for (final entry in audienceDemographics.entries)
        entry.key.name: [for (final d in entry.value) d.toJson()],
    },
  };
}

final class ReelLikeTimingPoint {
  const ReelLikeTimingPoint({
    required this.elapsedSeconds,
    required this.percentage,
  });

  factory ReelLikeTimingPoint.fromJson(Map<String, dynamic> json) =>
      ReelLikeTimingPoint(
        elapsedSeconds: (json['elapsedSeconds'] as num).toDouble(),
        percentage: (json['percentage'] as num).toDouble(),
      );

  final double elapsedSeconds;
  final double percentage;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'elapsedSeconds': elapsedSeconds,
    'percentage': percentage,
  };
}

enum ReelLikeTimingSeriesType { share, cumulative }

final class ReelLikeTimingSeries {
  const ReelLikeTimingSeries({required this.points, this.seriesType});

  factory ReelLikeTimingSeries.fromJson(Map<String, dynamic> json) {
    final typeName = json['seriesType'] as String?;
    return ReelLikeTimingSeries(
      points: [
        for (final item in (json['points'] as List? ?? const []))
          if (item is Map<String, dynamic>) ReelLikeTimingPoint.fromJson(item),
      ],
      seriesType: ReelLikeTimingSeriesType.values
          .where((t) => t.name == typeName)
          .firstOrNull,
    );
  }

  final List<ReelLikeTimingPoint> points;
  final ReelLikeTimingSeriesType? seriesType;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'points': [for (final p in points) p.toJson()],
    if (seriesType != null) 'seriesType': seriesType!.name,
  };
}

final class ReelAudienceBreakdown {
  const ReelAudienceBreakdown({
    required this.followers,
    required this.nonFollowers,
    required this.total,
  });

  factory ReelAudienceBreakdown.fromJson(Map<String, dynamic> json) =>
      ReelAudienceBreakdown(
        followers: json['followers'] as int,
        nonFollowers: json['nonFollowers'] as int,
        total: json['total'] as int,
      );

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

  Map<String, dynamic> toJson() => <String, dynamic>{
    'followers': followers,
    'nonFollowers': nonFollowers,
    'total': total,
  };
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

  factory ReelAudienceDemographic.fromJson(Map<String, dynamic> json) =>
      ReelAudienceDemographic(
        label: json['label'] as String,
        percentage: (json['percentage'] as num).toDouble(),
      );

  final String label;
  final double percentage;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'label': label,
    'percentage': percentage,
  };
}

final class ReelViewSource {
  const ReelViewSource({required this.label, required this.percentage});

  factory ReelViewSource.fromJson(Map<String, dynamic> json) => ReelViewSource(
    label: json['label'] as String,
    percentage: (json['percentage'] as num).toDouble(),
  );

  final String label;
  final double percentage;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'label': label,
    'percentage': percentage,
  };
}

enum ReelImpactComparison { higher, lower }

final class ReelViewImpact {
  const ReelViewImpact({this.rate, this.comparison});

  factory ReelViewImpact.fromJson(Map<String, dynamic> json) {
    final compName = json['comparison'] as String?;
    return ReelViewImpact(
      rate: (json['rate'] as num?)?.toDouble(),
      comparison: ReelImpactComparison.values
          .where((c) => c.name == compName)
          .firstOrNull,
    );
  }

  final double? rate;
  final ReelImpactComparison? comparison;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'rate': rate,
    'comparison': comparison?.name,
  };
}

final class ReelMetrics {
  const ReelMetrics({
    this.likes,
    this.comments,
    this.reposts,
    this.shares,
    this.saves,
  });

  factory ReelMetrics.fromJson(Map<String, dynamic> json) => ReelMetrics(
    likes: json['likes'] as int?,
    comments: json['comments'] as int?,
    reposts: json['reposts'] as int?,
    shares: json['shares'] as int?,
    saves: json['saves'] as int?,
  );

  final int? likes;
  final int? comments;
  final int? reposts;
  final int? shares;
  final int? saves;

  ReelMetrics copyWith({
    Object? likes = _unset,
    Object? comments = _unset,
    Object? reposts = _unset,
    Object? shares = _unset,
    Object? saves = _unset,
  }) => ReelMetrics(
    likes: identical(likes, _unset) ? this.likes : likes as int?,
    comments: identical(comments, _unset) ? this.comments : comments as int?,
    reposts: identical(reposts, _unset) ? this.reposts : reposts as int?,
    shares: identical(shares, _unset) ? this.shares : shares as int?,
    saves: identical(saves, _unset) ? this.saves : saves as int?,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'likes': likes,
    'comments': comments,
    'reposts': reposts,
    'shares': shares,
    'saves': saves,
  };
}

const _unset = Object();
