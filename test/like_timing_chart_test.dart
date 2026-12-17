import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/reel.dart';
import 'package:instagram/Repository/qa_season_2_seed.dart';
import 'package:instagram/Res/app_typography.dart';
import 'package:instagram/View/Reels/widgets/reel_like_timing_section.dart';
import 'package:instagram/View/Settings/reel_analytics_editor_screen.dart';
import 'package:material_ui/material_ui.dart';
      
final class _RecordedPath {
  _RecordedPath(this.bounds, this.color);

  final Rect bounds;  
  final Color color;
}

final class _RecordingCanvas implements Canvas {
  final List<_RecordedPath> paths = [];

  @override
  void drawPath(Path path, Paint paint) {
    paths.add(_RecordedPath(path.getBounds(), paint.color));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Widget _wrap(Widget child) => ScreenUtilInit(
  designSize: const Size(390, 844),
  minTextAdapt: true,
  splitScreenMode: true,
  ensureScreenSize: true,
  builder: (_, _) => MaterialApp(
    key: UniqueKey(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  testWidgets(
    'qa-s2-reel-3 renders 5 share points across full 0:00-0:30 range with share label and tooltip',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final profile = QaSeason2Seed.buildProfile(
        avatarPath: 'assets/qa_season_2/avatar.png',
        videoPaths: [
          for (var i = 1; i <= 6; i++) 'assets/qa_season_2/reel_$i.mp4',
        ],
        posterPaths: [
          for (var i = 1; i <= 6; i++) 'assets/qa_season_2/poster_$i.png',
        ],
      );
      final reel3 = profile.reels.firstWhere((r) => r.id == 'qa-s2-reel-3');
      final points = reel3.insights.likeTimingSeries!.points;
      expect(points.length, 5);
      expect(points.first.elapsedSeconds, 0);
      expect(points.first.percentage, 0);
      expect(points.last.elapsedSeconds, 30);
      expect(points.last.percentage, 0);
      expect(
        reel3.insights.likeTimingSeries!.seriesType,
        ReelLikeTimingSeriesType.share,
      );

      await tester.pumpWidget(_wrap(ReelLikeTimingSection(reel: reel3)));
      await tester.pumpAndSettle();

      expect(find.text('Share of likes at each timestamp'), findsOneWidget);

      final chartFinder = find.byKey(const ValueKey('reel-like-timing-chart'));
      final plotFinder = find.byKey(const ValueKey('reel-like-timing-plot'));
      final customPaint = tester.widget<CustomPaint>(
        find.descendant(
          of: chartFinder,
          matching: find.byWidgetPredicate(
            (w) =>
                w is CustomPaint &&
                w.painter != null &&
                w.painter.runtimeType.toString() == '_LikeTimingPainter',
          ),
        ),
      );
      final canvas = _RecordingCanvas();
      customPaint.painter!.paint(canvas, tester.getSize(chartFinder));

      final magenta = canvas.paths
          .where(
            (p) =>
                p.color.toARGB32() ==
                AppTypography.reelChartAccentColor.toARGB32(),
          )
          .toList();
      expect(magenta.length, 1);
      final plotRect = tester.getRect(plotFinder);
      final chartRect = tester.getRect(chartFinder);
      final plotLocalLeft = plotRect.left - chartRect.left;
      final plotLocalRight = plotRect.right - chartRect.left;
      expect(magenta.single.bounds.left, closeTo(plotLocalLeft, 1.0));
      expect(magenta.single.bounds.right, closeTo(plotLocalRight, 1.0));

      // Tap center (0:15) -> tooltip shows 46% of likes.
      await tester.tapAt(plotRect.center);
      await tester.pumpAndSettle();
      expect(find.text('46% of likes'), findsOneWidget);
      expect(find.text('0:15'), findsOneWidget);
    },
  );

  testWidgets(
    'Cumulative series labels cumulative % and legacy series without seriesType draws only recorded span',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const cumulativeReel = Reel(
        id: 'cumulative-reel',
        videoUrl: 'assets/qa_season_2/reel_1.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_1.png',
        viewCount: 100,
        durationSeconds: 20,
        isDemo: false,
        insights: ReelInsights(
          likeTimingSeries: ReelLikeTimingSeries(
            seriesType: ReelLikeTimingSeriesType.cumulative,
            points: [
              ReelLikeTimingPoint(elapsedSeconds: 0, percentage: 0),
              ReelLikeTimingPoint(elapsedSeconds: 10, percentage: 29),
              ReelLikeTimingPoint(elapsedSeconds: 20, percentage: 72),
            ],
          ),
        ),
      );

      await tester.pumpWidget(
        _wrap(const ReelLikeTimingSection(reel: cumulativeReel)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cumulative % of likes'), findsOneWidget);

      final plotFinder = find.byKey(const ValueKey('reel-like-timing-plot'));
      await tester.tapAt(tester.getRect(plotFinder).center);
      await tester.pumpAndSettle();
      expect(find.text('29% cumulative'), findsOneWidget);

      // Legacy JSON without seriesType leaves seriesType null and does not generate endpoints.
      final legacy = ReelLikeTimingSeries.fromJson({
        'points': [
          {'elapsedSeconds': 5.0, 'percentage': 20.0},
          {'elapsedSeconds': 15.0, 'percentage': 50.0},
        ],
      });
      expect(legacy.seriesType, isNull);
      final legacyReel = Reel(
        id: 'legacy-reel',
        videoUrl: 'assets/qa_season_2/reel_1.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_1.png',
        viewCount: 100,
        durationSeconds: 30,
        isDemo: false,
        insights: ReelInsights(likeTimingSeries: legacy),
      );

      await tester.pumpWidget(_wrap(ReelLikeTimingSection(reel: legacyReel)));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('like-timing-series-type-label')),
        findsNothing,
      );

      final chartFinder = find.byKey(const ValueKey('reel-like-timing-chart'));
      final customPaint = tester.widget<CustomPaint>(
        find.descendant(
          of: chartFinder,
          matching: find.byWidgetPredicate(
            (w) =>
                w is CustomPaint &&
                w.painter != null &&
                w.painter.runtimeType.toString() == '_LikeTimingPainter',
          ),
        ),
      );
      final canvas = _RecordingCanvas();
      customPaint.painter!.paint(canvas, tester.getSize(chartFinder));
      final magenta = canvas.paths.singleWhere(
        (p) =>
            p.color.toARGB32() == AppTypography.reelChartAccentColor.toARGB32(),
      );
      final plotRect = tester.getRect(plotFinder);
      final chartRect = tester.getRect(chartFinder);
      final plotWidth = plotRect.width;
      final plotLeft = plotRect.left - chartRect.left;
      // Should span 5/30..15/30 of plotWidth, NOT 0..30/30.
      expect(
        magenta.bounds.left,
        closeTo(plotLeft + plotWidth * (5 / 30), 1.5),
      );
      expect(
        magenta.bounds.right,
        closeTo(plotLeft + plotWidth * (15 / 30), 1.5),
      );
    },
  );

  testWidgets(
    'ReelAnalyticsEditorScreen prefills Like timing type and persists selection with existing points',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const reel = Reel(
        id: 'qa-s2-reel-3',
        videoUrl: 'assets/qa_season_2/reel_3.mp4',
        thumbnailUrl: 'assets/qa_season_2/poster_3.png',
        viewCount: 120000,
        durationSeconds: 30,
        isDemo: false,
        insights: ReelInsights(
          likeTimingSeries: ReelLikeTimingSeries(
            seriesType: null,
            points: [
              ReelLikeTimingPoint(elapsedSeconds: 0, percentage: 0),
              ReelLikeTimingPoint(elapsedSeconds: 5, percentage: 22),
              ReelLikeTimingPoint(elapsedSeconds: 15, percentage: 46),
              ReelLikeTimingPoint(elapsedSeconds: 25, percentage: 32),
              ReelLikeTimingPoint(elapsedSeconds: 30, percentage: 0),
            ],
          ),
        ),
      );

      Reel? savedResult;
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          minTextAdapt: true,
          splitScreenMode: true,
          ensureScreenSize: true,
          builder: (_, _) => MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      savedResult = await Navigator.of(context).push<Reel>(
                        MaterialPageRoute<Reel>(
                          builder: (_) =>
                              const ReelAnalyticsEditorScreen(reel: reel),
                        ),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final dropdown = find
          .byKey(const ValueKey('like-timing-type-dropdown'))
          .first;
      while (dropdown.evaluate().isEmpty) {
        await tester.drag(find.byType(ListView), const Offset(0, -400));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(dropdown);
      await tester.pumpAndSettle();
      expect(find.text('Unspecified'), findsWidgets);

      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Share of likes').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(savedResult, isNotNull);
      final savedSeries = savedResult!.insights.likeTimingSeries!;
      expect(savedSeries.seriesType, ReelLikeTimingSeriesType.share);
      expect(savedSeries.points.length, 5);
      expect(savedSeries.points[2].elapsedSeconds, 15);
      expect(savedSeries.points[2].percentage, 46);
    },
  );
}
