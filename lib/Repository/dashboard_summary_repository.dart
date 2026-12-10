import '../Models/dashboard_summary.dart';
import '../Models/reel.dart';
import '../Models/reel_view_history.dart';

final class DashboardSummaryRepository {
  DashboardSummaryRepository(Map<DashboardSummaryPeriod, DashboardSummary> data)
    : _data = Map.unmodifiable(data);

  factory DashboardSummaryRepository.demo() {
    final end = DateTime.utc(2026, 12, 5);
    return DashboardSummaryRepository({
      DashboardSummaryPeriod.sevenDays: DashboardSummary(
        views: 616420,
        viewers: 48261,
        followerViews: 1832,
        nonFollowerViews: 1107,
        viewersTrend: _trend(end, 6, const [
          6100,
          7200,
          5200,
          9300,
          8000,
          7900,
          4560,
        ]),
        followerViewsTrend: _trend(end, 6, const [
          220,
          280,
          190,
          360,
          240,
          310,
          270,
        ]),
        nonFollowerViewsTrend: _trend(end, 6, const [
          90,
          130,
          80,
          170,
          100,
          150,
          120,
        ]),
        trendStart: end.subtract(const Duration(days: 6)),
        trendEnd: end,
        contentTypeViews: const {
          DashboardContentType.reels: DashboardContentTypeViews(
            followers: 320,
            nonFollowers: 201,
          ),
          DashboardContentType.stories: DashboardContentTypeViews(
            followers: 130,
            nonFollowers: 2,
          ),
          DashboardContentType.posts: DashboardContentTypeViews(
            followers: 0,
            nonFollowers: 0,
          ),
          DashboardContentType.liveVideos: DashboardContentTypeViews(
            followers: 0,
            nonFollowers: 0,
          ),
        },
        interactionsByContentType: _sampleInteractionBreakdown(
          totals: const {
            DashboardInteractionFilter.all: {
              DashboardContentType.reels: 24200,
              DashboardContentType.stories: 1,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.likes: {
              DashboardContentType.reels: 11800,
              DashboardContentType.stories: 1,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.comments: {
              DashboardContentType.reels: 1040,
              DashboardContentType.stories: 0,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.reposts: {
              DashboardContentType.reels: 280,
              DashboardContentType.stories: 0,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.shares: {
              DashboardContentType.reels: 1410,
              DashboardContentType.stories: 0,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.saves: {
              DashboardContentType.reels: 690,
              DashboardContentType.stories: 0,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
          },
        ),
        followers: 2391,
        accountAudienceBreakdown: const ReelAudienceBreakdown(
          followers: 697,
          nonFollowers: 303,
          total: 1000,
        ),
        accountAudienceDetailsState: ReelAudienceDetailsState.available,
        accountAudienceDemographics: const {
          ReelAudienceCategory.age: [
            ReelAudienceDemographic(label: '18-24', percentage: 19.8),
            ReelAudienceDemographic(label: '25-34', percentage: 40.2),
            ReelAudienceDemographic(label: '35-44', percentage: 25.1),
            ReelAudienceDemographic(label: '45-54', percentage: 9.7),
            ReelAudienceDemographic(label: '55+', percentage: 5.2),
          ],
          ReelAudienceCategory.country: [
            ReelAudienceDemographic(label: 'United States', percentage: 44.1),
            ReelAudienceDemographic(label: 'India', percentage: 18.6),
            ReelAudienceDemographic(label: 'Brazil', percentage: 10.3),
            ReelAudienceDemographic(label: 'United Kingdom', percentage: 8.9),
            ReelAudienceDemographic(label: 'Mexico', percentage: 7.2),
          ],
          ReelAudienceCategory.gender: [
            ReelAudienceDemographic(label: 'Women', percentage: 59.4),
            ReelAudienceDemographic(label: 'Men', percentage: 38.8),
            ReelAudienceDemographic(label: 'Unspecified', percentage: 1.8),
          ],
        },
        netFollowers: 18,
        profileVisits: 17,
        bioLinkTaps: 0,
        viewsChangePercent: 14.2,
        viewsComparisonLabel: 'Nov 28',
        viewersChangePercent: 8.6,
        viewersComparisonLabel: 'Nov 28',
        followerViewsChangePercent: 12.4,
        followerViewsComparisonLabel: 'Nov 28',
        nonFollowerViewsChangePercent: 15.1,
        nonFollowerViewsComparisonLabel: 'Nov 28',
        followersChangePercent: 1.4,
        followersComparisonLabel: 'Nov 28',
        viewsTrend: _trend(end, 6, const [
          42000,
          68000,
          51000,
          124000,
          85000,
          102000,
          144420,
        ]),
        isSample: true,
      ),
      DashboardSummaryPeriod.thirtyDays: DashboardSummary(
        views: 1889968,
        viewers: 156838,
        followerViews: 953,
        nonFollowerViews: 228,
        viewersTrend: _sampleSeries(
          end,
          days: 30,
          baseline: 4100,
          variation: 570,
          peaks: const {20: 18700},
        ),
        followerViewsTrend: _sampleSeries(
          end,
          days: 30,
          baseline: 40,
          variation: 20,
          peaks: const {20: 480},
        ),
        nonFollowerViewsTrend: _sampleSeries(
          end,
          days: 30,
          baseline: 15,
          variation: 10,
          peaks: const {20: 210},
        ),
        trendStart: end.subtract(const Duration(days: 29)),
        trendEnd: end,
        contentTypeViews: const {
          DashboardContentType.reels: DashboardContentTypeViews(
            followers: 620,
            nonFollowers: 298,
          ),
          DashboardContentType.stories: DashboardContentTypeViews(
            followers: 250,
            nonFollowers: 13,
          ),
          DashboardContentType.posts: DashboardContentTypeViews(
            followers: 0,
            nonFollowers: 0,
          ),
          DashboardContentType.liveVideos: DashboardContentTypeViews(
            followers: 0,
            nonFollowers: 0,
          ),
        },
        interactionsByContentType: _sampleInteractionBreakdown(
          totals: const {
            DashboardInteractionFilter.all: {
              DashboardContentType.reels: 106000,
              DashboardContentType.stories: 1,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.likes: {
              DashboardContentType.reels: 51800,
              DashboardContentType.stories: 1,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.comments: {
              DashboardContentType.reels: 4620,
              DashboardContentType.stories: 0,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.reposts: {
              DashboardContentType.reels: 1280,
              DashboardContentType.stories: 0,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.shares: {
              DashboardContentType.reels: 5840,
              DashboardContentType.stories: 0,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.saves: {
              DashboardContentType.reels: 3360,
              DashboardContentType.stories: 0,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
          },
          followerTotals: const {
            DashboardInteractionFilter.all: {
              DashboardContentType.reels: 105000,
            },
          },
        ),
        followers: 2417,
        accountAudienceBreakdown: const ReelAudienceBreakdown(
          followers: 632,
          nonFollowers: 368,
          total: 1000,
        ),
        accountAudienceDetailsState: ReelAudienceDetailsState.available,
        accountAudienceDemographics: const {
          ReelAudienceCategory.age: [
            ReelAudienceDemographic(label: '18-24', percentage: 18.4),
            ReelAudienceDemographic(label: '25-34', percentage: 39.6),
            ReelAudienceDemographic(label: '35-44', percentage: 26.3),
            ReelAudienceDemographic(label: '45-54', percentage: 10.1),
            ReelAudienceDemographic(label: '55+', percentage: 5.6),
          ],
          ReelAudienceCategory.country: [
            ReelAudienceDemographic(label: 'United States', percentage: 42.8),
            ReelAudienceDemographic(label: 'India', percentage: 20.1),
            ReelAudienceDemographic(label: 'Brazil', percentage: 10.6),
            ReelAudienceDemographic(label: 'United Kingdom', percentage: 8.2),
            ReelAudienceDemographic(label: 'Mexico', percentage: 6.8),
          ],
          ReelAudienceCategory.gender: [
            ReelAudienceDemographic(label: 'Women', percentage: 58.2),
            ReelAudienceDemographic(label: 'Men', percentage: 40.1),
            ReelAudienceDemographic(label: 'Unspecified', percentage: 1.7),
          ],
        },
        netFollowers: -140,
        profileVisits: 73,
        bioLinkTaps: 0,
        viewsChangePercent: -49.5,
        viewsComparisonLabel: 'Nov 5',
        viewersChangePercent: -91.5,
        viewersComparisonLabel: 'Nov 5',
        followerViewsChangePercent: -97.6,
        followerViewsComparisonLabel: 'Nov 5',
        nonFollowerViewsChangePercent: -100,
        nonFollowerViewsComparisonLabel: 'Nov 5',
        followersChangePercent: -5.5,
        followersComparisonLabel: 'Nov 5',
        viewsTrend: _trend(end, 29, _thirtyDayViews()),
        isSample: true,
      ),
      DashboardSummaryPeriod.ninetyDays: DashboardSummary(
        views: 5421800,
        viewers: 438512,
        followerViews: 6842,
        nonFollowerViews: 1726,
        viewersTrend: _sampleSeries(
          end,
          days: 90,
          baseline: 4000,
          variation: 900,
          peaks: const {66: 21800},
        ),
        followerViewsTrend: _sampleSeries(
          end,
          days: 90,
          baseline: 100,
          variation: 45,
          peaks: const {66: 940},
        ),
        nonFollowerViewsTrend: _sampleSeries(
          end,
          days: 90,
          baseline: 20,
          variation: 12,
          peaks: const {66: 410},
        ),
        trendStart: end.subtract(const Duration(days: 89)),
        trendEnd: end,
        contentTypeViews: const {
          DashboardContentType.reels: DashboardContentTypeViews(
            followers: 4820,
            nonFollowers: 2130,
          ),
          DashboardContentType.stories: DashboardContentTypeViews(
            followers: 1700,
            nonFollowers: 315,
          ),
          DashboardContentType.posts: DashboardContentTypeViews(
            followers: 550,
            nonFollowers: 235,
          ),
          DashboardContentType.liveVideos: DashboardContentTypeViews(
            followers: 0,
            nonFollowers: 0,
          ),
        },
        interactionsByContentType: _sampleInteractionBreakdown(
          totals: const {
            DashboardInteractionFilter.all: {
              DashboardContentType.reels: 294000,
              DashboardContentType.stories: 14,
              DashboardContentType.posts: 3,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.likes: {
              DashboardContentType.reels: 142000,
              DashboardContentType.stories: 10,
              DashboardContentType.posts: 2,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.comments: {
              DashboardContentType.reels: 12800,
              DashboardContentType.stories: 2,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.reposts: {
              DashboardContentType.reels: 3620,
              DashboardContentType.stories: 1,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.shares: {
              DashboardContentType.reels: 16100,
              DashboardContentType.stories: 3,
              DashboardContentType.posts: 1,
              DashboardContentType.liveVideos: 0,
            },
            DashboardInteractionFilter.saves: {
              DashboardContentType.reels: 9840,
              DashboardContentType.stories: 2,
              DashboardContentType.posts: 0,
              DashboardContentType.liveVideos: 0,
            },
          },
        ),
        followers: 2417,
        accountAudienceBreakdown: const ReelAudienceBreakdown(
          followers: 584,
          nonFollowers: 416,
          total: 1000,
        ),
        accountAudienceDetailsState: ReelAudienceDetailsState.available,
        accountAudienceDemographics: const {
          ReelAudienceCategory.age: [
            ReelAudienceDemographic(label: '18-24', percentage: 17.1),
            ReelAudienceDemographic(label: '25-34', percentage: 38.5),
            ReelAudienceDemographic(label: '35-44', percentage: 27.1),
            ReelAudienceDemographic(label: '45-54', percentage: 11.0),
            ReelAudienceDemographic(label: '55+', percentage: 6.3),
          ],
          ReelAudienceCategory.country: [
            ReelAudienceDemographic(label: 'United States', percentage: 40.3),
            ReelAudienceDemographic(label: 'India', percentage: 21.7),
            ReelAudienceDemographic(label: 'Brazil', percentage: 11.2),
            ReelAudienceDemographic(label: 'United Kingdom', percentage: 7.8),
            ReelAudienceDemographic(label: 'Mexico', percentage: 6.4),
          ],
          ReelAudienceCategory.gender: [
            ReelAudienceDemographic(label: 'Women', percentage: 57.1),
            ReelAudienceDemographic(label: 'Men', percentage: 41.2),
            ReelAudienceDemographic(label: 'Unspecified', percentage: 1.7),
          ],
        },
        netFollowers: 212,
        profileVisits: 205,
        bioLinkTaps: 3,
        viewsChangePercent: 36.8,
        viewsComparisonLabel: 'Sep 6',
        viewersChangePercent: 28.3,
        viewersComparisonLabel: 'Sep 6',
        followerViewsChangePercent: 31.7,
        followerViewsComparisonLabel: 'Sep 6',
        nonFollowerViewsChangePercent: 42.5,
        nonFollowerViewsComparisonLabel: 'Sep 6',
        followersChangePercent: 8.2,
        followersComparisonLabel: 'Sep 6',
        viewsTrend: _trend(end, 89, _ninetyDayViews()),
        isSample: true,
      ),
    });
  }

  final Map<DashboardSummaryPeriod, DashboardSummary> _data;

  List<DashboardSummaryPeriod> get supportedPeriods => DashboardSummaryPeriod
      .values
      .where(_data.containsKey)
      .toList(growable: false);

  DashboardSummary? summaryFor(DashboardSummaryPeriod period) => _data[period];
}

Map<
  DashboardInteractionFilter,
  Map<DashboardContentType, DashboardContentTypeInteractionCounts>
>
_sampleInteractionBreakdown({
  required Map<DashboardInteractionFilter, Map<DashboardContentType, int>>
  totals,
  Map<DashboardInteractionFilter, Map<DashboardContentType, int>>
      followerTotals =
      const {},
}) => {
  for (final filterEntry in totals.entries)
    filterEntry.key: {
      for (final countEntry in filterEntry.value.entries)
        countEntry.key: _interactionCounts(
          countEntry.value,
          followerTotals[filterEntry.key]?[countEntry.key],
        ),
    },
};

DashboardContentTypeInteractionCounts _interactionCounts(
  int total,
  int? followers,
) {
  final followerCount = followers ?? (total * 0.72).round();
  return DashboardContentTypeInteractionCounts(
    total: total,
    followers: followerCount,
    nonFollowers: total - followerCount,
  );
}

List<ReelViewPoint> _trend(DateTime end, int daysBefore, List<int> values) {
  final start = end.subtract(Duration(days: daysBefore));
  return List.unmodifiable([
    for (final (index, value) in values.indexed)
      ReelViewPoint(
        start.add(
          Duration(days: (daysBefore * index / (values.length - 1)).round()),
        ),
        value,
      ),
  ]);
}

List<ReelViewPoint> _sampleSeries(
  DateTime end, {
  required int days,
  required int baseline,
  required int variation,
  required Map<int, int> peaks,
}) => List.unmodifiable([
  for (var index = 0; index < days; index++)
    ReelViewPoint(
      end.subtract(Duration(days: days - index - 1)),
      peaks[index] ?? baseline + (index % 6) * variation,
    ),
]);

List<int> _thirtyDayViews() {
  final values = List<int>.filled(30, 45000);
  values[13] = 100000;
  values[20] = 529968;
  return values;
}

List<int> _ninetyDayViews() {
  final values = List<int>.filled(90, 45000);
  values[55] = 120000;
  values[66] = 1341800;
  return values;
}
