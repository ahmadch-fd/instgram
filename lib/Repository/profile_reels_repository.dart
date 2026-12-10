import '../Models/reel.dart';
import '../Models/reel_view_history.dart';

const demoProfileUsername = 'regitmatrix';

final demoProfileReels = List<Reel>.unmodifiable([
  Reel(
    id: 'big-buck-bunny-trailer',
    videoUrl: 'https://media.w3.org/2010/05/bunny/trailer.mp4',
    thumbnailUrl: 'https://media.w3.org/2010/05/bunny/poster.png',
    viewCount: 805721,
    durationSeconds: 18,
    title: 'Big Buck Bunny trailer',
    publishedAt: DateTime.utc(2026, 12, 4),
    isDemo: true,
    username: demoProfileUsername,
    audioTitle: 'Big Buck Bunny · Demo audio',
    caption: 'A little mischief from the Big Buck Bunny trailer.',
    periodMetrics: {
      7: const ReelPeriodMetrics(
        views: 320000,
        viewers: 42000,
        follows: 0,
        likes: 2150,
        comments: 9,
        shares: 480,
      ),
      30: const ReelPeriodMetrics(
        views: 805721,
        viewers: 90115,
        follows: 0,
        likes: 9152,
        comments: 26,
        shares: 2388,
      ),
      90: const ReelPeriodMetrics(
        views: 805721,
        viewers: 90115,
        follows: 0,
        likes: 9152,
        comments: 26,
        shares: 2388,
      ),
    },
    insights: ReelInsights(
      viewers: 90115,
      averageWatchTimeSeconds: 17,
      likeTimingSeries: ReelLikeTimingSeries(
        points: [
          ReelLikeTimingPoint(elapsedSeconds: 0, percentage: 0),
          ReelLikeTimingPoint(elapsedSeconds: 2, percentage: 12),
          ReelLikeTimingPoint(elapsedSeconds: 5, percentage: 29),
          ReelLikeTimingPoint(elapsedSeconds: 9, percentage: 38),
          ReelLikeTimingPoint(elapsedSeconds: 13, percentage: 55),
          ReelLikeTimingPoint(elapsedSeconds: 18, percentage: 72),
        ],
      ),
      follows: 0,
      skipRate: ReelViewImpact(
        rate: 0,
        comparison: ReelImpactComparison.higher,
      ),
      shareRate: ReelViewImpact(
        rate: 2,
        comparison: ReelImpactComparison.higher,
      ),
      likeRate: ReelViewImpact(
        rate: 4.5,
        comparison: ReelImpactComparison.lower,
      ),
      saveRate: ReelViewImpact(
        rate: 0.4,
        comparison: ReelImpactComparison.higher,
      ),
      repostRate: ReelViewImpact(
        rate: 0,
        comparison: ReelImpactComparison.lower,
      ),
      commentRate: ReelViewImpact(
        rate: 0,
        comparison: ReelImpactComparison.lower,
      ),
      audienceBreakdown: ReelAudienceBreakdown(
        followers: 58,
        nonFollowers: 42,
        total: 100,
      ),
      audienceDetailsState: ReelAudienceDetailsState.withheldForLowInteractions,
      viewSources: [ReelViewSource(label: 'Profile', percentage: 100)],
      viewHistory: ReelViewHistory(
        all: _series([
          (0, 0),
          (1, 337218),
          (3, 580000),
          (6, 770000),
          (10, 805721),
        ]),
        followers: _series([
          (0, 0),
          (1, 41218),
          (3, 71000),
          (6, 89000),
          (10, 91421),
        ]),
        nonFollowers: _series([
          (0, 0),
          (1, 296000),
          (3, 509000),
          (6, 681000),
          (10, 714300),
        ]),
      ),
    ),
    metrics: ReelMetrics(
      likes: 9152,
      comments: 26,
      reposts: 64,
      shares: 2388,
      saves: 366,
    ),
  ),
  Reel(
    id: 'sintel-trailer',
    videoUrl: 'https://media.w3.org/2010/05/sintel/trailer.mp4',
    thumbnailUrl: 'https://media.w3.org/2010/05/sintel/poster.png',
    viewCount: 937218,
    durationSeconds: 22,
    title: 'Sintel trailer',
    publishedAt: DateTime.utc(2026, 11, 30),
    isDemo: true,
    username: demoProfileUsername,
    audioTitle: 'Sintel · Demo audio',
    caption: 'A quiet moment in the mountains from the Sintel trailer.',
    periodMetrics: {
      7: const ReelPeriodMetrics(
        views: 410000,
        viewers: 51000,
        follows: 3,
        likes: 2880,
        comments: 13,
        shares: 720,
      ),
      30: const ReelPeriodMetrics(
        views: 937218,
        viewers: 104232,
        follows: 12,
        likes: 10482,
        comments: 43,
        shares: 2716,
      ),
      90: const ReelPeriodMetrics(
        views: 937218,
        viewers: 104232,
        follows: 12,
        likes: 10482,
        comments: 43,
        shares: 2716,
      ),
    },
    insights: ReelInsights(
      viewers: 104232,
      averageWatchTimeSeconds: 21,
      likeTimingSeries: ReelLikeTimingSeries(
        points: [
          ReelLikeTimingPoint(elapsedSeconds: 0, percentage: 3),
          ReelLikeTimingPoint(elapsedSeconds: 4, percentage: 18),
          ReelLikeTimingPoint(elapsedSeconds: 8, percentage: 25),
          ReelLikeTimingPoint(elapsedSeconds: 13, percentage: 39),
          ReelLikeTimingPoint(elapsedSeconds: 18, percentage: 48),
          ReelLikeTimingPoint(elapsedSeconds: 22, percentage: 61),
        ],
      ),
      follows: 12,
      skipRate: ReelViewImpact(
        rate: 1.8,
        comparison: ReelImpactComparison.lower,
      ),
      shareRate: ReelViewImpact(
        rate: 2.8,
        comparison: ReelImpactComparison.higher,
      ),
      likeRate: ReelViewImpact(
        rate: 5.3,
        comparison: ReelImpactComparison.lower,
      ),
      saveRate: ReelViewImpact(
        rate: 0.5,
        comparison: ReelImpactComparison.higher,
      ),
      repostRate: ReelViewImpact(
        rate: 0.1,
        comparison: ReelImpactComparison.higher,
      ),
      commentRate: ReelViewImpact(
        rate: 0.2,
        comparison: ReelImpactComparison.lower,
      ),
      audienceBreakdown: ReelAudienceBreakdown(
        followers: 62,
        nonFollowers: 38,
        total: 100,
      ),
      audienceDetailsState: ReelAudienceDetailsState.available,
      audienceDemographics: {
        ReelAudienceCategory.age: const [
          ReelAudienceDemographic(label: '25-34', percentage: 40.2),
          ReelAudienceDemographic(label: '45-54', percentage: 8.9),
          ReelAudienceDemographic(label: '13-17', percentage: 2.1),
          ReelAudienceDemographic(label: '35-44', percentage: 24.7),
          ReelAudienceDemographic(label: '18-24', percentage: 21.3),
          ReelAudienceDemographic(label: '55-64', percentage: 2.1),
          ReelAudienceDemographic(label: '65+', percentage: 0.7),
        ],
        ReelAudienceCategory.country: const [
          ReelAudienceDemographic(label: 'India', percentage: 25.7),
          ReelAudienceDemographic(label: 'Türkiye', percentage: 1.8),
          ReelAudienceDemographic(label: 'United States', percentage: 44.1),
          ReelAudienceDemographic(label: 'Indonesia', percentage: 3.1),
          ReelAudienceDemographic(label: 'Brazil', percentage: 12.7),
        ],
        ReelAudienceCategory.gender: const [
          ReelAudienceDemographic(label: 'Women', percentage: 61.2),
          ReelAudienceDemographic(label: 'Men', percentage: 37.8),
          ReelAudienceDemographic(label: 'Unspecified', percentage: 1),
        ],
      },
      viewSources: [
        ReelViewSource(label: 'Reels tab', percentage: 70),
        ReelViewSource(label: 'Profile', percentage: 20),
        ReelViewSource(label: 'Explore', percentage: 10),
      ],
      viewHistory: ReelViewHistory(
        followers: _series([
          (10, 718),
          (5, 39200),
          (0, 0),
          (2, 68700),
          (8, 1600),
        ], dailyIncrements: true),
        nonFollowers: _series([
          (0, 0),
          (2, 420000),
          (5, 690000),
          (8, 813000),
          (10, 827000),
        ]),
      ),
    ),
    metrics: ReelMetrics(
      likes: 10482,
      comments: 43,
      reposts: 79,
      shares: 2716,
      saves: 512,
    ),
  ),
  Reel(
    id: 'w3c-sample-clip',
    videoUrl: 'https://media.w3.org/2010/05/video/movie_300.mp4',
    thumbnailUrl: 'https://media.w3.org/2010/05/video/poster.png',
    viewCount: 1100000,
    durationSeconds: 10,
    title: 'W3C sample clip',
    publishedAt: DateTime.utc(2026, 11, 25),
    isDemo: true,
    username: demoProfileUsername,
    audioTitle: 'W3C sample · Demo audio',
    caption: 'A sample clip from the W3C media collection.',
    periodMetrics: {
      7: const ReelPeriodMetrics(
        views: 560000,
        viewers: 63000,
        follows: 1,
        likes: 3940,
        comments: 22,
        shares: 1010,
      ),
      30: const ReelPeriodMetrics(
        views: 1100000,
        viewers: 126540,
        follows: 4,
        likes: 12906,
        comments: 58,
        shares: 3124,
      ),
      90: const ReelPeriodMetrics(
        views: 1100000,
        viewers: 126540,
        follows: 4,
        likes: 12906,
        comments: 58,
        shares: 3124,
      ),
    },
    insights: ReelInsights(
      viewers: 126540,
      averageWatchTimeSeconds: 14,
      follows: 4,
      skipRate: ReelViewImpact(
        rate: 0.3,
        comparison: ReelImpactComparison.lower,
      ),
      shareRate: ReelViewImpact(
        rate: 3.2,
        comparison: ReelImpactComparison.higher,
      ),
      likeRate: ReelViewImpact(
        rate: 4.2,
        comparison: ReelImpactComparison.lower,
      ),
      saveRate: ReelViewImpact(
        rate: 0.6,
        comparison: ReelImpactComparison.higher,
      ),
      repostRate: ReelViewImpact(
        rate: 0.2,
        comparison: ReelImpactComparison.lower,
      ),
      commentRate: ReelViewImpact(
        rate: 0.1,
        comparison: ReelImpactComparison.lower,
      ),
      audienceBreakdown: ReelAudienceBreakdown(
        followers: 0,
        nonFollowers: 100,
        total: 100,
      ),
      audienceDetailsState: ReelAudienceDetailsState.available,
      audienceDemographics: {
        ReelAudienceCategory.age: const [
          ReelAudienceDemographic(label: '13-17', percentage: 5.4),
          ReelAudienceDemographic(label: '18-24', percentage: 28.6),
          ReelAudienceDemographic(label: '25-34', percentage: 35.2),
          ReelAudienceDemographic(label: '35-44', percentage: 19.8),
          ReelAudienceDemographic(label: '45-54', percentage: 8.1),
          ReelAudienceDemographic(label: '55-64', percentage: 2.1),
          ReelAudienceDemographic(label: '65+', percentage: 0.8),
        ],
        ReelAudienceCategory.country: const [
          ReelAudienceDemographic(label: 'United Kingdom', percentage: 31.4),
          ReelAudienceDemographic(label: 'United States', percentage: 24.6),
          ReelAudienceDemographic(label: 'Canada', percentage: 16.8),
          ReelAudienceDemographic(label: 'Germany', percentage: 8.2),
          ReelAudienceDemographic(label: 'France', percentage: 5.4),
        ],
        ReelAudienceCategory.gender: const [
          ReelAudienceDemographic(label: 'Men', percentage: 52.3),
          ReelAudienceDemographic(label: 'Women', percentage: 46.5),
          ReelAudienceDemographic(label: 'Unspecified', percentage: 1.2),
        ],
      },
      viewSources: [
        ReelViewSource(label: 'Reels tab', percentage: 55),
        ReelViewSource(label: 'Profile', percentage: 35),
        ReelViewSource(label: 'Explore', percentage: 10),
      ],
      viewHistory: ReelViewHistory(
        all: _series([(0, 0), (2, 283000), (5, 771000), (10, 1100000)]),
        nonFollowers: _series([(0, 0), (2, 252000), (5, 688000), (10, 975000)]),
      ),
    ),
    metrics: ReelMetrics(
      likes: 12906,
      comments: 58,
      reposts: 101,
      shares: 3124,
      saves: 608,
    ),
  ),
]);

ReelViewSeries _series(
  List<(int, int)> samples, {
  bool dailyIncrements = false,
}) {
  return ReelViewSeries(
    [
      for (final (day, views) in samples)
        ReelViewPoint(DateTime.utc(2026, 11, 25 + day), views),
    ],
    dailyIncrements: dailyIncrements,
    isComplete: true,
  );
}
