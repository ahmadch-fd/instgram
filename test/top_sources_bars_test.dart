import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Models/reel.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/Res/app_typography.dart';
import 'package:instagram/View/Reels/reel_insights_screen.dart';
import 'package:instagram/View_Model/provider/profile_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'Top sources of views bars render 49/31/20 pink fills on equal-width tracks, refresh on save, and handle 0% and missing',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});

      final repo = ProfileRepository();
      final provider = ProfileProvider(repository: repo);

      const reelA = Reel(
        id: 'reel-a',
        videoUrl: 'assets/qa_season_2/reel_1.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_1.png',
        viewCount: 1000,
        isDemo: false,
        insights: ReelInsights(
          viewSources: [
            ReelViewSource(label: 'Reels tab', percentage: 49.0),
            ReelViewSource(label: 'Feed', percentage: 31.0),
            ReelViewSource(label: 'Explore', percentage: 20.0),
            ReelViewSource(label: 'Zero source', percentage: 0.0),
          ],
        ),
      );
      const reelB = Reel(
        id: 'reel-b',
        videoUrl: 'assets/qa_season_2/reel_2.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_2.png',
        viewCount: 500,
        isDemo: false,
      );

      final profile = ProfileRecord(
        id: 'qa-sources',
        username: 'qa_sources',
        displayName: 'QA Sources',
        postsCount: 2,
        followersCount: 100,
        followingCount: 10,
        bio: 'QA',
        hashtags: '',
        isSampleMetrics: false,
        reels: const [reelA, reelB],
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
            builder: (_, _) => MaterialApp(
              key: UniqueKey(),
              home: const ReelInsightsScreen(reel: reelA),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Top sources of views'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();

      final trackReels = find.byKey(
        const ValueKey('view-source-track-Reels tab'),
      );
      final fillReels = find.byKey(
        const ValueKey('view-source-fill-Reels tab'),
      );
      final trackFeed = find.byKey(const ValueKey('view-source-track-Feed'));
      final fillFeed = find.byKey(const ValueKey('view-source-fill-Feed'));
      final trackExplore = find.byKey(
        const ValueKey('view-source-track-Explore'),
      );
      final fillExplore = find.byKey(
        const ValueKey('view-source-fill-Explore'),
      );
      final trackZero = find.byKey(
        const ValueKey('view-source-track-Zero source'),
      );
      final fillZero = find.byKey(
        const ValueKey('view-source-fill-Zero source'),
      );

      await tester.ensureVisible(trackZero);
      await tester.pumpAndSettle();

      final wReels = tester.getSize(trackReels).width;
      final wFeed = tester.getSize(trackFeed).width;
      final wExplore = tester.getSize(trackExplore).width;
      final wZero = tester.getSize(trackZero).width;

      // Equal track widths across all rows.
      expect(wFeed, closeTo(wReels, 0.5));
      expect(wExplore, closeTo(wReels, 0.5));
      expect(wZero, closeTo(wReels, 0.5));

      // Non-zero height, pink fill color, and 49/31/20 percentages.
      expect(tester.getSize(fillReels).height, greaterThan(0));
      expect(
        tester.widget<ColoredBox>(fillReels).color,
        AppTypography.reelChartAccentColor,
      );
      expect(tester.getSize(fillReels).width / wReels, closeTo(0.49, 0.02));
      expect(tester.getSize(fillFeed).width / wFeed, closeTo(0.31, 0.02));
      expect(tester.getSize(fillExplore).width / wExplore, closeTo(0.20, 0.02));
      // Recorded 0% -> empty track.
      expect(fillZero, findsNothing);
      expect(find.text('0.0%'), findsOneWidget);

      // Save updated source percentage via ProfileProvider -> label and fill refresh together.
      await provider.saveProfile(
        profile.copyWith(
          reels: [
            reelA.copyWith(
              insights: const ReelInsights(
                viewSources: [
                  ReelViewSource(label: 'Reels tab', percentage: 75.0),
                  ReelViewSource(label: 'Feed', percentage: 25.0),
                ],
              ),
            ),
            reelB,
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('75.0%'), findsOneWidget);
      expect(
        tester.getSize(fillReels).width / tester.getSize(trackReels).width,
        closeTo(0.75, 0.02),
      );

      // Switch to reelB (missing viewSources) -> previous values do not carry over.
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
              home: const ReelInsightsScreen(reel: reelB),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Top sources of views'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();

      expect(find.text('No source data available'), findsOneWidget);
      expect(find.text('75.0%'), findsNothing);
    },
  );
}
