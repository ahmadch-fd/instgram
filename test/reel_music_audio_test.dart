import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Models/reel.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/Res/app_typography.dart';
import 'package:instagram/View/Reels/reel_viewer_screen.dart';
import 'package:instagram/View/Reels/widgets/reel_video_player.dart';
import 'package:instagram/View/Settings/add_reel_screen.dart';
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
          key: UniqueKey(),
          theme: AppTypography.buildTheme(),
          home: child,
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  VideoPlayerPlatform.instance = _FakeVideoPlayerPlatform();

  late Directory tempRoot;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.ryanheise.just_audio.methods'),
          (_) async => <String, dynamic>{},
        );
    tempRoot = Directory.systemTemp.createTempSync('reel_music_test_');
  });

  tearDown(() {
    if (tempRoot.existsSync()) {
      try {
        tempRoot.deleteSync(recursive: true);
      } catch (_) {}
    }
  });

  test(
    'Reel JSON serialization is backward compatible and round-trips audio',
    () {
      final legacy = Reel.fromJson({
        'id': 'legacy-1',
        'videoUrl': 'assets/v.mp4',
        'thumbnailUrl': 'assets/p.jpg',
        'viewCount': 100,
      });
      expect(legacy.hasCustomAudio, isFalse);
      expect(legacy.resolvedAudioLabel, 'Original audio');
      expect(legacy.musicVolume, 1.0);
      expect(legacy.originalVideoVolume, 1.0);
      expect(legacy.audioStartPositionMs, 0);

      final withAudio = legacy.copyWith(
        audioFilePath: '/app/reel_audio/audio_1.mp3',
        audioTitle: 'Sunset Drive',
        audioArtist: 'Neon Pulse',
        audioCoverPath: '/app/reel_music_artwork/art_1.jpg',
        audioDurationMs: 225000,
        audioStartPositionMs: 70000,
        musicVolume: 0.75,
        originalVideoVolume: 0.25,
      );
      final roundTripped = Reel.fromJson(withAudio.toJson());
      expect(roundTripped.audioFilePath, '/app/reel_audio/audio_1.mp3');
      expect(roundTripped.audioTitle, 'Sunset Drive');
      expect(roundTripped.audioArtist, 'Neon Pulse');
      expect(roundTripped.audioCoverPath, '/app/reel_music_artwork/art_1.jpg');
      expect(roundTripped.audioDurationMs, 225000);
      expect(roundTripped.audioStartPositionMs, 70000);
      expect(roundTripped.musicVolume, 0.75);
      expect(roundTripped.originalVideoVolume, 0.25);
      expect(roundTripped.resolvedAudioLabel, 'Sunset Drive · Neon Pulse');
    },
  );

  test('persistReelAudio copies streamed file into reel_audio and survives original deletion', () async {
    final repo = ProfileRepository(
      appDocumentsDirectoryProvider: () async => tempRoot,
    );
    final sourceAudio = File(
      '${tempRoot.path}${Platform.pathSeparator}song.mp3',
    )..writeAsBytesSync(List<int>.filled(1024, 7));

    final persisted = await repo.persistReelAudio(sourceAudio.path);
    expect(
      persisted,
      contains('${Platform.pathSeparator}reel_audio${Platform.pathSeparator}'),
    );
    expect(File(persisted).existsSync(), isTrue);

    sourceAudio.deleteSync();
    expect(File(persisted).existsSync(), isTrue);
    expect(File(persisted).lengthSync(), 1024);
  });

  testWidgets(
    'AddReelScreen validates audio errors, preserves draft, saves audio, and ReelViewer displays it',
    (tester) async {
      final repo = ProfileRepository(
        appDocumentsDirectoryProvider: () async => tempRoot,
      );
      final provider = ProfileProvider(repository: repo);
      await provider.load();
      await provider.saveProfile(
        const ProfileRecord(
          id: 'p1',
          username: 'music_user',
          displayName: 'Music User',
          postsCount: 0,
          followersCount: 100,
          followingCount: 10,
          bio: '',
          hashtags: '',
          note: '',
          viewsLast30Days: 0,
          isSampleMetrics: false,
        ),
        makeActive: true,
      );

      final videoFile = File(
        '${tempRoot.path}${Platform.pathSeparator}clip.mp4',
      )..writeAsBytesSync([1, 2, 3, 4]);
      final validAudio = File(
        '${tempRoot.path}${Platform.pathSeparator}Midnight_Echoes.mp3',
      )..writeAsBytesSync(List<int>.filled(512, 9));
      final emptyAudio = File(
        '${tempRoot.path}${Platform.pathSeparator}empty.mp3',
      )..writeAsBytesSync([]);
      final badExt = File('${tempRoot.path}${Platform.pathSeparator}notes.txt')
        ..writeAsBytesSync([1, 2, 3]);

      String? nextAudioPath;
      var failProbe = false;

      await tester.pumpWidget(
        _wrap(
          provider,
          AddReelScreen(
            profileId: 'p1',
            username: 'music_user',
            pickVideo: () async => videoFile.path,
            pickAudio: () async => nextAudioPath,
            probeAudioDuration: (_) async {
              if (failProbe) throw StateError('corrupt');
              return const Duration(minutes: 3, seconds: 45);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('pick-reel-video-button')));
      await tester.pumpAndSettle();

      // Unsupported extension
      nextAudioPath = badExt.path;
      await tester.ensureVisible(
        find.byKey(const ValueKey('add-music-from-device-button')),
      );
      await tester.tap(
        find.byKey(const ValueKey('add-music-from-device-button')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('music-audio-error')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('music-audio-preview-card')),
        findsNothing,
      );

      // Empty file
      nextAudioPath = emptyAudio.path;
      await tester.tap(
        find.byKey(const ValueKey('add-music-from-device-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Selected audio file is empty.'), findsOneWidget);

      // Valid MP3
      nextAudioPath = validAudio.path;
      await tester.tap(
        find.byKey(const ValueKey('add-music-from-device-button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('music-audio-preview-card')),
        findsOneWidget,
      );
      expect(find.text('Midnight_Echoes.mp3'), findsOneWidget);
      expect(find.text('03:45'), findsOneWidget);

      // Corrupt replacement preserves previous valid audio
      failProbe = true;
      await tester.ensureVisible(
        find.byKey(const ValueKey('replace-music-button')),
      );
      await tester.tap(find.byKey(const ValueKey('replace-music-button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Could not decode the selected audio file.'),
        findsOneWidget,
      );
      expect(find.text('Midnight_Echoes.mp3'), findsOneWidget);
      failProbe = false;

      // Edit artist and save
      await tester.ensureVisible(
        find.byKey(const ValueKey('music-artist-field')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('music-artist-field')),
        'Synth Artist',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('save-reel-button')));
      for (var i = 0; i < 5; i++) {
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
      }
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('add-reel-error')), findsNothing);
      expect(provider.lastError, isNull);

      final savedReel = provider.activeProfile!.reels.single;
      expect(savedReel.audioFilePath, contains('reel_audio'));
      expect(savedReel.audioTitle, 'Midnight Echoes');
      expect(savedReel.audioArtist, 'Synth Artist');
      expect(savedReel.audioDurationMs, 225000);

      // Verify ReelViewer integration
      await tester.pumpWidget(
        _wrap(provider, ReelViewerScreen(reel: savedReel)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Midnight Echoes · Synth Artist'), findsOneWidget);
      final player = tester.widget<ReelVideoPlayer>(
        find.byType(ReelVideoPlayer),
      );
      expect(player.audioFilePath, savedReel.audioFilePath);
      expect(player.musicVolume, 1.0);
      expect(player.originalVideoVolume, 1.0);
    },
  );

  testWidgets(
    'Music & Audio section renders without overflow at 320, 360, 390, 411, 430 dp',
    (tester) async {
      final repo = ProfileRepository(
        appDocumentsDirectoryProvider: () async => tempRoot,
      );
      final provider = ProfileProvider(repository: repo);
      await provider.load();
      final audioFile = File(
        '${tempRoot.path}${Platform.pathSeparator}track.mp3',
      )..writeAsBytesSync([1, 2, 3, 4]);

      for (final width in [320.0, 360.0, 390.0, 411.0, 430.0]) {
        for (final scale in [1.0, 2.0]) {
          final errors = <FlutterErrorDetails>[];
          final prev = FlutterError.onError;
          FlutterError.onError = errors.add;
          try {
            await tester.pumpWidget(
              _wrap(
                provider,
                AddReelScreen(
                  profileId: 'p1',
                  existingReel: Reel(
                    id: 'r1',
                    videoUrl: '',
                    thumbnailUrl: '',
                    viewCount: 0,
                    audioFilePath: audioFile.path,
                    audioTitle: 'Track Title',
                    audioArtist: 'Artist Name',
                    audioDurationMs: 180000,
                    audioStartPositionMs: 45000,
                    musicVolume: 0.8,
                    originalVideoVolume: 0.4,
                  ),
                ),
                width: width,
                textScale: scale,
              ),
            );
            await tester.pumpAndSettle();
          } finally {
            FlutterError.onError = prev;
          }
          expect(
            errors,
            isEmpty,
            reason: 'Overflow at $width dp / $scale scale',
          );
        }
      }
    },
  );
}
