import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/dashboard_summary.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Models/reel.dart';
import 'package:instagram/Models/reel_view_history.dart';
import 'package:instagram/Repository/dashboard_summary_repository.dart';
import 'package:instagram/Repository/profile_reels_repository.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/View/Dashboard/dashboard_screen.dart';
import 'package:instagram/View/Profile/profile_screen.dart';
import 'package:instagram/View/Reels/reel_insights_screen.dart';
import 'package:instagram/View/Reels/reel_viewer_screen.dart';
import 'package:instagram/View/Reels/widgets/reel_views_chart.dart';
import 'package:instagram/View_Model/provider/profile_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Widget wrap(Widget child, {ProfileProvider? provider}) {
    final app = ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, _) => MaterialApp(home: child),
    );
    if (provider == null) return app;
    return ChangeNotifierProvider<ProfileProvider>.value(
      value: provider,
      child: app,
    );
  }

  testWidgets('ProfileScreen hides demo figures and renders verified data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final demoProvider = ProfileProvider(repository: ProfileRepository());
    await tester.pumpWidget(
      wrap(const ProfileScreen(), provider: demoProvider),
    );
    await tester.pumpAndSettle();

    expect(find.text('No analytics available'), findsOneWidget);
    expect(find.text('Demo analytics'), findsNothing);
    expect(find.text('Sample metrics'), findsNothing);
    expect(find.text('Sample reels'), findsNothing);
    expect(find.text('805.7K'), findsNothing);

    final verifiedProfile = ProfileRecord(
      id: 'verified-1',
      username: 'verified_creator',
      displayName: 'Verified Creator',
      postsCount: 5,
      followersCount: 1200,
      followingCount: 40,
      bio: 'Verified bio',
      hashtags: '#verified',
      viewsLast30Days: 2500000,
      isSampleMetrics: false,
      reels: [
        demoProfileReels.first.copyWith(
          id: 'verified-reel-1',
          viewCount: 12000,
          isDemo: false,
        ),
      ],
    );
    final verifiedProvider = ProfileProvider(
      repository: ProfileRepository(),
      initialProfile: verifiedProfile,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      wrap(const ProfileScreen(), provider: verifiedProvider),
    );
    await tester.pumpAndSettle();

    expect(find.text('2.5M views in the last 30 days.'), findsOneWidget);
    expect(find.text('12K'), findsOneWidget);
    expect(find.text('Demo analytics'), findsNothing);
  });

  testWidgets('ReelViewerScreen hides demo metrics and renders verified data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrap(ReelViewerScreen(reel: demoProfileReels.first)),
    );
    await tester.pumpAndSettle();

    expect(find.text('No analytics available'), findsOneWidget);
    expect(find.text('Demo analytics'), findsNothing);
    expect(find.text('9,152'), findsNothing);
    expect(find.text('805.7K views'), findsNothing);

    final verifiedReel = demoProfileReels.first.copyWith(
      id: 'verified-viewer-reel',
      viewCount: 12000,
      isDemo: false,
      metrics: const ReelMetrics(
        likes: 345,
        comments: 12,
        reposts: 4,
        shares: 9,
        saves: 21,
      ),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(wrap(ReelViewerScreen(reel: verifiedReel)));
    await tester.pumpAndSettle();

    expect(find.text('12K views'), findsOneWidget);
    expect(find.text('345'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
  });

  testWidgets(
    'DashboardScreen hides demo analytics across Home, Performance, Audience and renders verified data',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(wrap(const DashboardScreen()));
      await tester.pumpAndSettle();

      expect(find.text('No analytics available'), findsOneWidget);
      expect(find.text('Demo analytics'), findsNothing);
      expect(find.text('1,889,968'), findsNothing);

      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();
      expect(find.text('No analytics available'), findsOneWidget);
      expect(find.text('1,889,968'), findsNothing);

      final audienceTab = find.text('Audience');
      await tester.ensureVisible(audienceTab);
      await tester.pumpAndSettle();
      await tester.tap(audienceTab);
      await tester.pumpAndSettle();
      expect(find.text('No analytics available'), findsOneWidget);

      final verifiedSummary = DashboardSummary(
        views: 42000,
        followers: 900,
        netFollowers: 25,
        isSample: false,
        viewsTrend: [
          ReelViewPoint(DateTime.utc(2026, 11, 25), 0),
          ReelViewPoint(DateTime.utc(2026, 12, 5), 42000),
        ],
      );
      final verifiedRepo = DashboardSummaryRepository({
        DashboardSummaryPeriod.thirtyDays: verifiedSummary,
      });
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        wrap(DashboardScreen(summaryRepository: verifiedRepo)),
      );
      await tester.pumpAndSettle();

      expect(find.text('42,000'), findsOneWidget);
      expect(find.text('900'), findsOneWidget);
      expect(find.byType(ReelViewsChart), findsOneWidget);
    },
  );

  testWidgets(
    'Both ReelInsightsScreen entry points hide demo analytics and render verified data',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final mode in ReelInsightsEntryMode.values) {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          wrap(
            ReelInsightsScreen(reel: demoProfileReels.first, entryMode: mode),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Demo analytics'), findsNothing);
        expect(find.text('9.2K'), findsNothing);
        expect(find.text('No analytics available'), findsOneWidget);
      }

      final verifiedReel = demoProfileReels.first.copyWith(
        id: 'verified-insights-reel',
        viewCount: 50000,
        isDemo: false,
        metrics: const ReelMetrics(likes: 1500, comments: 40, shares: 22),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        wrap(
          ReelInsightsScreen(
            reel: verifiedReel,
            entryMode: ReelInsightsEntryMode.viewer,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1.5K'), findsOneWidget);
      expect(find.text('40'), findsOneWidget);
      expect(find.text('22'), findsOneWidget);
    },
  );
}
