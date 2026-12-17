import 'dart:io';

import 'package:flutter/services.dart';

import '../Models/dashboard_summary.dart';
import '../Models/profile_record.dart';
import '../Models/reel.dart';
import '../Models/reel_view_history.dart';
import '../View_Model/provider/profile_provider.dart';
import 'dashboard_summary_repository.dart';
import 'profile_repository.dart';

const qaSeason2ProfileId = 'qa-season-2';

/// Repeatable QA Season 2 dataset with 6 local MP4 reels, posters, and full analytics.
final class QaSeason2Seed {
  QaSeason2Seed._();

  static final DateTime referenceDate = DateTime.utc(2026, 12, 5);

  /// Seeds QA Season 2 if absent, persisting bundled media into app-private storage.
  /// Returns `true` when seeded, or `false` if QA Season 2 already existed.
  static Future<bool> seedIfAbsent({
    required ProfileProvider provider,
    required ProfileRepository repository,
    AssetBundle? bundle,
  }) async {
    if (provider.profiles.any((p) => p.id == qaSeason2ProfileId)) {
      return false;
    }

    final assetBundle = bundle ?? rootBundle;
    final tempDir = Directory.systemTemp.createTempSync('qa_s2_assets_');
    try {
      Future<String> copyAssetToAppStorage(
        String assetKey,
        String fileName,
        Future<String> Function(String sourcePath) persist,
      ) async {
        final data = await assetBundle.load(assetKey);
        final tempFile = File(
          '${tempDir.path}${Platform.pathSeparator}$fileName',
        );
        tempFile.writeAsBytesSync(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          flush: true,
        );
        return persist(tempFile.path);
      }

      final avatarPath = await copyAssetToAppStorage(
        'assets/qa_season_2/avatar.png',
        'avatar.png',
        repository.persistPickedPhoto,
      );

      final videoPaths = <String>[];
      final posterPaths = <String>[];
      for (var i = 1; i <= 6; i++) {
        videoPaths.add(
          await copyAssetToAppStorage(
            'assets/qa_season_2/reel_$i.mp4',
            'reel_$i.mp4',
            repository.persistReelVideo,
          ),
        );
        posterPaths.add(
          await copyAssetToAppStorage(
            'assets/qa_season_2/poster_$i.png',
            'poster_$i.png',
            repository.persistReelPoster,
          ),
        );
      }

      final profile = buildProfile(
        avatarPath: avatarPath,
        videoPaths: videoPaths,
        posterPaths: posterPaths,
      );
      return await provider.saveProfile(profile, makeActive: true);
    } finally {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    }
  }

  static ProfileRecord buildProfile({
    required String avatarPath,
    required List<String> videoPaths,
    required List<String> posterPaths,
  }) {
    assert(videoPaths.length == 6 && posterPaths.length == 6);
    final reels = <Reel>[
      _buildReel1(videoPaths[0], posterPaths[0], avatarPath),
      _buildReel2(videoPaths[1], posterPaths[1], avatarPath),
      _buildReel3(videoPaths[2], posterPaths[2], avatarPath),
      _buildReel4(videoPaths[3], posterPaths[3], avatarPath),
      _buildReel5(videoPaths[4], posterPaths[4], avatarPath),
      _buildReel6(videoPaths[5], posterPaths[5], avatarPath),
    ];

    return ProfileRecord(
      id: qaSeason2ProfileId,
      username: 'qa_season_2',
      displayName: 'QA Season 2 [Test Data]',
      photoPath: avatarPath,
      postsCount: 6,
      followersCount: 18420,
      followingCount: 142,
      bio: 'QA Season 2 test profile · Local MP4 playback & full analytics',
      hashtags: '#qaseason2 #testdata',
      note: 'QA test dataset · Ref 2026-12-05',
      viewsLast30Days: 1420000,
      isSampleMetrics: false,
      reels: reels,
    );
  }

  static Reel _buildReel1(
    String videoPath,
    String posterPath,
    String avatarPath,
  ) {
    // Rise + flat cumulative view history from Nov 25 to Dec 5.
    final allViews = ReelViewSeries([
      ReelViewPoint(DateTime.utc(2026, 11, 25), 0),
      ReelViewPoint(DateTime.utc(2026, 11, 26), 120000),
      ReelViewPoint(DateTime.utc(2026, 11, 28), 340000),
      ReelViewPoint(DateTime.utc(2026, 11, 30), 340000),
      ReelViewPoint(DateTime.utc(2026, 12, 2), 340000),
      ReelViewPoint(DateTime.utc(2026, 12, 5), 340000),
    ], isComplete: true);
    final followerViews = ReelViewSeries([
      ReelViewPoint(DateTime.utc(2026, 11, 25), 0),
      ReelViewPoint(DateTime.utc(2026, 11, 26), 44000),
      ReelViewPoint(DateTime.utc(2026, 11, 28), 119000),
      ReelViewPoint(DateTime.utc(2026, 12, 5), 119000),
    ], isComplete: true);
    final nonFollowerViews = ReelViewSeries([
      ReelViewPoint(DateTime.utc(2026, 11, 25), 0),
      ReelViewPoint(DateTime.utc(2026, 11, 26), 76000),
      ReelViewPoint(DateTime.utc(2026, 11, 28), 221000),
      ReelViewPoint(DateTime.utc(2026, 12, 5), 221000),
    ], isComplete: true);

    return Reel(
      id: 'qa-s2-reel-1',
      videoUrl: videoPath,
      thumbnailUrl: posterPath,
      viewCount: 340000,
      durationSeconds: 15,
      title: 'QA S2 #1 · Butterfly Rise & Flat',
      publishedAt: DateTime.utc(2026, 12, 5),
      username: 'qa_season_2',
      caption:
          'QA S2 #1: Butterfly clip — rise and flat cumulative views curve.',
      audioTitle: 'qa_season_2 · Original audio',
      avatarAsset: avatarPath,
      artworkAsset: posterPath,
      isDemo: false,
      metrics: const ReelMetrics(
        likes: 14200,
        comments: 410,
        reposts: 125,
        shares: 2150,
        saves: 1840,
      ),
      periodMetrics: const {
        7: ReelPeriodMetrics(
          views: 340000,
          viewers: 195000,
          follows: 640,
          likes: 14200,
          comments: 410,
          shares: 2150,
        ),
        30: ReelPeriodMetrics(
          views: 340000,
          viewers: 195000,
          follows: 640,
          likes: 14200,
          comments: 410,
          shares: 2150,
        ),
        90: ReelPeriodMetrics(
          views: 340000,
          viewers: 195000,
          follows: 640,
          likes: 14200,
          comments: 410,
          shares: 2150,
        ),
      },
      insights: ReelInsights(
        viewers: 195000,
        averageWatchTimeSeconds: 11,
        follows: 640,
        viewHistory: ReelViewHistory(
          all: allViews,
          followers: followerViews,
          nonFollowers: nonFollowerViews,
        ),
        retentionSeries: const [
          ReelRetentionPoint(second: 0, percentage: 100),
          ReelRetentionPoint(second: 3, percentage: 82),
          ReelRetentionPoint(second: 6, percentage: 68),
          ReelRetentionPoint(second: 9, percentage: 56),
          ReelRetentionPoint(second: 12, percentage: 48),
          ReelRetentionPoint(second: 15, percentage: 41),
        ],
        likeTimingSeries: const ReelLikeTimingSeries(
          seriesType: ReelLikeTimingSeriesType.share,
          points: [
            ReelLikeTimingPoint(elapsedSeconds: 2, percentage: 18),
            ReelLikeTimingPoint(elapsedSeconds: 5, percentage: 34),
            ReelLikeTimingPoint(elapsedSeconds: 9, percentage: 29),
            ReelLikeTimingPoint(elapsedSeconds: 13, percentage: 19),
          ],
        ),
        skipRate: const ReelViewImpact(
          rate: 21.4,
          comparison: ReelImpactComparison.lower,
        ),
        likeRate: const ReelViewImpact(
          rate: 4.18,
          comparison: ReelImpactComparison.higher,
        ),
        commentRate: const ReelViewImpact(
          rate: 0.12,
          comparison: ReelImpactComparison.higher,
        ),
        shareRate: const ReelViewImpact(
          rate: 0.63,
          comparison: ReelImpactComparison.higher,
        ),
        saveRate: const ReelViewImpact(
          rate: 0.54,
          comparison: ReelImpactComparison.higher,
        ),
        repostRate: const ReelViewImpact(
          rate: 0.04,
          comparison: ReelImpactComparison.higher,
        ),
        viewSources: const [
          ReelViewSource(label: 'Reels tab', percentage: 58.2),
          ReelViewSource(label: 'Explore', percentage: 21.4),
          ReelViewSource(label: 'Profile', percentage: 12.1),
          ReelViewSource(label: 'Feed', percentage: 8.3),
        ],
        audienceBreakdown: const ReelAudienceBreakdown(
          followers: 119000,
          nonFollowers: 221000,
          total: 340000,
        ),
        audienceDetailsState: ReelAudienceDetailsState.available,
        audienceDemographics: const {
          ReelAudienceCategory.country: [
            ReelAudienceDemographic(label: 'United States', percentage: 41.2),
            ReelAudienceDemographic(label: 'United Kingdom', percentage: 19.5),
            ReelAudienceDemographic(label: 'Canada', percentage: 14.8),
            ReelAudienceDemographic(label: 'India', percentage: 12.4),
          ],
          ReelAudienceCategory.age: [
            ReelAudienceDemographic(label: '18-24', percentage: 32.0),
            ReelAudienceDemographic(label: '25-34', percentage: 43.5),
            ReelAudienceDemographic(label: '35-44', percentage: 16.5),
            ReelAudienceDemographic(label: '45-54', percentage: 8.0),
          ],
          ReelAudienceCategory.gender: [
            ReelAudienceDemographic(label: 'Women', percentage: 54.0),
            ReelAudienceDemographic(label: 'Men', percentage: 44.2),
            ReelAudienceDemographic(label: 'Unspecified', percentage: 1.8),
          ],
        },
      ),
    );
  }

  static Reel _buildReel2(
    String videoPath,
    String posterPath,
    String avatarPath,
  ) {
    final allViews = ReelViewSeries([
      ReelViewPoint(DateTime.utc(2026, 12, 2), 95000),
      ReelViewPoint(DateTime.utc(2026, 12, 3), 290000),
      ReelViewPoint(DateTime.utc(2026, 12, 4), 480000),
      ReelViewPoint(DateTime.utc(2026, 12, 5), 600000),
    ], isComplete: true);

    return Reel(
      id: 'qa-s2-reel-2',
      videoUrl: videoPath,
      thumbnailUrl: posterPath,
      viewCount: 600000,
      durationSeconds: 12,
      title: 'QA S2 #2 · Top Views Bee',
      publishedAt: DateTime.utc(2026, 12, 2),
      username: 'qa_season_2',
      caption: 'QA S2 #2: Highest total views (600K) for Views sort testing.',
      audioTitle: 'qa_season_2 · Bee Mix',
      avatarAsset: avatarPath,
      artworkAsset: posterPath,
      isDemo: false,
      metrics: const ReelMetrics(
        likes: 22400,
        comments: 620,
        reposts: 190,
        shares: 3400,
        saves: 2910,
      ),
      periodMetrics: const {
        7: ReelPeriodMetrics(
          views: 600000,
          viewers: 175000,
          follows: 180,
          likes: 22400,
          comments: 620,
          shares: 3400,
        ),
        30: ReelPeriodMetrics(
          views: 600000,
          viewers: 175000,
          follows: 180,
          likes: 22400,
          comments: 620,
          shares: 3400,
        ),
        90: ReelPeriodMetrics(
          views: 600000,
          viewers: 175000,
          follows: 180,
          likes: 22400,
          comments: 620,
          shares: 3400,
        ),
      },
      insights: ReelInsights(
        viewers: 175000,
        averageWatchTimeSeconds: 9,
        follows: 180,
        viewHistory: ReelViewHistory(all: allViews),
        retentionSeries: const [
          ReelRetentionPoint(second: 0, percentage: 100),
          ReelRetentionPoint(second: 4, percentage: 76),
          ReelRetentionPoint(second: 8, percentage: 58),
          ReelRetentionPoint(second: 12, percentage: 44),
        ],
        likeTimingSeries: const ReelLikeTimingSeries(
          seriesType: ReelLikeTimingSeriesType.share,
          points: [
            ReelLikeTimingPoint(elapsedSeconds: 3, percentage: 27),
            ReelLikeTimingPoint(elapsedSeconds: 6, percentage: 41),
            ReelLikeTimingPoint(elapsedSeconds: 10, percentage: 32),
          ],
        ),
        skipRate: const ReelViewImpact(
          rate: 25.0,
          comparison: ReelImpactComparison.lower,
        ),
        likeRate: const ReelViewImpact(
          rate: 3.73,
          comparison: ReelImpactComparison.higher,
        ),
        viewSources: const [
          ReelViewSource(label: 'Reels tab', percentage: 64.0),
          ReelViewSource(label: 'Explore', percentage: 22.0),
          ReelViewSource(label: 'Profile', percentage: 14.0),
        ],
        audienceBreakdown: const ReelAudienceBreakdown(
          followers: 192000,
          nonFollowers: 408000,
          total: 600000,
        ),
        audienceDetailsState: ReelAudienceDetailsState.available,
        audienceDemographics: const {
          ReelAudienceCategory.country: [
            ReelAudienceDemographic(label: 'United States', percentage: 38.0),
            ReelAudienceDemographic(label: 'Brazil', percentage: 21.0),
            ReelAudienceDemographic(label: 'India', percentage: 17.0),
          ],
          ReelAudienceCategory.age: [
            ReelAudienceDemographic(label: '18-24', percentage: 35.0),
            ReelAudienceDemographic(label: '25-34', percentage: 41.0),
            ReelAudienceDemographic(label: '35-44', percentage: 24.0),
          ],
          ReelAudienceCategory.gender: [
            ReelAudienceDemographic(label: 'Women', percentage: 49.0),
            ReelAudienceDemographic(label: 'Men', percentage: 51.0),
          ],
        },
      ),
    );
  }

  static Reel _buildReel3(
    String videoPath,
    String posterPath,
    String avatarPath,
  ) {
    final allViews = ReelViewSeries([
      ReelViewPoint(DateTime.utc(2026, 11, 29), 30000),
      ReelViewPoint(DateTime.utc(2026, 12, 1), 78000),
      ReelViewPoint(DateTime.utc(2026, 12, 3), 105000),
      ReelViewPoint(DateTime.utc(2026, 12, 5), 120000),
    ], isComplete: true);

    return Reel(
      id: 'qa-s2-reel-3',
      videoUrl: videoPath,
      thumbnailUrl: posterPath,
      viewCount: 120000,
      durationSeconds: 30,
      title: 'QA S2 #3 · Top Follows Sintel',
      publishedAt: DateTime.utc(2026, 11, 29),
      username: 'qa_season_2',
      caption: 'QA S2 #3: Highest follows (1,250) for Follows sort testing.',
      audioTitle: 'qa_season_2 · Sintel Score',
      avatarAsset: avatarPath,
      artworkAsset: posterPath,
      isDemo: false,
      metrics: const ReelMetrics(
        likes: 9800,
        comments: 310,
        reposts: 95,
        shares: 1450,
        saves: 1120,
      ),
      periodMetrics: const {
        7: ReelPeriodMetrics(
          views: 42000,
          viewers: 26000,
          follows: 410,
          likes: 3200,
          comments: 110,
          shares: 480,
        ),
        30: ReelPeriodMetrics(
          views: 120000,
          viewers: 72000,
          follows: 1250,
          likes: 9800,
          comments: 310,
          shares: 1450,
        ),
        90: ReelPeriodMetrics(
          views: 120000,
          viewers: 72000,
          follows: 1250,
          likes: 9800,
          comments: 310,
          shares: 1450,
        ),
      },
      insights: ReelInsights(
        viewers: 72000,
        averageWatchTimeSeconds: 21,
        follows: 1250,
        viewHistory: ReelViewHistory(all: allViews),
        retentionSeries: const [
          ReelRetentionPoint(second: 0, percentage: 100),
          ReelRetentionPoint(second: 10, percentage: 74),
          ReelRetentionPoint(second: 20, percentage: 52),
          ReelRetentionPoint(second: 30, percentage: 36),
        ],
        likeTimingSeries: const ReelLikeTimingSeries(
          seriesType: ReelLikeTimingSeriesType.share,
          points: [
            ReelLikeTimingPoint(elapsedSeconds: 0, percentage: 0),
            ReelLikeTimingPoint(elapsedSeconds: 5, percentage: 22),
            ReelLikeTimingPoint(elapsedSeconds: 15, percentage: 46),
            ReelLikeTimingPoint(elapsedSeconds: 25, percentage: 32),
            ReelLikeTimingPoint(elapsedSeconds: 30, percentage: 0),
          ],
        ),
        viewSources: const [
          ReelViewSource(label: 'Explore', percentage: 51.0),
          ReelViewSource(label: 'Reels tab', percentage: 34.0),
          ReelViewSource(label: 'Profile', percentage: 15.0),
        ],
        audienceBreakdown: const ReelAudienceBreakdown(
          followers: 31200,
          nonFollowers: 88800,
          total: 120000,
        ),
        audienceDetailsState: ReelAudienceDetailsState.available,
        audienceDemographics: const {
          ReelAudienceCategory.country: [
            ReelAudienceDemographic(label: 'United Kingdom', percentage: 33.0),
            ReelAudienceDemographic(label: 'United States', percentage: 29.0),
            ReelAudienceDemographic(label: 'Germany', percentage: 19.0),
          ],
          ReelAudienceCategory.age: [
            ReelAudienceDemographic(label: '25-34', percentage: 48.0),
            ReelAudienceDemographic(label: '18-24', percentage: 29.0),
            ReelAudienceDemographic(label: '35-44', percentage: 23.0),
          ],
          ReelAudienceCategory.gender: [
            ReelAudienceDemographic(label: 'Women', percentage: 58.0),
            ReelAudienceDemographic(label: 'Men', percentage: 42.0),
          ],
        },
      ),
    );
  }

  static Reel _buildReel4(
    String videoPath,
    String posterPath,
    String avatarPath,
  ) {
    final allViews = ReelViewSeries([
      ReelViewPoint(DateTime.utc(2026, 11, 24), 65000),
      ReelViewPoint(DateTime.utc(2026, 11, 27), 165000),
      ReelViewPoint(DateTime.utc(2026, 12, 1), 235000),
      ReelViewPoint(DateTime.utc(2026, 12, 5), 260000),
    ], isComplete: true);

    return Reel(
      id: 'qa-s2-reel-4',
      videoUrl: videoPath,
      thumbnailUrl: posterPath,
      viewCount: 260000,
      durationSeconds: 10,
      title: 'QA S2 #4 · Top Viewers Flower',
      publishedAt: DateTime.utc(2026, 11, 24),
      username: 'qa_season_2',
      caption:
          'QA S2 #4: Highest unique viewers (210K) for Viewers sort testing.',
      audioTitle: 'qa_season_2 · Bloom',
      avatarAsset: avatarPath,
      artworkAsset: posterPath,
      isDemo: false,
      metrics: const ReelMetrics(
        likes: 11200,
        comments: 215,
        reposts: 62,
        shares: 1820,
        saves: 1590,
      ),
      periodMetrics: const {
        7: ReelPeriodMetrics(
          views: 25000,
          viewers: 19000,
          follows: 15,
          likes: 1100,
          comments: 20,
          shares: 160,
        ),
        30: ReelPeriodMetrics(
          views: 260000,
          viewers: 210000,
          follows: 95,
          likes: 11200,
          comments: 215,
          shares: 1820,
        ),
        90: ReelPeriodMetrics(
          views: 260000,
          viewers: 210000,
          follows: 95,
          likes: 11200,
          comments: 215,
          shares: 1820,
        ),
      },
      insights: ReelInsights(
        viewers: 210000,
        averageWatchTimeSeconds: 8,
        follows: 95,
        viewHistory: ReelViewHistory(all: allViews),
        retentionSeries: const [
          ReelRetentionPoint(second: 0, percentage: 100),
          ReelRetentionPoint(second: 5, percentage: 71),
          ReelRetentionPoint(second: 10, percentage: 49),
        ],
        likeTimingSeries: const ReelLikeTimingSeries(
          seriesType: ReelLikeTimingSeriesType.share,
          points: [
            ReelLikeTimingPoint(elapsedSeconds: 2, percentage: 31),
            ReelLikeTimingPoint(elapsedSeconds: 6, percentage: 44),
            ReelLikeTimingPoint(elapsedSeconds: 9, percentage: 25),
          ],
        ),
        viewSources: const [
          ReelViewSource(label: 'Reels tab', percentage: 49.0),
          ReelViewSource(label: 'Feed', percentage: 31.0),
          ReelViewSource(label: 'Explore', percentage: 20.0),
        ],
        audienceBreakdown: const ReelAudienceBreakdown(
          followers: 104000,
          nonFollowers: 156000,
          total: 260000,
        ),
        audienceDetailsState: ReelAudienceDetailsState.available,
        audienceDemographics: const {
          ReelAudienceCategory.country: [
            ReelAudienceDemographic(label: 'Canada', percentage: 36.0),
            ReelAudienceDemographic(label: 'United States', percentage: 34.0),
            ReelAudienceDemographic(label: 'Australia', percentage: 18.0),
          ],
          ReelAudienceCategory.age: [
            ReelAudienceDemographic(label: '18-24', percentage: 42.0),
            ReelAudienceDemographic(label: '25-34', percentage: 38.0),
            ReelAudienceDemographic(label: '35-44', percentage: 20.0),
          ],
          ReelAudienceCategory.gender: [
            ReelAudienceDemographic(label: 'Women', percentage: 63.0),
            ReelAudienceDemographic(label: 'Men', percentage: 37.0),
          ],
        },
      ),
    );
  }

  static Reel _buildReel5(
    String videoPath,
    String posterPath,
    String avatarPath,
  ) {
    // Genuine zeros state (not missing).
    return Reel(
      id: 'qa-s2-reel-5',
      videoUrl: videoPath,
      thumbnailUrl: posterPath,
      viewCount: 0,
      durationSeconds: 8,
      title: 'QA S2 #5 · Genuine Zeros Friday',
      publishedAt: DateTime.utc(2026, 11, 18),
      username: 'qa_season_2',
      caption: 'QA S2 #5: Genuine recorded zeros across all metrics.',
      audioTitle: 'qa_season_2 · Quiet Track',
      avatarAsset: avatarPath,
      artworkAsset: posterPath,
      isDemo: false,
      metrics: const ReelMetrics(
        likes: 0,
        comments: 0,
        reposts: 0,
        shares: 0,
        saves: 0,
      ),
      periodMetrics: const {
        7: ReelPeriodMetrics(
          views: 0,
          viewers: 0,
          follows: 0,
          likes: 0,
          comments: 0,
          shares: 0,
        ),
        30: ReelPeriodMetrics(
          views: 0,
          viewers: 0,
          follows: 0,
          likes: 0,
          comments: 0,
          shares: 0,
        ),
        90: ReelPeriodMetrics(
          views: 0,
          viewers: 0,
          follows: 0,
          likes: 0,
          comments: 0,
          shares: 0,
        ),
      },
      insights: const ReelInsights(
        viewers: 0,
        averageWatchTimeSeconds: 0,
        follows: 0,
        audienceDetailsState: ReelAudienceDetailsState.unavailable,
      ),
    );
  }

  static Reel _buildReel6(
    String videoPath,
    String posterPath,
    String avatarPath,
  ) {
    // Withheld audience demographics state.
    final allViews = ReelViewSeries([
      ReelViewPoint(DateTime.utc(2026, 11, 12), 18000),
      ReelViewPoint(DateTime.utc(2026, 11, 20), 64000),
      ReelViewPoint(DateTime.utc(2026, 12, 5), 100000),
    ], isComplete: true);

    return Reel(
      id: 'qa-s2-reel-6',
      videoUrl: videoPath,
      thumbnailUrl: posterPath,
      viewCount: 100000,
      durationSeconds: 32,
      title: 'QA S2 #6 · Withheld Audience Bunny',
      publishedAt: DateTime.utc(2026, 11, 12),
      username: 'qa_season_2',
      caption: 'QA S2 #6: Withheld audience demographics state.',
      audioTitle: 'qa_season_2 · Bunny Trailer',
      avatarAsset: avatarPath,
      artworkAsset: posterPath,
      isDemo: false,
      metrics: const ReelMetrics(
        likes: 4300,
        comments: 112,
        reposts: 34,
        shares: 610,
        saves: 520,
      ),
      periodMetrics: const {
        7: ReelPeriodMetrics(
          views: 15000,
          viewers: 11000,
          follows: 40,
          likes: 620,
          comments: 18,
          shares: 85,
        ),
        30: ReelPeriodMetrics(
          views: 100000,
          viewers: 84000,
          follows: 420,
          likes: 4300,
          comments: 112,
          shares: 610,
        ),
        90: ReelPeriodMetrics(
          views: 100000,
          viewers: 84000,
          follows: 420,
          likes: 4300,
          comments: 112,
          shares: 610,
        ),
      },
      insights: ReelInsights(
        viewers: 84000,
        averageWatchTimeSeconds: 19,
        follows: 420,
        viewHistory: ReelViewHistory(all: allViews),
        retentionSeries: const [
          ReelRetentionPoint(second: 0, percentage: 100),
          ReelRetentionPoint(second: 16, percentage: 54),
          ReelRetentionPoint(second: 32, percentage: 29),
        ],
        likeTimingSeries: const ReelLikeTimingSeries(
          seriesType: ReelLikeTimingSeriesType.share,
          points: [
            ReelLikeTimingPoint(elapsedSeconds: 8, percentage: 35),
            ReelLikeTimingPoint(elapsedSeconds: 18, percentage: 40),
            ReelLikeTimingPoint(elapsedSeconds: 28, percentage: 25),
          ],
        ),
        viewSources: const [
          ReelViewSource(label: 'Reels tab', percentage: 60.0),
          ReelViewSource(label: 'Explore', percentage: 25.0),
          ReelViewSource(label: 'Profile', percentage: 15.0),
        ],
        audienceBreakdown: const ReelAudienceBreakdown(
          followers: 42000,
          nonFollowers: 58000,
          total: 100000,
        ),
        audienceDetailsState:
            ReelAudienceDetailsState.withheldForLowInteractions,
      ),
    );
  }

  static DashboardSummaryRepository summaryRepository() {
    final end = referenceDate;
    return DashboardSummaryRepository({
      DashboardSummaryPeriod.sevenDays: _buildSummary(
        end: end,
        daysBack: 6,
        views: 485000,
        viewers: 268000,
        followerViews: 171000,
        nonFollowerViews: 314000,
        storiesFollowerViews: 330,
        storiesNonFollowerViews: 90,
        genderWomenPercent: 54.2,
        genderMenPercent: 45.8,
        followersTrendValues: const [
          17780,
          17890,
          17980,
          18110,
          18220,
          18340,
          18420,
        ],
        followers: 18420,
        netFollowers: 640,
        profileVisits: 4120,
        bioLinkTaps: 380,
        viewsTrendValues: const [
          52000,
          68000,
          74000,
          69000,
          71000,
          79000,
          72000,
        ],
        viewersTrendValues: const [
          31000,
          39000,
          41000,
          38000,
          40000,
          42000,
          37000,
        ],
        followerTrendValues: const [
          18000,
          24000,
          26000,
          24000,
          25000,
          28000,
          26000,
        ],
        nonFollowerTrendValues: const [
          34000,
          44000,
          48000,
          45000,
          46000,
          51000,
          46000,
        ],
        comparisonLabel: 'Nov 28',
      ),
      DashboardSummaryPeriod.thirtyDays: _buildSummary(
        end: end,
        daysBack: 29,
        views: 1420000,
        viewers: 736000,
        followerViews: 488200,
        nonFollowerViews: 931800,
        followers: 18420,
        netFollowers: 2630,
        profileVisits: 12840,
        bioLinkTaps: 1140,
        viewsTrendValues: _spreadTrend(1420000, 30),
        viewersTrendValues: _spreadTrend(736000, 30),
        followerTrendValues: _spreadTrend(488200, 30),
        nonFollowerTrendValues: _spreadTrend(931800, 30),
        followersTrendValues: _rampTrend(15790, 18420, 30),
        comparisonLabel: 'Nov 5',
      ),
      DashboardSummaryPeriod.ninetyDays: _buildSummary(
        end: end,
        daysBack: 89,
        views: 2180000,
        viewers: 1120000,
        followerViews: 760000,
        nonFollowerViews: 1420000,
        storiesFollowerViews: 1880,
        storiesNonFollowerViews: 520,
        genderWomenPercent: 56.8,
        genderMenPercent: 43.2,
        followersTrendValues: _rampTrend(14210, 18420, 90),
        followers: 18420,
        netFollowers: 4210,
        profileVisits: 21500,
        bioLinkTaps: 1920,
        viewsTrendValues: _spreadTrend(2180000, 90),
        viewersTrendValues: _spreadTrend(1120000, 90),
        followerTrendValues: _spreadTrend(760000, 90),
        nonFollowerTrendValues: _spreadTrend(1420000, 90),
        comparisonLabel: 'Sep 6',
      ),
    });
  }

  static DashboardSummary _buildSummary({
    required DateTime end,
    required int daysBack,
    required int views,
    required int viewers,
    required int followerViews,
    required int nonFollowerViews,
    int storiesFollowerViews = 1240,
    int storiesNonFollowerViews = 310,
    double genderWomenPercent = 55.6,
    double genderMenPercent = 44.4,
    required List<int> followersTrendValues,
    required int followers,
    required int netFollowers,
    required int profileVisits,
    required int bioLinkTaps,
    required List<int> viewsTrendValues,
    required List<int> viewersTrendValues,
    required List<int> followerTrendValues,
    required List<int> nonFollowerTrendValues,
    required String comparisonLabel,
  }) {
    final start = end.subtract(Duration(days: daysBack));
    return DashboardSummary(
      views: views,
      viewers: viewers,
      followerViews: followerViews,
      nonFollowerViews: nonFollowerViews,
      viewsTrend: _trend(start, viewsTrendValues),
      viewersTrend: _trend(start, viewersTrendValues),
      followerViewsTrend: _trend(start, followerTrendValues),
      nonFollowerViewsTrend: _trend(start, nonFollowerTrendValues),
      trendStart: start,
      trendEnd: end,
      contentTypeViews: {
        DashboardContentType.reels: DashboardContentTypeViews(
          followers: followerViews,
          nonFollowers: nonFollowerViews,
        ),
        DashboardContentType.stories: DashboardContentTypeViews(
          followers: storiesFollowerViews,
          nonFollowers: storiesNonFollowerViews,
        ),
        DashboardContentType.posts: const DashboardContentTypeViews(
          followers: 0,
          nonFollowers: 0,
        ),
        DashboardContentType.liveVideos: const DashboardContentTypeViews(
          followers: 0,
          nonFollowers: 0,
        ),
      },
      interactionsByContentType: const {
        DashboardInteractionFilter.all: {
          DashboardContentType.reels: DashboardContentTypeInteractionCounts(
            total: 82330,
            followers: 29600,
            nonFollowers: 52730,
          ),
          DashboardContentType.stories: DashboardContentTypeInteractionCounts(
            total: 120,
            followers: 96,
            nonFollowers: 24,
          ),
          DashboardContentType.posts: DashboardContentTypeInteractionCounts(
            total: 0,
            followers: 0,
            nonFollowers: 0,
          ),
          DashboardContentType.liveVideos:
              DashboardContentTypeInteractionCounts(
                total: 0,
                followers: 0,
                nonFollowers: 0,
              ),
        },
        DashboardInteractionFilter.likes: {
          DashboardContentType.reels: DashboardContentTypeInteractionCounts(
            total: 61900,
            followers: 22100,
            nonFollowers: 39800,
          ),
          DashboardContentType.stories: DashboardContentTypeInteractionCounts(
            total: 82,
            followers: 64,
            nonFollowers: 18,
          ),
          DashboardContentType.posts: DashboardContentTypeInteractionCounts(
            total: 0,
            followers: 0,
            nonFollowers: 0,
          ),
          DashboardContentType.liveVideos:
              DashboardContentTypeInteractionCounts(
                total: 0,
                followers: 0,
                nonFollowers: 0,
              ),
        },
        DashboardInteractionFilter.comments: {
          DashboardContentType.reels: DashboardContentTypeInteractionCounts(
            total: 1667,
            followers: 612,
            nonFollowers: 1055,
          ),
          DashboardContentType.stories: DashboardContentTypeInteractionCounts(
            total: 12,
            followers: 9,
            nonFollowers: 3,
          ),
          DashboardContentType.posts: DashboardContentTypeInteractionCounts(
            total: 0,
            followers: 0,
            nonFollowers: 0,
          ),
          DashboardContentType.liveVideos:
              DashboardContentTypeInteractionCounts(
                total: 0,
                followers: 0,
                nonFollowers: 0,
              ),
        },
        DashboardInteractionFilter.reposts: {
          DashboardContentType.reels: DashboardContentTypeInteractionCounts(
            total: 506,
            followers: 184,
            nonFollowers: 322,
          ),
          DashboardContentType.stories: DashboardContentTypeInteractionCounts(
            total: 4,
            followers: 3,
            nonFollowers: 1,
          ),
          DashboardContentType.posts: DashboardContentTypeInteractionCounts(
            total: 0,
            followers: 0,
            nonFollowers: 0,
          ),
          DashboardContentType.liveVideos:
              DashboardContentTypeInteractionCounts(
                total: 0,
                followers: 0,
                nonFollowers: 0,
              ),
        },
        DashboardInteractionFilter.shares: {
          DashboardContentType.reels: DashboardContentTypeInteractionCounts(
            total: 9430,
            followers: 3320,
            nonFollowers: 6110,
          ),
          DashboardContentType.stories: DashboardContentTypeInteractionCounts(
            total: 14,
            followers: 11,
            nonFollowers: 3,
          ),
          DashboardContentType.posts: DashboardContentTypeInteractionCounts(
            total: 0,
            followers: 0,
            nonFollowers: 0,
          ),
          DashboardContentType.liveVideos:
              DashboardContentTypeInteractionCounts(
                total: 0,
                followers: 0,
                nonFollowers: 0,
              ),
        },
        DashboardInteractionFilter.saves: {
          DashboardContentType.reels: DashboardContentTypeInteractionCounts(
            total: 7980,
            followers: 2890,
            nonFollowers: 5090,
          ),
          DashboardContentType.stories: DashboardContentTypeInteractionCounts(
            total: 8,
            followers: 6,
            nonFollowers: 2,
          ),
          DashboardContentType.posts: DashboardContentTypeInteractionCounts(
            total: 0,
            followers: 0,
            nonFollowers: 0,
          ),
          DashboardContentType.liveVideos:
              DashboardContentTypeInteractionCounts(
                total: 0,
                followers: 0,
                nonFollowers: 0,
              ),
        },
      },
      followers: followers,
      accountAudienceBreakdown: ReelAudienceBreakdown(
        followers: followerViews,
        nonFollowers: nonFollowerViews,
        total: views,
      ),
      accountAudienceDetailsState: ReelAudienceDetailsState.available,
      followersTrend: _trend(start, followersTrendValues),
      accountAudienceDemographics: {
        ReelAudienceCategory.age: const [
          ReelAudienceDemographic(label: '13-17', percentage: 3.2),
          ReelAudienceDemographic(label: '18-24', percentage: 27.6),
          ReelAudienceDemographic(label: '25-34', percentage: 38.4),
          ReelAudienceDemographic(label: '35-44', percentage: 17.8),
          ReelAudienceDemographic(label: '45-54', percentage: 8.1),
          ReelAudienceDemographic(label: '55-64', percentage: 3.4),
          ReelAudienceDemographic(label: '65+', percentage: 1.5),
        ],
        ReelAudienceCategory.country: const [
          ReelAudienceDemographic(label: 'United States', percentage: 38.4),
          ReelAudienceDemographic(label: 'United Kingdom', percentage: 18.2),
          ReelAudienceDemographic(label: 'Canada', percentage: 14.1),
          ReelAudienceDemographic(label: 'India', percentage: 11.8),
          ReelAudienceDemographic(label: 'Australia', percentage: 6.4),
        ],
        ReelAudienceCategory.gender: [
          ReelAudienceDemographic(
            label: 'Women',
            percentage: genderWomenPercent,
          ),
          ReelAudienceDemographic(label: 'Men', percentage: genderMenPercent),
        ],
      },
      accountAudienceCities: const [
        ReelAudienceDemographic(label: 'New York', percentage: 14.2),
        ReelAudienceDemographic(label: 'London', percentage: 11.6),
        ReelAudienceDemographic(label: 'Los Angeles', percentage: 9.4),
        ReelAudienceDemographic(label: 'Toronto', percentage: 7.8),
        ReelAudienceDemographic(label: 'Mumbai', percentage: 6.1),
      ],
      accountAudienceAgeGenderSplits: const {
        '13-17': (women: 1.9, men: 1.3),
        '18-24': (women: 16.4, men: 11.2),
        '25-34': (women: 21.8, men: 16.6),
        '35-44': (women: 9.2, men: 8.6),
        '45-54': (women: 4.1, men: 4.0),
        '55-64': (women: 1.5, men: 1.9),
        '65+': (women: 0.7, men: 0.8),
      },
      netFollowers: netFollowers,
      profileVisits: profileVisits,
      bioLinkTaps: bioLinkTaps,
      viewsChangePercent: 18.4,
      viewsComparisonLabel: comparisonLabel,
      viewersChangePercent: 14.1,
      viewersComparisonLabel: comparisonLabel,
      followerViewsChangePercent: 11.6,
      followerViewsComparisonLabel: comparisonLabel,
      nonFollowerViewsChangePercent: 21.8,
      nonFollowerViewsComparisonLabel: comparisonLabel,
      followersChangePercent: 3.6,
      followersComparisonLabel: comparisonLabel,
      isSample: false,
    );
  }

  static List<ReelViewPoint> _trend(DateTime start, List<int> values) => [
    for (var i = 0; i < values.length; i++)
      ReelViewPoint(start.add(Duration(days: i)), values[i]),
  ];

  static List<int> _spreadTrend(int total, int count) {
    final base = total ~/ count;
    final rem = total - base * count;
    return [for (var i = 0; i < count; i++) i == count - 1 ? base + rem : base];
  }

  static List<int> _rampTrend(int start, int end, int count) {
    if (count <= 1) return [end];
    return [
      for (var i = 0; i < count; i++)
        start + (((end - start) * i) / (count - 1)).round(),
    ];
  }
}
