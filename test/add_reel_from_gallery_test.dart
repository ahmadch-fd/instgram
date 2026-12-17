import 'dart:async';
import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Core/app.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Repository/profile_reels_repository.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/View/Dashboard/dashboard_screen.dart';
import 'package:instagram/View/Profile/widgets/profile_dashboard_card.dart';
import 'package:instagram/View/Reels/reel_insights_screen.dart';
import 'package:instagram/View/Reels/reel_viewer_screen.dart';
import 'package:instagram/View/Reels/widgets/reel_video_player.dart';
import 'package:instagram/View/Settings/add_reel_screen.dart';
import 'package:instagram/View/Settings/profile_settings_screen.dart';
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

final class _FailingStorage implements ProfileStorage {
  @override
  Future<String?> readRaw() async => null;

  @override
  Future<void> writeRaw(String value) async {
    throw StateError('Simulated save failure');
  }
}

void main() {
  testWidgets(
    'Add reel from gallery -> save -> playback -> Insights -> restart with profile isolation',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final fakeVideo = _FakeVideoPlayerPlatform();
      final prevPlatform = VideoPlayerPlatform.instance;
      VideoPlayerPlatform.instance = fakeVideo;
      addTearDown(() => VideoPlayerPlatform.instance = prevPlatform);

      final tempRoot = Directory.systemTemp.createTempSync('ig_reel_test_');
      final video1 = File('${tempRoot.path}/clip1.mp4')
        ..writeAsBytesSync(const [0, 1, 2, 3]);
      final video2 = File('${tempRoot.path}/clip2.mp4')
        ..writeAsBytesSync(const [4, 5, 6, 7]);
      final poster = File('${tempRoot.path}/poster.png')
        ..writeAsBytesSync(
          File('assets/images/profile_screen/blue_dot.png').readAsBytesSync(),
        );
      final appDocs = Directory('${tempRoot.path}/app_docs')..createSync();
      addTearDown(() async {
        PaintingBinding.instance.imageCache.clear();
        PaintingBinding.instance.imageCache.clearLiveImages();
        try {
          if (tempRoot.existsSync()) {
            tempRoot.deleteSync(recursive: true);
          }
        } catch (_) {}
      });

      final repo = ProfileRepository(
        appDocumentsDirectoryProvider: () async => appDocs,
      );

      var videoPickCount = 0;
      Future<String?> pickVideo() async {
        videoPickCount++;
        return videoPickCount == 1 ? video1.path : video2.path;
      }

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => ProfileProvider(repository: repo)..load(),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, _) => MaterialApp(
              home: ProfileSettingsScreen(
                pickVideo: pickVideo,
                pickPoster: () async => poster.path,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final provider = tester
          .element(find.byType(ProfileSettingsScreen))
          .read<ProfileProvider>();
      // Seed a second profile to verify profile isolation.
      await provider.saveProfile(
        const ProfileRecord(
          id: 'isolated-profile',
          username: 'otheruser',
          displayName: 'Other User',
          postsCount: 1,
          followersCount: 10,
          followingCount: 5,
          bio: 'Other',
          hashtags: '#other',
          reels: [],
        ),
        makeActive: false,
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('profile-card-${ProfileRecord.defaultId}')),
      );
      await tester.pumpAndSettle();

      final addReelBtn = find.byKey(const ValueKey('add-reel-button'));
      await tester.ensureVisible(addReelBtn);
      await tester.pumpAndSettle();
      await tester.tap(addReelBtn);
      await tester.pumpAndSettle();

      expect(find.byType(AddReelScreen), findsOneWidget);
      expect(find.textContaining('Demo analytics'), findsNothing);

      // Pick first video, then change to second video.
      await tester.tap(find.byKey(const ValueKey('pick-reel-video-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        find.byKey(const ValueKey('add-reel-video-preview')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('pick-reel-video-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Verify placeholder text before poster pick, then pick poster.
      expect(
        find.text('No poster selected (placeholder shown)'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('pick-reel-poster-button')));
      await tester.pump();
      expect(find.text('Custom poster selected'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-title')),
        'Gallery Reel',
      );
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-caption')),
        'Shot on phone',
      );
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-date')),
        '2026-12-05',
      );
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-views')),
        '12500',
      );
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-likes')),
        '420',
      );
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-comments')),
        '15',
      );
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-shares')),
        '80',
      );
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-audience-followers')),
        '60',
      );
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-audience-nonfollowers')),
        '40',
      );

      await tester.tap(find.byKey(const ValueKey('save-reel-button')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // Verify Profile 1 got the new reel and Profile 2 stayed isolated.
      final updatedDefault = provider.profiles.firstWhere(
        (p) => p.id == ProfileRecord.defaultId,
      );
      final updatedIsolated = provider.profiles.firstWhere(
        (p) => p.id == 'isolated-profile',
      );
      expect(updatedDefault.reels.length, demoProfileReels.length + 1);
      expect(updatedIsolated.reels, isEmpty);

      final addedReel = updatedDefault.reels.first;
      expect(addedReel.title, 'Gallery Reel');
      expect(addedReel.videoUrl, contains('reel_videos'));
      expect(addedReel.thumbnailUrl, contains('reel_posters'));
      expect(File(addedReel.videoUrl).existsSync(), isTrue);
      expect(File(addedReel.thumbnailUrl).existsSync(), isTrue);

      // Restart app and verify grid, video playback, Dashboard Content, and Insights.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(MyApp(profileRepository: repo));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('12.5K'), findsOneWidget);
      final newTile = find.byKey(ValueKey(addedReel.id));
      await tester.ensureVisible(newTile);
      await tester.pump();
      await tester.tap(newTile);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(ReelViewerScreen), findsOneWidget);
      expect(find.byType(ReelVideoPlayer), findsOneWidget);
      expect(
        fakeVideo.initializedDataSources.any(
          (uri) => uri.contains('reel_videos'),
        ),
        isTrue,
      );
      expect(find.text('420'), findsOneWidget);
      expect(find.text('80'), findsOneWidget);

      // Open Insights from Viewer.
      await tester.tap(find.byTooltip('Reel insights'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(ReelInsightsScreen), findsOneWidget);
      await tester.tap(find.text('Engagement'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('420'), findsNWidgets(2));
      expect(find.text('80'), findsNWidgets(2));

      // Back to Profile -> Dashboard Content -> Insights from Dashboard.
      await tester.tap(
        find.descendant(
          of: find.byType(ReelInsightsScreen),
          matching: find.byTooltip('Back'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(
        find.descendant(
          of: find.byType(ReelViewerScreen),
          matching: find.byTooltip('Back'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      final dashboardCard = find.byType(ProfileDashboardCard);
      await tester.ensureVisible(dashboardCard);
      await tester.pump();
      await tester.tap(dashboardCard);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(DashboardScreen), findsOneWidget);
      await tester.tap(find.text('Content'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      final contentRow = find.byKey(
        ValueKey('dashboard-content-reel-row-${addedReel.id}'),
      );
      expect(contentRow, findsOneWidget);
      await tester.tap(contentRow);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(ReelInsightsScreen), findsOneWidget);
    },
  );

  testWidgets(
    'Cancelled pick and failed save preserve existing reels and draft',
    (tester) async {
      final repo = ProfileRepository(storage: _FailingStorage());
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => ProfileProvider(repository: repo)..load(),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, _) => MaterialApp(
              home: AddReelScreen(
                profileId: ProfileRecord.defaultId,
                username: 'regitmatrix',
                pickVideo: () async => null,
                pickPoster: () async => null,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Cancelled picks keep form clean and reels intact.
      await tester.tap(find.byKey(const ValueKey('pick-reel-video-button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('add-reel-video-preview')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('pick-reel-poster-button')));
      await tester.pumpAndSettle();
      expect(
        find.text('No poster selected (placeholder shown)'),
        findsOneWidget,
      );

      // Trying to save without a video shows validation error and preserves existing reels.
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-title')),
        'Draft Title',
      );
      await tester.tap(find.byKey(const ValueKey('save-reel-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('add-reel-error')), findsOneWidget);
      expect(find.text('Draft Title'), findsOneWidget);

      final provider = tester
          .element(find.byType(AddReelScreen))
          .read<ProfileProvider>();
      expect(provider.activeProfile?.reels.length, demoProfileReels.length);

      // Even with a valid video, a failing save preserves the draft and existing reels.
      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => ProfileProvider(repository: repo)..load(),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, _) => MaterialApp(
              home: AddReelScreen(
                profileId: ProfileRecord.defaultId,
                username: 'regitmatrix',
                pickVideo: () async => 'assets/fake_video.mp4',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pick-reel-video-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-title')),
        'Unsaved Reel Draft',
      );
      await tester.tap(find.byKey(const ValueKey('save-reel-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('add-reel-error')), findsOneWidget);
      expect(find.text('Unsaved Reel Draft'), findsOneWidget);
      expect(
        tester
            .element(find.byType(AddReelScreen))
            .read<ProfileProvider>()
            .activeProfile
            ?.reels
            .length,
        demoProfileReels.length,
      );
    },
  );

  for (final width in [320.0, 390.0]) {
    testWidgets(
      'AddReelScreen fits at ${width.toInt()}dp with 2.0x text and keyboard open',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetViewInsets);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpWidget(
          ChangeNotifierProvider<ProfileProvider>(
            create: (_) =>
                ProfileProvider(repository: ProfileRepository())..load(),
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              minTextAdapt: true,
              splitScreenMode: true,
              builder: (_, _) => const MaterialApp(
                home: AddReelScreen(profileId: ProfileRecord.defaultId),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AddReelScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
