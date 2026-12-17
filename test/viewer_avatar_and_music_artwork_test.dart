import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Models/reel.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/View/Profile/widgets/profile_avatar.dart';
import 'package:instagram/View/Reels/reel_viewer_screen.dart';
import 'package:instagram/View/Settings/add_reel_screen.dart';
import 'package:instagram/View_Model/provider/profile_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

// 1x1 valid transparent PNG bytes.
const _kValidPng = <int>[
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
    'ReelViewerScreen displays owning profile avatar, updates on photo change, and falls back to person icon',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});

      final prevPlatform = VideoPlayerPlatform.instance;
      VideoPlayerPlatform.instance = _FakeVideoPlayerPlatform();
      addTearDown(() => VideoPlayerPlatform.instance = prevPlatform);

      final tempDir = Directory.systemTemp.createTempSync('viewer_avatar_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });

      final avatar1 = File('${tempDir.path}/avatar1.png')
        ..writeAsBytesSync(_kValidPng);
      final avatar2 = File('${tempDir.path}/avatar2.png')
        ..writeAsBytesSync(_kValidPng);
      final avatarUpdated = File('${tempDir.path}/avatar1_new.png')
        ..writeAsBytesSync(_kValidPng);

      final repo = ProfileRepository(
        appDocumentsDirectoryProvider: () async => tempDir,
      );
      final provider = ProfileProvider(repository: repo);

      const reel1 = Reel(
        id: 'reel-owner-1',
        videoUrl: 'assets/qa_season_2/reel_1.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_1.png',
        viewCount: 100,
        username: 'owner_one',
        isDemo: false,
      );
      const reel2 = Reel(
        id: 'reel-owner-2',
        videoUrl: 'assets/qa_season_2/reel_2.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_2.png',
        viewCount: 200,
        username: 'owner_two',
        isDemo: false,
      );
      const reelNoPhoto = Reel(
        id: 'reel-owner-none',
        videoUrl: 'assets/qa_season_2/reel_3.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_3.png',
        viewCount: 300,
        username: 'owner_none',
        isDemo: false,
      );

      final profile1 = ProfileRecord(
        id: 'profile-1',
        username: 'owner_one',
        displayName: 'Owner One',
        photoPath: avatar1.path,
        postsCount: 1,
        followersCount: 10,
        followingCount: 5,
        bio: '',
        hashtags: '',
        isSampleMetrics: false,
        reels: const [reel1],
      );
      final profile2 = ProfileRecord(
        id: 'profile-2',
        username: 'owner_two',
        displayName: 'Owner Two',
        photoPath: avatar2.path,
        postsCount: 1,
        followersCount: 20,
        followingCount: 5,
        bio: '',
        hashtags: '',
        isSampleMetrics: false,
        reels: const [reel2],
      );
      const profileNone = ProfileRecord(
        id: 'profile-none',
        username: 'owner_none',
        displayName: 'Owner None',
        postsCount: 1,
        followersCount: 0,
        followingCount: 0,
        bio: '',
        hashtags: '',
        isSampleMetrics: false,
        reels: [reelNoPhoto],
      );

      await provider.saveProfile(profile1, makeActive: true);
      await provider.saveProfile(profile2, makeActive: false);
      await provider.saveProfile(profileNone, makeActive: false);

      Widget wrap(Widget child) =>
          ChangeNotifierProvider<ProfileProvider>.value(
            value: provider,
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              minTextAdapt: true,
              splitScreenMode: true,
              ensureScreenSize: true,
              builder: (_, _) => MaterialApp(key: UniqueKey(), home: child),
            ),
          );

      // Owner 1's photo renders inside ProfileAvatar.
      await tester.pumpWidget(wrap(const ReelViewerScreen(reel: reel1)));
      await tester.pumpAndSettle();
      final avatarWidget1 = tester.widget<ProfileAvatar>(
        find.byType(ProfileAvatar),
      );
      expect((avatarWidget1.photo as FileImage).file.path, avatar1.path);

      // Updating Owner 1's profile photo updates ReelViewerScreen immediately.
      await provider.saveProfile(
        profile1.copyWith(photoPath: avatarUpdated.path),
        makeActive: true,
      );
      await tester.pumpAndSettle();
      final avatarWidgetUpdated = tester.widget<ProfileAvatar>(
        find.byType(ProfileAvatar),
      );
      expect(
        (avatarWidgetUpdated.photo as FileImage).file.path,
        avatarUpdated.path,
      );

      // Reel from Owner 2 shows Owner 2's photo (not Owner 1's).
      await tester.pumpWidget(wrap(const ReelViewerScreen(reel: reel2)));
      await tester.pumpAndSettle();
      final avatarWidget2 = tester.widget<ProfileAvatar>(
        find.byType(ProfileAvatar),
      );
      expect((avatarWidget2.photo as FileImage).file.path, avatar2.path);

      // Reel from Owner None falls back to person icon.
      await tester.pumpWidget(wrap(const ReelViewerScreen(reel: reelNoPhoto)));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    },
  );

  testWidgets(
    'Add/Edit Reel custom Music icon persists to app-private storage, renders in ReelViewerScreen, handles cancel/fail, and restores default on remove',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});

      final prevPlatform = VideoPlayerPlatform.instance;
      VideoPlayerPlatform.instance = _FakeVideoPlayerPlatform();
      addTearDown(() => VideoPlayerPlatform.instance = prevPlatform);

      final tempDir = Directory.systemTemp.createTempSync('music_artwork_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });

      final videoFile = File('${tempDir.path}/clip.mp4')
        ..writeAsBytesSync(const [0, 1, 2, 3]);
      final artwork1 = File('${tempDir.path}/art1.png')
        ..writeAsBytesSync(_kValidPng);
      final artwork2 = File('${tempDir.path}/art2.png')
        ..writeAsBytesSync(_kValidPng);

      final repo = ProfileRepository(
        appDocumentsDirectoryProvider: () async => tempDir,
      );
      final provider = ProfileProvider(repository: repo);

      const reelWithoutArt = Reel(
        id: 'reel-no-art',
        videoUrl: 'assets/qa_season_2/reel_2.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_2.png',
        viewCount: 50,
        audioTitle: 'Other audio',
        isDemo: false,
      );
      final existingReel = Reel(
        id: 'reel-with-art',
        videoUrl: videoFile.path,
        thumbnailUrl: '',
        viewCount: 100,
        audioTitle: 'Custom audio title',
        isDemo: false,
      );

      final profile = ProfileRecord(
        id: 'art-profile',
        username: 'art_user',
        displayName: 'Art User',
        postsCount: 2,
        followersCount: 10,
        followingCount: 5,
        bio: '',
        hashtags: '',
        isSampleMetrics: false,
        reels: [existingReel, reelWithoutArt],
      );
      await provider.saveProfile(profile, makeActive: true);

      // 1) Pick custom music artwork, cancel once (preserve), then change & save.
      String? nextPick = artwork1.path;
      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>.value(
          value: provider,
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            ensureScreenSize: true,
            builder: (_, _) => MaterialApp(
              key: UniqueKey(),
              home: AddReelScreen(
                profileId: profile.id,
                existingReel: existingReel,
                username: profile.username,
                pickMusicArtwork: () async => nextPick,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final pickButton = find.byKey(
        const ValueKey('pick-music-artwork-button'),
      );
      await tester.ensureVisible(pickButton);
      await tester.pumpAndSettle();
      expect(find.text('Choose from gallery'), findsOneWidget);

      await tester.tap(pickButton);
      await tester.pumpAndSettle();
      expect(find.text('Change'), findsOneWidget);
      expect(find.text('Remove'), findsOneWidget);

      // Cancelled pick keeps artwork1.
      nextPick = null;
      await tester.tap(pickButton);
      await tester.pumpAndSettle();
      expect(find.text('Change'), findsOneWidget);

      // Save reel -> persisted into app-private reel_music_artwork dir.
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final savedReel = provider.activeProfile!.reels.firstWhere(
        (r) => r.id == 'reel-with-art',
      );
      expect(savedReel.artworkAsset, isNotNull);
      expect(savedReel.artworkAsset!.contains('reel_music_artwork'), isTrue);
      expect(File(savedReel.artworkAsset!).existsSync(), isTrue);
      expect(savedReel.audioTitle, 'Custom audio title');

      // JSON round-trip preserves artworkAsset and keeps null when absent.
      final roundTrip = Reel.fromJson(savedReel.toJson());
      expect(roundTrip.artworkAsset, savedReel.artworkAsset);
      expect(Reel.fromJson(reelWithoutArt.toJson()).artworkAsset, isNull);

      // 2) Verify ReelViewerScreen shows custom artwork with BoxFit.cover, and other reel keeps default icon.
      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>.value(
          value: provider,
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            ensureScreenSize: true,
            builder: (_, _) => MaterialApp(
              key: UniqueKey(),
              home: ReelViewerScreen(reel: savedReel),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final artworkSemantics = find.bySemanticsLabel('Audio artwork');
      final artworkImage = tester.widget<Image>(
        find.descendant(of: artworkSemantics, matching: find.byType(Image)),
      );
      expect(artworkImage.fit, BoxFit.cover);
      expect(
        (artworkImage.image as FileImage).file.path,
        savedReel.artworkAsset,
      );
      expect(find.text('Custom audio title'), findsOneWidget);

      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>.value(
          value: provider,
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            ensureScreenSize: true,
            builder: (_, _) => MaterialApp(
              key: UniqueKey(),
              home: const ReelViewerScreen(reel: reelWithoutArt),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.bySemanticsLabel('Audio artwork'),
          matching: find.byIcon(Icons.music_note_rounded),
        ),
        findsOneWidget,
      );

      // 3) Failed save preserves previous saved artwork.
      final failingProvider = ProfileProvider(
        repository: ProfileRepository(
          storage: _FailingStorage(),
          appDocumentsDirectoryProvider: () async => tempDir,
        ),
        initialProfile: provider.activeProfile,
      );
      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>.value(
          value: failingProvider,
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            ensureScreenSize: true,
            builder: (_, _) => MaterialApp(
              key: UniqueKey(),
              home: AddReelScreen(
                profileId: profile.id,
                existingReel: savedReel,
                username: profile.username,
                pickMusicArtwork: () async => artwork2.path,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(pickButton);
      await tester.pumpAndSettle();
      await tester.tap(pickButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        failingProvider.activeProfile!.reels.first.artworkAsset,
        savedReel.artworkAsset,
      );

      // 4) Remove artwork and save -> restores default music note icon.
      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>.value(
          value: provider,
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            ensureScreenSize: true,
            builder: (_, _) => MaterialApp(
              key: UniqueKey(),
              home: AddReelScreen(
                profileId: profile.id,
                existingReel: savedReel,
                username: profile.username,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final removeButton = find.byKey(
        const ValueKey('remove-music-artwork-button'),
      );
      await tester.ensureVisible(removeButton);
      await tester.pumpAndSettle();
      await tester.tap(removeButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final clearedReel = provider.activeProfile!.reels.firstWhere(
        (r) => r.id == 'reel-with-art',
      );
      expect(clearedReel.artworkAsset, isNull);
    },
  );
}
