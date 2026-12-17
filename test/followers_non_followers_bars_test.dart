import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/dashboard_summary.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Models/reel.dart';
import 'package:instagram/Repository/dashboard_summary_repository.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/Repository/qa_season_2_seed.dart';
import 'package:instagram/Res/app_typography.dart';
import 'package:instagram/View/Dashboard/dashboard_screen.dart';
import 'package:instagram/View/Reels/reel_insights_screen.dart';
import 'package:instagram/View_Model/provider/profile_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrap(ProfileProvider provider, Widget child) {
  return ChangeNotifierProvider<ProfileProvider>.value(
    value: provider,
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      ensureScreenSize: true,
      builder: (_, _) => MaterialApp(key: UniqueKey(), home: child),
    ),
  );
}

DashboardSummaryRepository _buildRepo({
  required int followers30,
  required int nonFollowers30,
  int followers7 = 200,
  int nonFollowers7 = 800,
}) {
  return DashboardSummaryRepository({
    DashboardSummaryPeriod.thirtyDays: DashboardSummary(
      views: followers30 + nonFollowers30,
      viewers: 800,
      followerViews: followers30,
      nonFollowerViews: nonFollowers30,
      followers: 500,
      accountAudienceBreakdown: ReelAudienceBreakdown(
        followers: followers30,
        nonFollowers: nonFollowers30,
        total: followers30 + nonFollowers30,
      ),
      contentTypeViews: {
        DashboardContentType.reels: DashboardContentTypeViews(
          followers: followers30,
          nonFollowers: nonFollowers30,
        ),
        DashboardContentType.stories: const DashboardContentTypeViews(
          total: 500,
        ),
        DashboardContentType.posts: const DashboardContentTypeViews(
          followers: 0,
          nonFollowers: 0,
        ),
        DashboardContentType.liveVideos: const DashboardContentTypeViews(
          followers: 0,
          nonFollowers: 0,
        ),
      },
      interactionsByContentType: {
        DashboardInteractionFilter.all: {
          DashboardContentType.reels: DashboardContentTypeInteractionCounts(
            total: 1000,
            followers: followers30,
            nonFollowers: nonFollowers30,
          ),
          DashboardContentType.stories:
              const DashboardContentTypeInteractionCounts(total: 250),
          DashboardContentType.posts:
              const DashboardContentTypeInteractionCounts(
                total: 0,
                followers: 0,
                nonFollowers: 0,
              ),
        },
        DashboardInteractionFilter.likes: {
          DashboardContentType.reels:
              const DashboardContentTypeInteractionCounts(
                total: 500,
                followers: 100,
                nonFollowers: 400,
              ),
        },
      },
      isSample: false,
    ),
    DashboardSummaryPeriod.sevenDays: DashboardSummary(
      views: followers7 + nonFollowers7,
      viewers: 600,
      followerViews: followers7,
      nonFollowerViews: nonFollowers7,
      followers: 500,
      accountAudienceBreakdown: ReelAudienceBreakdown(
        followers: followers7,
        nonFollowers: nonFollowers7,
        total: followers7 + nonFollowers7,
      ),
      contentTypeViews: {
        DashboardContentType.reels: DashboardContentTypeViews(
          followers: followers7,
          nonFollowers: nonFollowers7,
        ),
        DashboardContentType.stories: const DashboardContentTypeViews(
          followers: 0,
          nonFollowers: 0,
        ),
      },
      isSample: false,
    ),
  });
}

void main() {
  testWidgets(
    'Content-type bars fill 70/30, resize to 40/60, show unavailable/zero states, and isolate period/filter/profile',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});

      final repo = ProfileRepository();
      final provider = ProfileProvider(repository: repo);
      const qaProfile = ProfileRecord(
        id: qaSeason2ProfileId,
        username: 'qa_season_2',
        displayName: 'QA Season 2 [Test Data]',
        postsCount: 1,
        followersCount: 500,
        followingCount: 10,
        bio: 'QA',
        hashtags: '#qa',
        isSampleMetrics: false,
      );
      await provider.saveProfile(qaProfile, makeActive: true);

      // 1) 700 / 300 split on 1,000 total (largest in section).
      await tester.pumpWidget(
        _wrap(
          provider,
          DashboardScreen(
            summaryRepository: _buildRepo(
              followers30: 700,
              nonFollowers30: 300,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();

      final trackFinder = find.byKey(
        const ValueKey('dashboard-content-type-track-reels'),
      );
      final followersFinder = find.byKey(
        const ValueKey('dashboard-content-type-followers-reels'),
      );
      final nonFollowersFinder = find.byKey(
        const ValueKey('dashboard-content-type-non-followers-reels'),
      );

      await tester.ensureVisible(trackFinder);
      await tester.pumpAndSettle();

      final trackSize = tester.getSize(trackFinder);
      final followersSize = tester.getSize(followersFinder);
      final nonFollowersSize = tester.getSize(nonFollowersFinder);

      expect(followersSize.height, greaterThan(0));
      expect(nonFollowersSize.height, greaterThan(0));
      expect(followersSize.width / trackSize.width, closeTo(0.70, 0.02));
      expect(nonFollowersSize.width / trackSize.width, closeTo(0.30, 0.02));
      expect(
        tester
            .widget<ColoredBox>(
              find.descendant(
                of: followersFinder,
                matching: find.byType(ColoredBox),
              ),
            )
            .color,
        AppTypography.reelChartAccentColor,
      );
      expect(
        tester
            .widget<ColoredBox>(
              find.descendant(
                of: nonFollowersFinder,
                matching: find.byType(ColoredBox),
              ),
            )
            .color,
        AppTypography.reelChartSecondaryAccentColor,
      );

      // Neutral bar labeled "Audience split unavailable" for Stories (total 500, no split)
      expect(
        find.byKey(const ValueKey('dashboard-content-type-neutral-stories')),
        findsOneWidget,
      );
      expect(find.text('Audience split unavailable'), findsWidgets);

      // Recorded zero (Posts = 0) -> empty track (no followers/non-followers/neutral children)
      expect(
        find.byKey(const ValueKey('dashboard-content-type-followers-posts')),
        findsNothing,
      );
      expect(
        find.byKey(
          const ValueKey('dashboard-content-type-non-followers-posts'),
        ),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('dashboard-content-type-neutral-posts')),
        findsNothing,
      );

      // 2) Edit split to 400 / 600 while total stays 1,000.
      await tester.pumpWidget(
        _wrap(
          provider,
          DashboardScreen(
            summaryRepository: _buildRepo(
              followers30: 400,
              nonFollowers30: 600,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(trackFinder);
      await tester.pumpAndSettle();

      final trackSize2 = tester.getSize(trackFinder);
      final followersSize2 = tester.getSize(followersFinder);
      final nonFollowersSize2 = tester.getSize(nonFollowersFinder);
      expect(followersSize2.width / trackSize2.width, closeTo(0.40, 0.02));
      expect(nonFollowersSize2.width / trackSize2.width, closeTo(0.60, 0.02));
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('dashboard-content-type-count-reels')),
            )
            .data,
        '1,000',
      );

      // 3) Switch date range to 7 days (200 / 800 split) -> old 400/600 does not leak.
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('30 days'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('7 days'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      await tester.ensureVisible(trackFinder);
      await tester.pumpAndSettle();

      final trackSize7 = tester.getSize(trackFinder);
      final followersSize7 = tester.getSize(followersFinder);
      final nonFollowersSize7 = tester.getSize(nonFollowersFinder);
      expect(followersSize7.width / trackSize7.width, closeTo(0.20, 0.02));
      expect(nonFollowersSize7.width / trackSize7.width, closeTo(0.80, 0.02));

      // 4) Switch active profile -> DashboardScreen does not leak QA Season 2's repository.
      const otherProfile = ProfileRecord(
        id: 'other-profile',
        username: 'other_user',
        displayName: 'Other User',
        postsCount: 0,
        followersCount: 10,
        followingCount: 5,
        bio: 'Other',
        hashtags: '',
        isSampleMetrics: false,
      );
      await provider.saveProfile(otherProfile, makeActive: true);
      await tester.pumpWidget(_wrap(provider, const DashboardScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();
      expect(find.text('No analytics available'), findsWidgets);
    },
  );

  testWidgets(
    'Reel Insights audience percentage bars are 0-100% data-driven, resize on save, and handle zero/unavailable',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});

      final repo = ProfileRepository();
      final provider = ProfileProvider(repository: repo);

      const reel7030 = Reel(
        id: 'qa-reel-1',
        videoUrl: 'assets/qa_season_2/reel_1.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_1.png',
        viewCount: 1000,
        isDemo: false,
        insights: ReelInsights(
          audienceBreakdown: ReelAudienceBreakdown(
            followers: 700,
            nonFollowers: 300,
            total: 1000,
          ),
        ),
      );
      const reelNoSplit = Reel(
        id: 'qa-reel-no-split',
        videoUrl: 'assets/qa_season_2/reel_2.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_2.png',
        viewCount: 500,
        isDemo: false,
      );
      const reelZero = Reel(
        id: 'qa-reel-zero',
        videoUrl: 'assets/qa_season_2/reel_3.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_3.png',
        viewCount: 0,
        isDemo: false,
        insights: ReelInsights(
          audienceBreakdown: ReelAudienceBreakdown(
            followers: 0,
            nonFollowers: 0,
            total: 0,
          ),
        ),
      );

      final profile = ProfileRecord(
        id: qaSeason2ProfileId,
        username: 'qa_season_2',
        displayName: 'QA Season 2 [Test Data]',
        postsCount: 3,
        followersCount: 500,
        followingCount: 10,
        bio: 'QA',
        hashtags: '#qa',
        isSampleMetrics: false,
        reels: const [reel7030, reelNoSplit, reelZero],
      );
      await provider.saveProfile(profile, makeActive: true);

      await tester.pumpWidget(
        _wrap(provider, const ReelInsightsScreen(reel: reel7030)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Audience'));
      await tester.pumpAndSettle();

      final trackF = find.byKey(const ValueKey('audience-track-Followers'));
      final fillF = find.byKey(const ValueKey('audience-fill-Followers'));
      final trackNF = find.byKey(
        const ValueKey('audience-track-Non-followers'),
      );
      final fillNF = find.byKey(const ValueKey('audience-fill-Non-followers'));

      expect(tester.getSize(fillF).height, greaterThan(0));
      expect(
        tester.getSize(fillF).width / tester.getSize(trackF).width,
        closeTo(0.70, 0.02),
      );
      expect(
        tester.getSize(fillNF).width / tester.getSize(trackNF).width,
        closeTo(0.30, 0.02),
      );

      // Save updated 400 / 600 split via ProfileProvider and verify rebuild.
      await provider.saveProfile(
        profile.copyWith(
          reels: [
            reel7030.copyWith(
              insights: const ReelInsights(
                audienceBreakdown: ReelAudienceBreakdown(
                  followers: 400,
                  nonFollowers: 600,
                  total: 1000,
                ),
              ),
            ),
            reelNoSplit,
            reelZero,
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getSize(fillF).width / tester.getSize(trackF).width,
        closeTo(0.40, 0.02),
      );
      expect(
        tester.getSize(fillNF).width / tester.getSize(trackNF).width,
        closeTo(0.60, 0.02),
      );

      // Total without split -> neutral bar labeled "Audience split unavailable".
      await tester.pumpWidget(
        _wrap(provider, const ReelInsightsScreen(reel: reelNoSplit)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Audience'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('audience-split-unavailable')),
        findsOneWidget,
      );
      expect(find.text('Audience split unavailable'), findsOneWidget);

      // Recorded zero -> empty track (0.0% width).
      await tester.pumpWidget(
        _wrap(provider, const ReelInsightsScreen(reel: reelZero)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Audience'));
      await tester.pumpAndSettle();
      expect(tester.getSize(fillF).width, 0.0);
      expect(tester.getSize(fillNF).width, 0.0);
    },
  );
}
