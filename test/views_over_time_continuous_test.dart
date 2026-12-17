import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Models/reel.dart';
import 'package:instagram/Models/reel_view_history.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/Res/app_typography.dart';
import 'package:instagram/View/Reels/reel_insights_screen.dart';
import 'package:instagram/View/Reels/widgets/reel_views_chart.dart';
import 'package:instagram/View/Settings/reel_analytics_editor_screen.dart';
import 'package:instagram/View_Model/provider/profile_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _RecordedOp {
  _RecordedOp.path(this.bounds, this.color) : isCircle = false;
  _RecordedOp.circle(this.color) : bounds = Rect.zero, isCircle = true;

  final Rect bounds;
  final Color color;
  final bool isCircle;
}

final class _RecordingCanvas implements Canvas {
  final List<_RecordedOp> ops = [];

  @override
  void drawPath(Path path, Paint paint) {
    ops.add(_RecordedOp.path(path.getBounds(), paint.color));
  }

  @override
  void drawCircle(Offset c, double radius, Paint paint) {
    ops.add(_RecordedOp.circle(paint.color));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  testWidgets(
    'Views over time draws one continuous magenta path across missing dates with no permanent dots',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});

      final repo = ProfileRepository();
      final provider = ProfileProvider(repository: repo);

      // Unsorted points with missing calendar days and a flat segment.
      final history = ReelViewHistory(
        all: ReelViewSeries([
          ReelViewPoint(DateTime.utc(2026, 12, 5), 340000),
          ReelViewPoint(DateTime.utc(2026, 11, 25), 0),
          ReelViewPoint(DateTime.utc(2026, 11, 28), 340000),
        ], isComplete: true),
        followers: ReelViewSeries([
          ReelViewPoint(DateTime.utc(2026, 11, 25), 0),
          ReelViewPoint(DateTime.utc(2026, 11, 28), 119000),
          ReelViewPoint(DateTime.utc(2026, 12, 5), 119000),
        ], isComplete: true),
        nonFollowers: ReelViewSeries([
          ReelViewPoint(DateTime.utc(2026, 11, 25), 0),
          ReelViewPoint(DateTime.utc(2026, 11, 28), 221000),
          ReelViewPoint(DateTime.utc(2026, 12, 5), 221000),
        ], isComplete: true),
      );

      final reel = Reel(
        id: 'qa-s2-reel-1',
        videoUrl: 'assets/qa_season_2/reel_1.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_1.png',
        viewCount: 340000,
        isDemo: false,
        insights: ReelInsights(viewHistory: history),
      );

      final profile = ProfileRecord(
        id: 'qa-season-2',
        username: 'qa_season_2',
        displayName: 'QA Season 2 [Test Data]',
        postsCount: 1,
        followersCount: 500,
        followingCount: 10,
        bio: 'QA',
        hashtags: '#qa',
        isSampleMetrics: false,
        reels: [reel],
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
                MaterialApp(home: ReelInsightsScreen(reel: reel)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> verifySingleContinuousPath(String filterLabel) async {
        final chartFinder = find.byType(ReelViewsChart);
        await tester.ensureVisible(chartFinder);
        await tester.pumpAndSettle();

        final paintFinder = find.descendant(
          of: chartFinder,
          matching: find.byWidgetPredicate(
            (w) =>
                w is CustomPaint &&
                w.painter != null &&
                w.painter.runtimeType.toString() == '_ViewsPainter',
          ),
        );
        final customPaint = tester.widget<CustomPaint>(paintFinder);
        final canvas = _RecordingCanvas();
        customPaint.painter!.paint(canvas, tester.getSize(chartFinder));

        final magentaPaths = canvas.ops
            .where(
              (op) =>
                  !op.isCircle &&
                  op.color.toARGB32() ==
                      AppTypography.reelChartAccentColor.toARGB32(),
            )
            .toList();
        final permanentCircles = canvas.ops.where((op) => op.isCircle).toList();

        expect(
          magentaPaths.length,
          1,
          reason:
              '$filterLabel should render exactly 1 continuous path (ops=${canvas.ops.length})',
        );
        expect(
          magentaPaths.single.bounds.width,
          greaterThan(200),
          reason: '$filterLabel path should span from first to last date',
        );
        expect(
          permanentCircles,
          isEmpty,
          reason: '$filterLabel should have no permanent dots',
        );
      }

      // Check All, Followers, and Non-followers filters.
      await verifySingleContinuousPath('All');

      await tester.ensureVisible(find.text('Followers'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Followers'));
      await tester.pumpAndSettle();
      await verifySingleContinuousPath('Followers');

      await tester.ensureVisible(find.text('Non-followers'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Non-followers'));
      await tester.pumpAndSettle();
      await verifySingleContinuousPath('Non-followers');

      // Tap chart to verify tooltip stays tied to recorded points.
      await tester.ensureVisible(find.text('All'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(ReelViewsChart));
      await tester.pumpAndSettle();
      final chartBox = tester.getRect(find.byType(ReelViewsChart));
      await tester.tapAt(Offset(chartBox.right - 20, chartBox.center.dy));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('reel-views-tooltip')), findsOneWidget);
      expect(find.text('340,000'), findsWidgets);
      expect(find.text('Dec 5'), findsWidgets);

      // Save updated analytics via ProfileProvider and verify chart rebuilds.
      final updatedHistory = ReelViewHistory(
        all: ReelViewSeries([
          ReelViewPoint(DateTime.utc(2026, 11, 25), 0),
          ReelViewPoint(DateTime.utc(2026, 11, 29), 500000),
          ReelViewPoint(DateTime.utc(2026, 12, 5), 500000),
        ], isComplete: true),
      );
      await provider.saveProfile(
        profile.copyWith(
          reels: [
            reel.copyWith(insights: ReelInsights(viewHistory: updatedHistory)),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await tester.tapAt(Offset(chartBox.right - 20, chartBox.center.dy));
      await tester.pumpAndSettle();
      expect(find.text('500,000'), findsWidgets);
    },
  );

  testWidgets(
    'Views over time handles 0 dates and 1 date without an empty plot',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});

      final repo = ProfileRepository();
      final provider = ProfileProvider(repository: repo);

      final reelOnePoint = Reel(
        id: 'reel-one-point',
        videoUrl: 'assets/qa_season_2/reel_1.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_1.png',
        viewCount: 12222222,
        isDemo: false,
        insights: ReelInsights(
          viewHistory: ReelViewHistory(
            all: ReelViewSeries([
              ReelViewPoint(DateTime.utc(2026, 11, 30), 22222222),
            ], isComplete: true),
          ),
        ),
      );
      const reelZeroPoints = Reel(
        id: 'reel-zero-points',
        videoUrl: 'assets/qa_season_2/reel_2.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_2.png',
        viewCount: 1000,
        isDemo: false,
      );

      final profile = ProfileRecord(
        id: 'qa-single',
        username: 'ssss',
        displayName: 'dssd',
        postsCount: 2,
        followersCount: 100,
        followingCount: 10,
        bio: 'QA',
        hashtags: '',
        isSampleMetrics: false,
        reels: [reelOnePoint, reelZeroPoints],
      );
      await provider.saveProfile(profile, makeActive: true);

      // 1 distinct date -> shows saved date + value + prompt, no empty chart.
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
              home: ReelInsightsScreen(reel: reelOnePoint),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ReelViewsChart), findsNothing);
      expect(
        find.byKey(const ValueKey('reel-views-single-observation')),
        findsOneWidget,
      );
      expect(find.text('22,222,222 views'), findsOneWidget);
      expect(find.textContaining('Nov 30'), findsOneWidget);
      expect(
        find.text('Add another dated observation to see a trend.'),
        findsOneWidget,
      );

      // Switching to Followers (0 dates) shows "No dated views available."
      await tester.ensureVisible(find.text('Followers'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Followers'));
      await tester.pumpAndSettle();
      expect(find.text('No dated views available.'), findsOneWidget);
      expect(find.byType(ReelViewsChart), findsNothing);
    },
  );

  testWidgets(
    'ReelAnalyticsEditorScreen shows observation counts, unit labels, and integrity warnings without blocking 1-date save',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});

      final repo = ProfileRepository();
      final provider = ProfileProvider(repository: repo);

      final reel = Reel(
        id: 'reel-editor-check',
        videoUrl: 'assets/qa_season_2/reel_1.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_1.png',
        viewCount: 1000,
        publishedAt: DateTime.utc(2026, 12, 1),
        isDemo: false,
        insights: ReelInsights(
          viewHistory: ReelViewHistory(
            all: ReelViewSeries([
              ReelViewPoint(DateTime.utc(2026, 11, 29), 1500),
            ], isComplete: true),
            followers: ReelViewSeries([
              ReelViewPoint(DateTime.utc(2026, 12, 2), 900),
            ], isComplete: true),
          ),
        ),
      );
      final profile = ProfileRecord(
        id: 'qa-editor',
        username: 'qa_editor',
        displayName: 'QA Editor',
        postsCount: 1,
        followersCount: 100,
        followingCount: 10,
        bio: 'QA',
        hashtags: '',
        isSampleMetrics: false,
        reels: [reel],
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
              home: ReelAnalyticsEditorScreen(reel: reel),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Unit labels clearly state views count.
      expect(find.text('Followers (views count)'), findsOneWidget);
      expect(find.text('Non-followers (views count)'), findsOneWidget);

      // Observation counts + 2-date guidance + integrity warnings visible.
      final summaryFinder = find.byKey(
        const ValueKey('dated-views-observation-summary'),
      );
      await tester.ensureVisible(summaryFinder);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Dated observations — All: 1, Followers: 1, Non-followers: 0. '
          'A trend needs at least two distinct dates.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('dated-views-integrity-warning')),
        findsOneWidget,
      );
      expect(find.textContaining('before the publish date'), findsOneWidget);
      expect(
        find.textContaining('exceed Summary views (1000)'),
        findsOneWidget,
      );

      // Save still succeeds with 1 dated observation.
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        provider.activeProfile?.reels.single.insights.viewHistory?.all.length,
        1,
      );
    },
  );
}
