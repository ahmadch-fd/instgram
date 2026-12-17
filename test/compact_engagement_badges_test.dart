import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Models/reel.dart';
import 'package:instagram/Repository/dashboard_summary_repository.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/Res/reel_formatters.dart';
import 'package:instagram/View/Dashboard/widgets/dashboard_content_reel_list.dart';
import 'package:instagram/View/Reels/reel_insights_screen.dart';
import 'package:instagram/View/Reels/reel_viewer_screen.dart';
import 'package:instagram/View_Model/provider/dashboard_summary_provider.dart';
import 'package:instagram/View_Model/provider/profile_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

final class _FakeVideoPlayerPlatform extends VideoPlayerPlatform {
  @override
  Future<void> init() async {}

  @override
  Future<void> dispose(int textureId) async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async => 1;

  @override
  Future<int?> create(DataSource dataSource) async => 1;

  @override
  Future<void> setLooping(int textureId, bool looping) async {}

  @override
  Future<void> play(int textureId) async {}

  @override
  Future<void> pause(int textureId) async {}

  @override
  Future<void> setVolume(int textureId, double volume) async {}

  @override
  Future<void> seekTo(int textureId, Duration position) async {}

  @override
  Future<Duration> getPosition(int textureId) async => Duration.zero;

  @override
  Stream<VideoEvent> videoEventsFor(int textureId) =>
      Stream<VideoEvent>.fromIterable([
        VideoEvent(
          eventType: VideoEventType.initialized,
          duration: const Duration(seconds: 10),
          size: const Size(1080, 1920),
        ),
      ]);

  @override
  Widget buildView(int textureId) => const SizedBox.expand();

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();
}

void main() {
  test(
    'formatCompactCount formats all required thresholds and promotes rounding',
    () {
      expect(formatCompactCount(999), '999');
      expect(formatCompactCount(1000), '1K');
      expect(formatCompactCount(2323), '2.3K');
      expect(formatCompactCount(10000), '10K');
      expect(formatCompactCount(999999), '1M');
      expect(formatCompactCount(1000000), '1M');
      expect(formatCompactCount(232323232), '232.3M');
      expect(formatCompactCount(999999999), '1B');
      expect(formatCompactCount(1000000000), '1B');
    },
  );

  testWidgets(
    'ReelViewer, DashboardContent, and both ReelInsights entry points use compact badges and stay single-line at 320dp with 2.0x text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});

      final prevPlatform = VideoPlayerPlatform.instance;
      VideoPlayerPlatform.instance = _FakeVideoPlayerPlatform();
      addTearDown(() => VideoPlayerPlatform.instance = prevPlatform);

      final repo = ProfileRepository();
      final provider = ProfileProvider(repository: repo);

      final reel = Reel(
        id: 'compact-reel',
        videoUrl: 'assets/qa_season_2/reel_1.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_1.png',
        viewCount: 1000000,
        title: 'Compact Badge Reel',
        publishedAt: DateTime.utc(2026, 12, 5),
        isDemo: false,
        metrics: const ReelMetrics(
          likes: 232323232,
          comments: 2323,
          reposts: 10000,
          shares: 1000000,
          saves: 999,
        ),
        periodMetrics: const {
          30: ReelPeriodMetrics(
            views: 1000000,
            likes: 232323232,
            comments: 2323,
            shares: 1000000,
          ),
        },
      );

      final profile = ProfileRecord(
        id: 'compact-profile',
        username: 'compact_user',
        displayName: 'Compact User',
        postsCount: 1,
        followersCount: 100,
        followingCount: 10,
        bio: 'QA',
        hashtags: '',
        isSampleMetrics: false,
        reels: [reel],
      );
      await provider.saveProfile(profile, makeActive: true);

      Widget wrap(Widget child) =>
          ChangeNotifierProvider<ProfileProvider>.value(
            value: provider,
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              minTextAdapt: true,
              splitScreenMode: true,
              ensureScreenSize: true,
              builder: (_, _) => MaterialApp(
                key: UniqueKey(),
                home: MediaQuery(
                  data: const MediaQueryData(
                    size: Size(320, 640),
                    textScaler: TextScaler.linear(2.0),
                  ),
                  child: child,
                ),
              ),
            ),
          );

      // 1) ReelViewerScreen at 320dp with 2.0x text.
      await tester.pumpWidget(wrap(ReelViewerScreen(reel: reel)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      for (final expected in ['232.3M', '2.3K', '10K', '1M', '999']) {
        final finder = find.text(expected);
        expect(finder, findsOneWidget);
        expect(tester.widget<Text>(finder).maxLines, 1);
      }
      expect(find.bySemanticsLabel('Likes, 232,323,232'), findsOneWidget);

      // 2) DashboardContentReelList.
      await tester.pumpWidget(
        wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: DashboardContentReelList(
                provider: DashboardSummaryProvider(
                  repository: DashboardSummaryRepository({}),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('232.3M'), findsOneWidget);
      expect(find.text('2.3K'), findsOneWidget);
      expect(find.text('1M'), findsWidgets);

      // 3) ReelInsightsScreen (both viewer and dashboard entry modes).
      for (final mode in ReelInsightsEntryMode.values) {
        await tester.pumpWidget(
          wrap(ReelInsightsScreen(reel: reel, entryMode: mode)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        for (final expected in ['232.3M', '2.3K', '10K', '1M', '999']) {
          expect(find.text(expected), findsWidgets);
        }
        expect(find.bySemanticsLabel('232,323,232 likes'), findsOneWidget);
      }
    },
  );
}
