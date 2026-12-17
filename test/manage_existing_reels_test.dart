import 'dart:async';
import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Repository/profile_reels_repository.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/View/Profile/profile_screen.dart';
import 'package:instagram/View/Profile/widgets/profile_dashboard_card.dart';
import 'package:instagram/View/Reels/reel_insights_screen.dart';
import 'package:instagram/View/Reels/reel_viewer_screen.dart';
import 'package:instagram/View/Settings/add_reel_screen.dart';
import 'package:instagram/View/Settings/profile_settings_screen.dart';
import 'package:instagram/View/Settings/reel_analytics_editor_screen.dart';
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
  Stream<VideoEvent> videoEventsFor(int textureId) => const Stream.empty();
}

final class _FakeProfileStorage implements ProfileStorage {
  String? raw;
  bool shouldFailWrite = false;

  @override
  Future<String?> readRaw() async => raw;

  @override
  Future<void> writeRaw(String value) async {
    if (shouldFailWrite) {
      throw StateError('Disk write failure');
    }
    raw = value;
  }
}

const _tinyPngBytes = <int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late Directory docsDir;
  late Directory galleryDir;
  late _FakeVideoPlayerPlatform fakeVideo;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempRoot = Directory.systemTemp.createTempSync('manage_reels_test_');
    docsDir = Directory('${tempRoot.path}/docs')..createSync(recursive: true);
    galleryDir = Directory('${tempRoot.path}/gallery')
      ..createSync(recursive: true);
    fakeVideo = _FakeVideoPlayerPlatform();
    VideoPlayerPlatform.instance = fakeVideo;
  });

  tearDown(() async {
    if (tempRoot.existsSync()) {
      tempRoot.deleteSync(recursive: true);
    }
  });

  Future<ProfileProvider> createLoadedProvider(
    _FakeProfileStorage storage,
  ) async {
    final repo = ProfileRepository(
      storage: storage,
      appDocumentsDirectoryProvider: () async => docsDir,
    );
    final provider = ProfileProvider(repository: repo);
    await provider.load();
    return provider;
  }

  testWidgets(
    'Edit -> save -> reopen, replace video preserving analytics, and media cleanup',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final galleryVideo1 = File('${galleryDir.path}/first.mp4')
        ..writeAsBytesSync([0, 1, 2]);
      final galleryVideo2 = File('${galleryDir.path}/second.mp4')
        ..writeAsBytesSync([3, 4, 5]);
      final galleryPoster1 = File('${galleryDir.path}/poster1.png')
        ..writeAsBytesSync(_tinyPngBytes);
      final galleryPoster2 = File('${galleryDir.path}/poster2.png')
        ..writeAsBytesSync(_tinyPngBytes);

      final storage = _FakeProfileStorage();
      var provider = await createLoadedProvider(storage);

      // Persist an initial app-owned video & poster on a custom reel, and
      // share poster1 with a second profile to verify shared-media preservation.
      final ownedVideo1 = await provider.persistReelVideo(galleryVideo1.path);
      final ownedPoster1 = await provider.persistReelPoster(
        galleryPoster1.path,
      );
      final customReel = demoProfileReels.first.copyWith(
        id: 'custom-reel-1',
        title: 'Original Title',
        caption: 'Original caption',
        videoUrl: ownedVideo1,
        thumbnailUrl: ownedPoster1,
      );
      final secondProfile = ProfileRecord(
        id: 'second-profile',
        username: 'other_user',
        displayName: 'Other User',
        postsCount: 1,
        followersCount: 10,
        followingCount: 2,
        bio: 'Other bio',
        hashtags: '#other',
        reels: [
          demoProfileReels[1].copyWith(
            id: 'shared-poster-reel',
            thumbnailUrl: ownedPoster1,
          ),
        ],
      );
      await provider.saveProfile(secondProfile, makeActive: false);
      await provider.saveProfile(
        provider.activeProfile!.copyWith(
          reels: [customReel, ...demoProfileReels],
        ),
      );

      var pickVideoCall = 0;
      var pickPosterCall = 0;
      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>.value(
          value: provider,
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, _) => MaterialApp(
              home: ProfileSettingsScreen(
                pickVideo: () async =>
                    pickVideoCall++ == 0 ? null : galleryVideo2.path,
                pickPoster: () async =>
                    pickPosterCall++ == 0 ? null : galleryPoster2.path,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open Profile -> Reel analytics -> tap custom-reel-1.
      await tester.tap(
        find.byKey(const ValueKey('profile-card-${ProfileRecord.defaultId}')),
      );
      await tester.pumpAndSettle();

      final reelRow = find.byKey(const ValueKey('edit-reel-custom-reel-1'));
      await tester.ensureVisible(reelRow);
      await tester.pumpAndSettle();
      await tester.tap(reelRow);
      await tester.pumpAndSettle();

      expect(find.byType(AddReelScreen), findsOneWidget);
      expect(find.text('Edit reel'), findsOneWidget);
      expect(find.text('Edit details'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('add-reel-advanced-analytics-button')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('delete-reel-button')), findsOneWidget);

      // Cancel video & poster picks once -> draft stays unchanged.
      await tester.tap(find.byKey(const ValueKey('pick-reel-video-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pick-reel-poster-button')));
      await tester.pumpAndSettle();

      // Now pick replacement video & poster, and verify preview updates.
      await tester.tap(find.byKey(const ValueKey('pick-reel-video-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pick-reel-poster-button')));
      await tester.pumpAndSettle();
      expect(
        fakeVideo.initializedDataSources.any(
          (src) => src.contains('second.mp4'),
        ),
        isTrue,
      );

      // Edit details without touching analytics.
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-title')),
        'Updated Title',
      );
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-caption')),
        'Updated caption',
      );
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-date')),
        '2026-12-04',
      );

      // Open Edit analytics and verify it opens ReelAnalyticsEditorScreen.
      final editAnalytics = find.byKey(
        const ValueKey('add-reel-advanced-analytics-button'),
      );
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -800),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(editAnalytics);
      await tester.pumpAndSettle();
      await tester.tap(editAnalytics);
      await tester.pumpAndSettle();
      expect(find.byType(ReelAnalyticsEditorScreen), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('save-reel-analytics-button')),
      );
      await tester.pumpAndSettle();

      // Save changes under same profile & reel IDs (no duplicate).
      await tester.tap(find.byKey(const ValueKey('save-reel-button')));
      await tester.pumpAndSettle();

      final savedReels = provider.activeProfile!.reels;
      expect(savedReels.where((r) => r.id == 'custom-reel-1').length, 1);
      final updated = savedReels.firstWhere((r) => r.id == 'custom-reel-1');
      expect(updated.title, 'Updated Title');
      expect(updated.caption, 'Updated caption');
      expect(updated.publishedAt, DateTime.utc(2026, 12, 4));
      expect(updated.metrics.likes, customReel.metrics.likes);
      expect(updated.viewCount, customReel.viewCount);
      expect(updated.videoUrl, isNot(ownedVideo1));
      expect(updated.thumbnailUrl, isNot(ownedPoster1));

      // Unreferenced old app-owned video was deleted; shared poster and gallery
      // originals were preserved!
      expect(File(ownedVideo1).existsSync(), isFalse);
      expect(File(ownedPoster1).existsSync(), isTrue);
      expect(galleryVideo1.existsSync(), isTrue);
      expect(galleryVideo2.existsSync(), isTrue);

      // Open ProfileScreen -> verify grid, Viewer, Insights & Dashboard Content.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>.value(
          value: provider,
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, _) => const MaterialApp(home: ProfileScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('custom-reel-1')));
      await tester.pumpAndSettle();
      expect(find.byType(ReelViewerScreen), findsOneWidget);
      expect(find.textContaining('Updated caption'), findsOneWidget);

      await tester.tap(find.byTooltip('Reel insights'));
      await tester.pumpAndSettle();
      expect(find.byType(ReelInsightsScreen), findsOneWidget);
      expect(find.text('9.2K'), findsOneWidget);

      // Dashboard -> Content -> Insights also reflects updated reel.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ProfileDashboardCard));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Content'));
      await tester.pumpAndSettle();
      expect(find.text('Updated Title'), findsOneWidget);

      // Restart with new provider backed by same storage -> edits persist.
      provider = await createLoadedProvider(storage);
      final reloaded = provider.activeProfile!.reels.firstWhere(
        (r) => r.id == 'custom-reel-1',
      );
      expect(reloaded.title, 'Updated Title');
      expect(reloaded.caption, 'Updated caption');
      expect(
        provider.profiles
            .firstWhere((p) => p.id == 'second-profile')
            .reels
            .length,
        1,
      );
    },
  );

  testWidgets(
    'Failed replacement preserves draft and committed reel; cancel and confirm delete update all views and handle open routes gracefully',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final galleryVideo = File('${galleryDir.path}/keep.mp4')
        ..writeAsBytesSync([1, 2, 3]);
      final newGalleryVideo = File('${galleryDir.path}/new_attempt.mp4')
        ..writeAsBytesSync([4, 5, 6]);

      final storage = _FakeProfileStorage();
      var provider = await createLoadedProvider(storage);
      final ownedVideo = await provider.persistReelVideo(galleryVideo.path);
      final targetReel = demoProfileReels.first.copyWith(
        id: 'delete-me-reel',
        title: 'Delete Me Reel',
        videoUrl: ownedVideo,
      );
      final secondProfile = ProfileRecord(
        id: 'second-profile',
        username: 'second_user',
        displayName: 'Second User',
        postsCount: 1,
        followersCount: 10,
        followingCount: 2,
        bio: 'Second bio',
        hashtags: '#second',
        reels: [demoProfileReels[1].copyWith(id: 'other-profile-reel')],
      );
      await provider.saveProfile(secondProfile, makeActive: false);
      await provider.saveProfile(
        provider.activeProfile!.copyWith(
          reels: [targetReel, ...demoProfileReels],
        ),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>.value(
          value: provider,
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, _) => MaterialApp(
              home: ProfileSettingsScreen(
                pickVideo: () async => newGalleryVideo.path,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open editor for delete-me-reel and trigger failed save.
      await tester.tap(
        find.byKey(const ValueKey('profile-card-${ProfileRecord.defaultId}')),
      );
      await tester.pumpAndSettle();

      final reelRow = find.byKey(const ValueKey('edit-reel-delete-me-reel'));
      await tester.ensureVisible(reelRow);
      await tester.pumpAndSettle();
      await tester.tap(reelRow);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('pick-reel-video-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('add-reel-field-title')),
        'Unsaved Failed Title',
      );
      storage.shouldFailWrite = true;
      await tester.tap(find.byKey(const ValueKey('save-reel-button')));
      await tester.pumpAndSettle();

      // Draft preserved, error shown, committed reel still uses ownedVideo!
      expect(find.byKey(const ValueKey('add-reel-error')), findsOneWidget);
      expect(find.text('Unsaved Failed Title'), findsOneWidget);
      expect(
        provider.activeProfile!.reels
            .firstWhere((r) => r.id == 'delete-me-reel')
            .videoUrl,
        ownedVideo,
      );
      expect(File(ownedVideo).existsSync(), isTrue);

      // Re-enable writes, test Cancel Delete -> reel remains intact.
      storage.shouldFailWrite = false;
      final deleteBtn = find.byKey(const ValueKey('delete-reel-button'));
      await tester.dragUntilVisible(
        deleteBtn,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();
      expect(find.text('Delete "Delete Me Reel"?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('cancel-delete-reel-button')));
      await tester.pumpAndSettle();
      expect(
        provider.activeProfile!.reels.any((r) => r.id == 'delete-me-reel'),
        isTrue,
      );

      // Confirm Delete -> removed from Profile grid, Dashboard Content,
      // Insights strip, app-owned media deleted, second profile untouched.
      await tester.dragUntilVisible(
        deleteBtn,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('confirm-delete-reel-button')),
      );
      await tester.pumpAndSettle();

      expect(
        provider.activeProfile!.reels.any((r) => r.id == 'delete-me-reel'),
        isFalse,
      );
      expect(File(ownedVideo).existsSync(), isFalse);
      expect(galleryVideo.existsSync(), isTrue);

      // Open ProfileScreen -> grid & Dashboard Content & Insights.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>.value(
          value: provider,
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, _) => const MaterialApp(home: ProfileScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(ProfileDashboardCard));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Content'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Me Reel'), findsNothing);

      // Open Insights for remaining reel -> thumbnail strip has 3 reels, not 4.
      await tester.tap(find.text('Big Buck Bunny trailer'));
      await tester.pumpAndSettle();
      expect(find.byType(ReelInsightsScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('insights-strip-item-3')), findsNothing);

      // Restart -> deletion persists & second profile's reel remains intact.
      provider = await createLoadedProvider(storage);
      expect(
        provider.activeProfile!.reels.any((r) => r.id == 'delete-me-reel'),
        isFalse,
      );
      expect(
        provider.profiles
            .firstWhere((p) => p.id == 'second-profile')
            .reels
            .single
            .id,
        'other-profile-reel',
      );
    },
  );

  testWidgets(
    'Open ReelViewerScreen and ReelInsightsScreen handle a deleted reel gracefully',
    (tester) async {
      final storage = _FakeProfileStorage();
      final provider = await createLoadedProvider(storage);
      final target = provider.activeProfile!.reels.first;

      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>.value(
          value: provider,
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, _) =>
                MaterialApp(home: ReelViewerScreen(reel: target)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await provider.deleteReelFromProfile(ProfileRecord.defaultId, target.id);
      await tester.pumpAndSettle();
      expect(find.text('This reel is no longer available.'), findsOneWidget);

      final second = provider.activeProfile!.reels.first;
      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>.value(
          value: provider,
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, _) => MaterialApp(
              home: ReelInsightsScreen(
                reel: second,
                entryMode: ReelInsightsEntryMode.viewer,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await provider.deleteReelFromProfile(ProfileRecord.defaultId, second.id);
      await tester.pumpAndSettle();
      expect(find.text('This reel is no longer available.'), findsOneWidget);
    },
  );
}
