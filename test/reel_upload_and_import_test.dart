import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Models/reel.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/View/Settings/add_reel_screen.dart';
import 'package:instagram/View/Settings/widgets/thumbnail_crop_sheet.dart';
import 'package:instagram/View_Model/provider/profile_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

final class _FakeVideoPlayerPlatform extends VideoPlayerPlatform {
  int _nextId = 1;

  @override
  Future<void> init() async {}

  @override
  Future<void> dispose(int textureId) async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async =>
      _nextId++;

  @override
  Future<int?> create(DataSource dataSource) async => _nextId++;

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
          duration: const Duration(seconds: 30),
          size: const Size(1080, 1920),
        ),
      ]);

  @override
  Widget buildView(int textureId) => const SizedBox.expand();

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();
}

Widget _wrap(
  ProfileProvider provider,
  Widget child, {
  double width = 390,
  double textScale = 1.0,
}) {
  return ChangeNotifierProvider<ProfileProvider>.value(
    value: provider,
    child: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 844),
        textScaler: TextScaler.linear(textScale),
      ),
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        ensureScreenSize: true,
        builder: (_, _) => MaterialApp(
          theme: ThemeData(),
          home: child,
        ),
      ),
    ),
  );
}

void main() {
  late Directory tempRoot;
  late VideoPlayerPlatform previousVideoPlatform;

  setUp(() {
    previousVideoPlatform = VideoPlayerPlatform.instance;
    VideoPlayerPlatform.instance = _FakeVideoPlayerPlatform();
    SharedPreferences.setMockInitialValues({});
    tempRoot = Directory.systemTemp.createTempSync('reel_gallery_only_test_');
  });

  tearDown(() {
    VideoPlayerPlatform.instance = previousVideoPlatform;
    if (tempRoot.existsSync()) {
      tempRoot.deleteSync(recursive: true);
    }
  });

  testWidgets(
    'AddReelScreen supports gallery video & thumbnail upload, replace/remove, crop, and persistence after restart',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(const Size(800, 600)));
      final repo = ProfileRepository(
        appDocumentsDirectoryProvider: () async => tempRoot,
      );
      final provider = ProfileProvider(repository: repo);
      await provider.load();
      await provider.saveProfile(
        ProfileRecord(
          id: 'p1',
          username: 'creator_one',
          displayName: 'Creator One',
          bio: 'Bio',
          hashtags: '',
          postsCount: 0,
          followersCount: 100,
          followingCount: 50,
          viewsLast30Days: 0,
          reels: const <Reel>[],
        ),
      );

      final videoFile = File('${tempRoot.path}${Platform.pathSeparator}vid.mp4')
        ..writeAsBytesSync([1, 2, 3, 4]);
      final galleryThumb = File(
        '${tempRoot.path}${Platform.pathSeparator}custom.webp',
      )..writeAsBytesSync([50, 60]);
      final badThumb = File('${tempRoot.path}${Platform.pathSeparator}anim.gif')
        ..writeAsBytesSync([70, 80]);

      String? nextPosterPath = badThumb.path;

      await tester.pumpWidget(
        _wrap(
          provider,
          AddReelScreen(
            profileId: 'p1',
            username: 'creator_one',
            pickVideo: () async => videoFile.path,
            pickPoster: () async => nextPosterPath,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Removed Instagram import & auto-thumbnail controls are absent
      expect(find.text('Import from Instagram'), findsNothing);
      expect(find.text('Generate Thumbnail from Video'), findsNothing);
      expect(find.byKey(const ValueKey('thumbnail-frame-slider')), findsNothing);
      expect(find.text('Upload Video from Gallery'), findsOneWidget);
      expect(find.text('Upload Thumbnail from Gallery'), findsOneWidget);
      expect(find.text('No poster selected (placeholder shown)'), findsOneWidget);

      // 2. Pick video -> shows Preview Video, Replace Video, Remove Video
      await tester.tap(find.byKey(const ValueKey('pick-reel-video-button')));
      await tester.pumpAndSettle();
      expect(find.text('Preview Video'), findsOneWidget);
      expect(find.text('Replace Video'), findsOneWidget);
      expect(find.text('Remove Video'), findsOneWidget);

      // 3. Remove video -> returns to Upload Video from Gallery, then re-pick
      await tester.ensureVisible(
        find.byKey(const ValueKey('clear-reel-video-button')),
      );
      await tester.tap(find.byKey(const ValueKey('clear-reel-video-button')));
      await tester.pumpAndSettle();
      expect(find.text('Upload Video from Gallery'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('pick-reel-video-button')),
      );
      await tester.tap(find.byKey(const ValueKey('pick-reel-video-button')));
      await tester.pumpAndSettle();

      // 4. Reject unsupported image format (.gif) and preserve placeholder
      await tester.ensureVisible(
        find.byKey(const ValueKey('pick-reel-poster-button')),
      );
      await tester.tap(find.byKey(const ValueKey('pick-reel-poster-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('media-upload-error')), findsOneWidget);
      expect(find.text('No poster selected (placeholder shown)'), findsOneWidget);

      // 5. Pick valid WebP thumbnail -> shows Replace Thumbnail, Crop & Reposition, Remove Thumbnail
      nextPosterPath = galleryThumb.path;
      await tester.tap(find.byKey(const ValueKey('pick-reel-poster-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('media-upload-error')), findsNothing);
      expect(find.text('Custom poster selected'), findsOneWidget);
      expect(find.text('Replace Thumbnail'), findsOneWidget);
      expect(find.text('Crop & Reposition'), findsOneWidget);
      expect(find.text('Remove Thumbnail'), findsOneWidget);

      // 6. Open Crop & Reposition sheet and cancel cleanly
      await tester.ensureVisible(
        find.byKey(const ValueKey('crop-reel-poster-button')),
      );
      await tester.tap(find.byKey(const ValueKey('crop-reel-poster-button')));
      await tester.pumpAndSettle();
      expect(find.byType(ThumbnailCropSheet), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // 7. Save reel and verify persistence across restart
      await tester.ensureVisible(
        find.byKey(const ValueKey('save-reel-button')),
      );
      await tester.tap(find.byKey(const ValueKey('save-reel-button')));
      await tester.pumpAndSettle();

      final saved = provider.activeProfile!.reels.single;
      expect(saved.videoUrl, contains('reel_videos'));
      expect(saved.thumbnailUrl, contains('reel_posters'));

      // Simulate restart with fresh ProfileProvider
      final restartedProvider = ProfileProvider(repository: repo);
      await restartedProvider.load();
      final reloaded = restartedProvider.activeProfile!.reels.single;
      expect(reloaded.id, saved.id);
      expect(reloaded.videoUrl, saved.videoUrl);
      expect(reloaded.thumbnailUrl, saved.thumbnailUrl);
    },
  );

  testWidgets(
    'Edit Reel replaces thumbnail while preserving reel ID and analytics',
    (tester) async {
      final repo = ProfileRepository(
        appDocumentsDirectoryProvider: () async => tempRoot,
      );
      final provider = ProfileProvider(repository: repo);
      await provider.load();

      final initialPoster = File(
        '${tempRoot.path}${Platform.pathSeparator}old.png',
      )..writeAsBytesSync([1, 2, 3]);
      final nextPoster = File(
        '${tempRoot.path}${Platform.pathSeparator}new.jpg',
      )..writeAsBytesSync([4, 5, 6]);
      final videoFile = File('${tempRoot.path}${Platform.pathSeparator}vid.mp4')
        ..writeAsBytesSync([7, 8, 9]);

      const existingReel = Reel(
        id: 'reel-edit-1',
        videoUrl: 'assets/videos/sample.mp4',
        thumbnailUrl: '',
        viewCount: 1200,
        title: 'Original Title',
        metrics: ReelMetrics(likes: 88, comments: 12, shares: 9, saves: 5),
      );

      await provider.saveProfile(
        ProfileRecord(
          id: 'p1',
          username: 'creator_one',
          displayName: 'Creator One',
          bio: 'Bio',
          hashtags: '',
          postsCount: 1,
          followersCount: 100,
          followingCount: 50,
          viewsLast30Days: 1200,
          reels: const <Reel>[existingReel],
        ),
      );

      var posterCall = 0;
      await tester.pumpWidget(
        _wrap(
          provider,
          AddReelScreen(
            profileId: 'p1',
            existingReel: existingReel,
            username: 'creator_one',
            pickVideo: () async => videoFile.path,
            pickPoster: () async {
              posterCall++;
              return posterCall == 1 ? initialPoster.path : nextPoster.path;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('pick-reel-poster-button')));
      await tester.pumpAndSettle();
      expect(find.text('Custom poster selected'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('pick-reel-poster-button')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('save-reel-button')),
      );
      await tester.tap(find.byKey(const ValueKey('save-reel-button')));
      await tester.pumpAndSettle();

      final updated = provider.activeProfile!.reels.single;
      expect(updated.id, 'reel-edit-1');
      expect(updated.metrics.likes, 88);
      expect(updated.metrics.shares, 9);
      expect(updated.thumbnailUrl, contains('reel_posters'));
    },
  );

  testWidgets(
    'ReelMediaUploadSection renders without overflow at 320, 360, 390, 411, 430 dp',
    (tester) async {
      final repo = ProfileRepository(
        appDocumentsDirectoryProvider: () async => tempRoot,
      );
      final provider = ProfileProvider(repository: repo);
      await provider.load();

      for (final width in [320.0, 360.0, 390.0, 411.0, 430.0]) {
        await tester.binding.setSurfaceSize(Size(width, 844));
        await tester.pumpWidget(
          _wrap(
            provider,
            const AddReelScreen(profileId: 'p1', username: 'responsive_user'),
            width: width,
            textScale: width == 320.0 ? 1.5 : 1.0,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await tester.binding.setSurfaceSize(const Size(800, 600));
    },
  );
}
