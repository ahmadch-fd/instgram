import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Models/reel.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/View/Profile/profile_screen.dart';
import 'package:instagram/View/Reels/reel_viewer_screen.dart';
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
  for (final width in [320.0, 390.0]) {
    testWidgets(
      'Profile tabs (Posts, Reels, Reposts, Tagged) switch cleanly with no overflow at ${width.toInt()}dp',
      (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        SharedPreferences.setMockInitialValues({});

        final prevPlatform = VideoPlayerPlatform.instance;
        VideoPlayerPlatform.instance = _FakeVideoPlayerPlatform();
        addTearDown(() => VideoPlayerPlatform.instance = prevPlatform);

        final repo = ProfileRepository();
        final provider = ProfileProvider(repository: repo);

        final reels = [
          for (var i = 1; i <= 4; i++)
            Reel(
              id: 'tab-reel-$i',
              videoUrl: 'assets/qa_season_2/reel_$i.mp4',
              thumbnailUrl: 'assets/qa_season_2/poster_$i.png',
              viewCount: i * 1000,
              title: 'QA Reel $i',
              isDemo: false,
            ),
        ];

        final profile = ProfileRecord(
          id: 'qa-tabs',
          username: 'qa_tabs',
          displayName: 'QA Tabs [Test Data]',
          postsCount: 4,
          followersCount: 100,
          followingCount: 10,
          bio: 'QA bio',
          hashtags: '#qa',
          isSampleMetrics: false,
          reels: reels,
        );
        await provider.saveProfile(profile, makeActive: true);

        await tester.pumpWidget(
          ChangeNotifierProvider<ProfileProvider>.value(
            value: provider,
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              minTextAdapt: true,
              splitScreenMode: true,
              ensureScreenSize: true,
              builder: (_, _) =>
                  MaterialApp(key: UniqueKey(), home: const ProfileScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 1) Reels tab is selected by default and shows "Drafts and trial reels" first.
        expect(
          find.byKey(const ValueKey('profile-grid-reels')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('profile-drafts-tile')),
          findsOneWidget,
        );
        expect(find.text('Drafts and trial reels'), findsOneWidget);
        // Saved profile reels order and postsCount remain unmutated.
        expect(provider.activeProfile!.reels.first.id, 'tab-reel-1');
        expect(provider.activeProfile!.postsCount, 4);

        // Tapping draft tile does not navigate.
        await tester.tap(find.byKey(const ValueKey('profile-drafts-tile')));
        await tester.pumpAndSettle();
        expect(find.byType(ReelViewerScreen), findsNothing);

        // 2) Posts tab: no draft tile, keeps original order and view counts, and opens ReelViewerScreen on tap.
        await tester.tap(find.byKey(const ValueKey('profile-tab-posts')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const ValueKey('profile-grid-posts')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('profile-drafts-tile')), findsNothing);
        expect(find.text('1K'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('tab-reel-1')));
        await tester.pumpAndSettle();
        expect(find.byType(ReelViewerScreen), findsOneWidget);
        Navigator.of(tester.element(find.byType(ReelViewerScreen))).pop();
        await tester.pumpAndSettle();

        // 3) Reposts tab: no draft tile, no view counts, tapping performs no action.
        await tester.tap(find.byKey(const ValueKey('profile-tab-reposts')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const ValueKey('profile-grid-reposts')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('profile-drafts-tile')), findsNothing);
        expect(find.text('1K'), findsNothing);

        await tester.tap(find.byKey(const ValueKey('tab-reel-2')));
        await tester.pumpAndSettle();
        expect(find.byType(ReelViewerScreen), findsNothing);

        // 4) Tagged tab: centered empty state with supplied PNG asset and copy.
        await tester.tap(find.byKey(const ValueKey('profile-tab-tagged')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const ValueKey('profile-tagged-empty-state')),
          findsOneWidget,
        );
        expect(find.text('Photos and videos of you'), findsOneWidget);
        expect(
          find.text(
            "When people tag you in photos and videos, they'll appear here.",
          ),
          findsOneWidget,
        );
        final taggedImage = tester.widget<Image>(
          find.descendant(
            of: find.byKey(const ValueKey('profile-tagged-empty-state')),
            matching: find.byType(Image),
          ),
        );
        expect(
          (taggedImage.image as AssetImage).assetName,
          'assets/images/profile_screen/Black Outline Profile Badge Icon.png',
        );
      },
    );
  }
}
