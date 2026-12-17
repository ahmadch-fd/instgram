import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/Repository/qa_season_2_seed.dart';
import 'package:instagram/View/Dashboard/dashboard_screen.dart';
import 'package:instagram/View/Reels/reel_insights_screen.dart';
import 'package:instagram/View/Reels/reel_viewer_screen.dart';
import 'package:instagram/View_Model/provider/profile_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

final class _FakeVideoPlayerPlatform extends VideoPlayerPlatform {
  final List<String> initializedDataSources = [];
  int _nextId = 1;

  @override
  Future<void> init() async {}

  @override
  Future<void> dispose(int textureId) async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final id = _nextId++;
    if (options.dataSource.uri != null) {
      initializedDataSources.add(options.dataSource.uri!);
    }
    return id;
  }

  @override
  Future<int?> create(DataSource dataSource) async {
    final id = _nextId++;
    if (dataSource.uri != null) {
      initializedDataSources.add(dataSource.uri!);
    }
    return id;
  }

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
          duration: const Duration(seconds: 15),
          size: const Size(1080, 1920),
        ),
      ]);

  @override
  Widget buildView(int textureId) => const SizedBox.expand();

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();
}

final class _FakeAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = Uint8List.fromList(key.codeUnits);
    return ByteData.sublistView(bytes);
  }
}

Widget _wrapWithApp(ProfileProvider provider, Widget home) {
  return ChangeNotifierProvider<ProfileProvider>.value(
    value: provider,
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      ensureScreenSize: true,
      builder: (_, _) => MaterialApp(key: UniqueKey(), home: home),
    ),
  );
}

void main() {
  testWidgets(
    'QA Season 2 seed persists media, preserves existing profiles, and is idempotent',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final tempRoot = Directory.systemTemp.createTempSync('qa_s2_seed_');
      addTearDown(() {
        if (tempRoot.existsSync()) {
          tempRoot.deleteSync(recursive: true);
        }
      });

      final repo = ProfileRepository(
        appDocumentsDirectoryProvider: () async => tempRoot,
      );
      final provider = ProfileProvider(repository: repo);

      // Seed an existing user profile first to confirm it stays intact.
      const existingProfile = ProfileRecord(
        id: 'existing-user',
        username: 'existing_creator',
        displayName: 'Existing Creator',
        postsCount: 4,
        followersCount: 1200,
        followingCount: 150,
        bio: 'Keep me intact',
        hashtags: '#existing',
        note: '',
        viewsLast30Days: 5000,
        isSampleMetrics: false,
      );
      await provider.saveProfile(existingProfile, makeActive: true);

      final bundle = _FakeAssetBundle();
      final seeded = await QaSeason2Seed.seedIfAbsent(
        provider: provider,
        repository: repo,
        bundle: bundle,
      );
      expect(seeded, isTrue);
      expect(provider.profiles.length, 3);
      expect(provider.activeProfile?.id, qaSeason2ProfileId);
      expect(provider.profiles.any((p) => p.id == 'existing-user'), isTrue);

      final qaProfile = provider.activeProfile!;
      expect(qaProfile.reels.length, 6);
      expect(qaProfile.photoPath, isNotNull);
      expect(File(qaProfile.photoPath!).existsSync(), isTrue);
      for (final reel in qaProfile.reels) {
        expect(reel.videoUrl.startsWith(tempRoot.path), isTrue);
        expect(File(reel.videoUrl).existsSync(), isTrue);
        expect(reel.thumbnailUrl.startsWith(tempRoot.path), isTrue);
        expect(File(reel.thumbnailUrl).existsSync(), isTrue);
      }

      // Modify a field and re-run seedIfAbsent to verify idempotency.
      final editedProfile = qaProfile.copyWith(displayName: 'Edited QA S2');
      await provider.saveProfile(editedProfile, makeActive: true);

      final reseeded = await QaSeason2Seed.seedIfAbsent(
        provider: provider,
        repository: repo,
        bundle: bundle,
      );
      expect(reseeded, isFalse);
      expect(provider.activeProfile?.displayName, 'Edited QA S2');
      expect(provider.activeProfile?.reels.length, 6);
    },
  );

  testWidgets(
    'QA Season 2 sort orders, date filters, Viewer/Insights parity, zeros, and withheld audience',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final fakeVideo = _FakeVideoPlayerPlatform();
      final prevPlatform = VideoPlayerPlatform.instance;
      VideoPlayerPlatform.instance = fakeVideo;
      addTearDown(() => VideoPlayerPlatform.instance = prevPlatform);

      final tempRoot = Directory.systemTemp.createTempSync('qa_s2_ui_');
      addTearDown(() {
        if (tempRoot.existsSync()) {
          tempRoot.deleteSync(recursive: true);
        }
      });

      final repo = ProfileRepository(
        appDocumentsDirectoryProvider: () async => tempRoot,
      );
      final provider = ProfileProvider(repository: repo);
      await QaSeason2Seed.seedIfAbsent(
        provider: provider,
        repository: repo,
        bundle: _FakeAssetBundle(),
      );

      final qaReels = provider.activeProfile!.reels;

      // Verify distinct sort orders across Latest, Views, Viewers, and Follows.
      final byLatest = [...qaReels]
        ..sort(
          (a, b) => (b.publishedAt ?? DateTime(0)).compareTo(
            a.publishedAt ?? DateTime(0),
          ),
        );
      final byViews = [...qaReels]
        ..sort((a, b) => b.viewCount.compareTo(a.viewCount));
      final byViewers = [...qaReels]
        ..sort(
          (a, b) =>
              (b.insights.viewers ?? 0).compareTo(a.insights.viewers ?? 0),
        );
      final byFollows = [...qaReels]
        ..sort(
          (a, b) =>
              (b.insights.follows ?? 0).compareTo(a.insights.follows ?? 0),
        );

      final latestIds = byLatest.map((r) => r.id).toList();
      final viewsIds = byViews.map((r) => r.id).toList();
      final viewersIds = byViewers.map((r) => r.id).toList();
      final followsIds = byFollows.map((r) => r.id).toList();

      expect(latestIds, isNot(equals(viewsIds)));
      expect(viewsIds, isNot(equals(viewersIds)));
      expect(viewersIds, isNot(equals(followsIds)));
      expect(latestIds, isNot(equals(followsIds)));

      // Verify Reel 1 Viewer -> Reel insights parity.
      final reel1 = qaReels.firstWhere((r) => r.id == 'qa-s2-reel-1');
      await tester.pumpWidget(
        _wrapWithApp(provider, ReelViewerScreen(reel: reel1)),
      );
      await tester.pumpAndSettle();

      expect(fakeVideo.initializedDataSources, isNotEmpty);
      expect(find.text('14.2K'), findsOneWidget);
      expect(find.text('2.2K'), findsOneWidget);

      await tester.tap(find.byTooltip('Reel insights'));
      await tester.pumpAndSettle();
      expect(find.byType(ReelInsightsScreen), findsOneWidget);
      expect(find.text('14.2K'), findsWidgets);
      expect(find.text('2.2K'), findsWidgets);

      // Verify Reel 5 genuine zeros in ReelInsightsScreen.
      final reel5 = qaReels.firstWhere((r) => r.id == 'qa-s2-reel-5');
      await tester.pumpWidget(
        _wrapWithApp(provider, ReelInsightsScreen(reel: reel5)),
      );
      await tester.pumpAndSettle();
      expect(find.text('No analytics available'), findsNothing);
      expect(find.text('0'), findsWidgets);

      // Verify Reel 6 withheld audience demographics in ReelInsightsScreen.
      final reel6 = qaReels.firstWhere((r) => r.id == 'qa-s2-reel-6');
      await tester.pumpWidget(
        _wrapWithApp(provider, ReelInsightsScreen(reel: reel6)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Audience'));
      await tester.pumpAndSettle();
      expect(find.textContaining('fewer than 100 accounts'), findsOneWidget);

      // Verify Dashboard date filter changes account-level summary.
      await tester.pumpWidget(_wrapWithApp(provider, const DashboardScreen()));
      await tester.pumpAndSettle();
      // Default is 30 days -> 1,420,000 views
      expect(find.text('1,420,000'), findsWidgets);
      await tester.tap(find.text('30 days'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('7 days'));
      await tester.pumpAndSettle();
      expect(find.text('485,000'), findsWidgets);
    },
  );
}
