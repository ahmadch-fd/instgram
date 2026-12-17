import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/Repository/qa_season_2_seed.dart';
import 'package:instagram/View/Dashboard/dashboard_screen.dart';
import 'package:instagram/View/Profile/profile_screen.dart';
import 'package:instagram/View/Profile/widgets/profile_summary.dart';
import 'package:instagram/View/Reels/reel_insights_screen.dart';
import 'package:instagram/View/Reels/reel_viewer_screen.dart';
import 'package:instagram/View/Settings/add_reel_screen.dart';
import 'package:instagram/View/Settings/profile_editor_screen.dart';
import 'package:instagram/View/Settings/profile_settings_screen.dart';
import 'package:instagram/View/Settings/reel_analytics_editor_screen.dart';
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

Future<ProfileProvider> _createSeededProvider(Directory tempRoot) async {
  SharedPreferences.setMockInitialValues({});
  final repository = ProfileRepository(
    appDocumentsDirectoryProvider: () async => tempRoot,
  );
  final provider = ProfileProvider(repository: repository);
  await provider.load();
  await QaSeason2Seed.seedIfAbsent(
    provider: provider,
    repository: repository,
    bundle: _FakeAssetBundle(),
  );
  return provider;
}

Future<void> _pumpAtViewport(
  WidgetTester tester, {
  required ProfileProvider provider,
  required Widget child,
  required double width,
  double height = 844,
  double textScale = 1.0,
  EdgeInsets viewInsets = EdgeInsets.zero,
  EdgeInsets padding = const EdgeInsets.only(top: 24, bottom: 16),
}) async {
  final errors = <FlutterErrorDetails>[];
  final previousOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    errors.add(details);
  };

  tester.view.devicePixelRatio = 2.625;
  tester.view.physicalSize = Size(width * 2.625, height * 2.625);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  try {
    await tester.pumpWidget(
      ChangeNotifierProvider<ProfileProvider>.value(
        value: provider,
        child: MediaQuery(
          data: MediaQueryData(
            size: Size(width, height),
            devicePixelRatio: 2.625,
            textScaler: TextScaler.linear(textScale),
            padding: padding,
            viewPadding: padding,
            viewInsets: viewInsets,
          ),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            ensureScreenSize: true,
            builder: (_, _) => MaterialApp(key: UniqueKey(), home: child),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  } finally {
    FlutterError.onError = previousOnError;
  }

  expect(
    errors,
    isEmpty,
    reason:
        'Unexpected FlutterErrors at ${width}dp textScale=$textScale: ${errors.map((e) => e.exceptionAsString()).join('\n')}',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  VideoPlayerPlatform.instance = _FakeVideoPlayerPlatform();

  late Directory tempRoot;
  late ProfileProvider provider;

  setUpAll(() async {
    tempRoot = Directory.systemTemp.createTempSync('responsive_qa_');
    provider = await _createSeededProvider(tempRoot);
  });

  tearDownAll(() {
    if (tempRoot.existsSync()) {
      tempRoot.deleteSync(recursive: true);
    }
  });

  group('ProfileScreen responsive QA', () {
    testWidgets(
      'keeps stats aligned on one row when they fit and switches all 4 tabs cleanly',
      (tester) async {
        // In flutter_test (Ahem monospace font), 600dp 1.0x exercises the single-row
        // branch; 411.43dp 1.5x exercises the narrow/scaled fallback without overflow.
        for (final (width, scale, expectSingleRow) in [
          (600.0, 1.0, true),
          (411.43, 1.5, false),
        ]) {
          await _pumpAtViewport(
            tester,
            provider: provider,
            child: const ProfileScreen(),
            width: width,
            textScale: scale,
          );

          if (expectSingleRow) {
            final postsTop = tester.getTopLeft(find.text('posts')).dy;
            final followersTop = tester.getTopLeft(find.text('followers')).dy;
            final followingTop = tester.getTopLeft(find.text('following')).dy;
            expect(
              (postsTop - followersTop).abs(),
              lessThan(1.0),
              reason:
                  'posts and followers should be on same row at $width/$scale',
            );
            expect(
              (followersTop - followingTop).abs(),
              lessThan(1.0),
              reason:
                  'followers and following should be on same row at $width/$scale',
            );
          }

          final badge = find.byWidgetPredicate(
            (w) => w is Image && w.semanticLabel == 'Verification badge',
          );
          expect(badge, findsOneWidget);

          // Switch all 4 tabs and verify no errors
          await tester.ensureVisible(
            find.byKey(const ValueKey('profile-tab-posts')),
          );
          await tester.tap(find.byKey(const ValueKey('profile-tab-posts')));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('profile-drafts-tile')),
            findsNothing,
          );

          await tester.ensureVisible(
            find.byKey(const ValueKey('profile-tab-reels')),
          );
          await tester.tap(find.byKey(const ValueKey('profile-tab-reels')));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('profile-drafts-tile')),
            findsOneWidget,
          );

          await tester.ensureVisible(
            find.byKey(const ValueKey('profile-tab-reposts')),
          );
          await tester.tap(find.byKey(const ValueKey('profile-tab-reposts')));
          await tester.pumpAndSettle();

          await tester.ensureVisible(
            find.byKey(const ValueKey('profile-tab-tagged')),
          );
          await tester.tap(find.byKey(const ValueKey('profile-tab-tagged')));
          await tester.pumpAndSettle();
          expect(find.text('Photos and videos of you'), findsOneWidget);
        }
      },
    );

    testWidgets('no overflow at 320, 360, 390, 430 dp for 1.0x and 2.0x', (
      tester,
    ) async {
      for (final width in [320.0, 360.0, 390.0, 430.0]) {
        for (final scale in [1.0, 2.0]) {
          await _pumpAtViewport(
            tester,
            provider: provider,
            child: const ProfileScreen(),
            width: width,
            textScale: scale,
          );
        }
      }
    });

    testWidgets(
      'profile note bubble renders tail dot, caps at 2 lines with ellipsis, keeps full semantics, and hides when blank',
      (tester) async {
        const longNote =
            'QA test dataset · Ref 2026-12-05 with extra words to overflow two lines cleanly';
        for (final note in ['Hi', longNote, '   ', '']) {
          await _pumpAtViewport(
            tester,
            provider: provider,
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ProfileSummary(
                  displayName: 'QA Season 2',
                  posts: '6',
                  followers: '18,420',
                  following: '142',
                  note: note,
                ),
              ),
            ),
            width: 390,
            textScale: 1.0,
          );

          final isBlank = note.trim().isEmpty;
          expect(
            find.byKey(const ValueKey('profile-note-tail-dot')),
            isBlank ? findsNothing : findsOneWidget,
          );
          if (!isBlank) {
            final textWidget = tester.widget<Text>(find.text(note));
            expect(textWidget.maxLines, 2);
            expect(textWidget.overflow, TextOverflow.ellipsis);
            expect(find.bySemanticsLabel(note), findsOneWidget);
          }
          expect(find.byIcon(Icons.add), findsOneWidget);
        }
      },
    );
  });

  group('DashboardScreen responsive QA', () {
    testWidgets(
      'Summary header below tabs, 2-col Summary at 1.0x, Tools reflows cleanly at 1.5x',
      (tester) async {
        // Approved 1.0x at 390dp
        await _pumpAtViewport(
          tester,
          provider: provider,
          child: const DashboardScreen(),
          width: 390,
          textScale: 1.0,
        );
        final tabBarBottom = tester.getBottomLeft(find.byType(TabBar)).dy;
        final summaryTop = tester.getTopLeft(find.text('Summary')).dy;
        final periodTop = tester.getTopLeft(find.text('30 days')).dy;
        expect(summaryTop, greaterThanOrEqualTo(tabBarBottom));
        expect(periodTop, greaterThanOrEqualTo(tabBarBottom));
        expect(
          find.byKey(const ValueKey('dashboard-summary-columns')),
          findsOneWidget,
        );
        final grid1x = tester.widget<GridView>(
          find.byKey(const ValueKey('dashboard-tools-grid')),
        );
        expect(
          (grid1x.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
              .crossAxisCount,
          inInclusiveRange(1, 3),
        );

        // Wide enough for 3 columns even in Ahem monospace font
        await _pumpAtViewport(
          tester,
          provider: provider,
          child: const DashboardScreen(),
          width: 840,
          textScale: 1.0,
        );
        final gridWide = tester.widget<GridView>(
          find.byKey(const ValueKey('dashboard-tools-grid')),
        );
        expect(
          (gridWide.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
              .crossAxisCount,
          3,
        );

        // Samsung 411.43dp at 1.5x: Tools must reflow cleanly without breaking words
        await _pumpAtViewport(
          tester,
          provider: provider,
          child: const DashboardScreen(),
          width: 411.43,
          textScale: 1.5,
        );
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('dashboard-tools-grid')),
          300,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();
        final grid15x = tester.widget<GridView>(
          find.byKey(const ValueKey('dashboard-tools-grid')),
        );
        expect(
          (grid15x.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
              .crossAxisCount,
          lessThanOrEqualTo(2),
        );
      },
    );

    testWidgets(
      'Dashboard Audience renders white-theme trend, gender, 7 age groups, and switches Countries/Cities',
      (tester) async {
        await _pumpAtViewport(
          tester,
          provider: provider,
          child: const DashboardScreen(),
          width: 390,
          textScale: 1.0,
        );
        await tester.ensureVisible(find.text('Audience'));
        await tester.tap(find.text('Audience'));
        await tester.pumpAndSettle();

        final bg = tester.widget<ColoredBox>(
          find.byKey(const ValueKey('dashboard-audience-background')),
        );
        expect(bg.color, const Color(0xFFFFFFFF));
        expect(
          find.byKey(const ValueKey('dashboard-audience-trend-chart')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('dashboard-audience-gender-women')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('dashboard-audience-gender-men')),
          findsOneWidget,
        );
        for (final g in [
          '13-17',
          '18-24',
          '25-34',
          '35-44',
          '45-54',
          '55-64',
          '65+',
        ]) {
          expect(
            find.byKey(ValueKey('dashboard-audience-age-$g')),
            findsOneWidget,
          );
        }

        // Scroll to Top locations and switch Countries -> Cities
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('dashboard-audience-filter-cities')),
          300,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();
        expect(find.text('United States'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey('dashboard-audience-filter-cities')),
        );
        await tester.pumpAndSettle();
        expect(find.text('New York'), findsOneWidget);
        expect(find.text('United States'), findsNothing);
      },
    );

    testWidgets(
      'all 4 Dashboard tabs render without overflow at 320, 360, 390, 430 dp for 1.0x and 2.0x',
      (tester) async {
        for (final width in [320.0, 360.0, 390.0, 430.0]) {
          for (final scale in [1.0, 2.0]) {
            await _pumpAtViewport(
              tester,
              provider: provider,
              child: const DashboardScreen(),
              width: width,
              textScale: scale,
            );
            for (final tab in ['Performance', 'Content', 'Audience']) {
              await tester.ensureVisible(find.text(tab));
              await tester.tap(find.text(tab));
              await tester.pumpAndSettle();
            }
          }
        }
      },
    );
  });

  group('ReelViewer & ReelInsights responsive QA', () {
    testWidgets('no overflow at 320dp and 390dp for 1.0x and 2.0x', (
      tester,
    ) async {
      final reel = provider.activeProfile!.reels.first;
      for (final width in [320.0, 390.0]) {
        for (final scale in [1.0, 2.0]) {
          await _pumpAtViewport(
            tester,
            provider: provider,
            child: ReelViewerScreen(reel: reel),
            width: width,
            textScale: scale,
          );
          for (final entryMode in [
            ReelInsightsEntryMode.viewer,
            ReelInsightsEntryMode.dashboard,
          ]) {
            await _pumpAtViewport(
              tester,
              provider: provider,
              child: ReelInsightsScreen(reel: reel, entryMode: entryMode),
              width: width,
              textScale: scale,
            );
          }
        }
      }
    });
  });

  group('Settings & Editors responsive QA', () {
    testWidgets(
      'ProfileSettings, ProfileEditor, AddReel, and ReelAnalyticsEditor render without overflow with keyboard open',
      (tester) async {
        final profile = provider.activeProfile!;
        final reel = profile.reels.first;
        for (final width in [320.0, 390.0]) {
          for (final scale in [1.0, 2.0]) {
            await _pumpAtViewport(
              tester,
              provider: provider,
              child: const ProfileSettingsScreen(),
              width: width,
              textScale: scale,
            );
            await _pumpAtViewport(
              tester,
              provider: provider,
              child: ProfileEditorScreen(existingProfile: profile),
              width: width,
              textScale: scale,
              viewInsets: const EdgeInsets.only(bottom: 280),
            );
            await _pumpAtViewport(
              tester,
              provider: provider,
              child: AddReelScreen(profileId: profile.id),
              width: width,
              textScale: scale,
              viewInsets: const EdgeInsets.only(bottom: 280),
            );
            await _pumpAtViewport(
              tester,
              provider: provider,
              child: ReelAnalyticsEditorScreen(reel: reel),
              width: width,
              textScale: scale,
              viewInsets: const EdgeInsets.only(bottom: 280),
            );
          }
        }
      },
    );
  });
}
