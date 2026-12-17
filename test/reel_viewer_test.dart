import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Core/app.dart';
import 'package:instagram/Models/reel.dart';
import 'package:instagram/Models/reel_view_history.dart';
import 'package:instagram/Repository/profile_reels_repository.dart';
import 'package:instagram/Res/app_typography.dart';
import 'package:instagram/Res/reel_formatters.dart';
import 'package:instagram/View/Profile/profile_screen.dart';
import 'package:instagram/View/Reels/reel_insights_screen.dart';
import 'package:instagram/View/Reels/reel_viewer_screen.dart';
import 'package:instagram/View/Reels/widgets/reel_insights_summary.dart';
import 'package:instagram/View/Reels/widgets/reel_audience_section.dart';
import 'package:instagram/View/Reels/widgets/reel_engagement_section.dart';
import 'package:instagram/View/Reels/widgets/reel_like_timing_section.dart';
import 'package:instagram/View/Reels/widgets/reel_view_impacts.dart';
import 'package:instagram/View/Reels/widgets/reel_retention_chart.dart';
import 'package:instagram/View/Reels/widgets/reel_views_chart.dart';
import 'package:instagram/View/Reels/widgets/reel_views_over_time.dart';
import 'package:instagram/View/Reels/widgets/reel_view_sources_section.dart';
import 'package:instagram/View/Reels/widgets/reel_watch_duration_section.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Each tile opens its own poster and preserves scroll on Back', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 540));
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
    await tester.pumpAndSettle();

    final profile = find.byType(ProfileScreen);
    final profileScroll = find
        .descendant(of: profile, matching: find.byType(Scrollable))
        .first;
    final scrollPosition = tester
        .state<ScrollableState>(profileScroll)
        .position;
    scrollPosition.jumpTo(scrollPosition.maxScrollExtent);
    await tester.pumpAndSettle();
    final before = scrollPosition.pixels;
    expect(before, greaterThan(0));

    for (final (index, reel) in demoProfileReels.indexed) {
      await tester.tap(find.byKey(ValueKey(reel.id)));
      await tester.pumpAndSettle();

      final viewer = find.byType(ReelViewerScreen);
      expect(tester.widget<ReelViewerScreen>(viewer).reel, same(reel));
      final images = tester.widgetList<Image>(
        find.descendant(of: viewer, matching: find.byType(Image)),
      );
      final poster = images
          .map((image) => image.image)
          .whereType<NetworkImage>();
      expect(poster.single.url, reel.thumbnailUrl);
      expect(
        find.text('${formatReelViews(reel.viewCount)} views'),
        findsOneWidget,
      );
      expect(find.text(reel.caption!), findsOneWidget);
      expect(find.text(formatReelMetric(reel.metrics.likes)), findsOneWidget);
      expect(find.text('Get inspired on Edits'), findsOneWidget);
      expect(find.text('Demo data'), findsNothing);

      if (index == 1) {
        await tester.binding.handlePopRoute();
      } else {
        await tester.tap(find.byTooltip('Back'));
      }
      await tester.pumpAndSettle();
      expect(viewer, findsNothing);
      expect(
        tester.state<ScrollableState>(profileScroll).position,
        same(scrollPosition),
      );
      expect(scrollPosition.pixels, closeTo(before, 0.001));
    }
  });

  for (final (index, width) in [320.0, 390.0].indexed) {
    testWidgets('Insights keeps the selected reel at $width dp', (
      tester,
    ) async {
      setViewport(tester, Size(width, 844));
      tester.view.padding = const FakeViewPadding(top: 24);
      addTearDown(tester.view.resetPadding);
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
      await tester.pumpAndSettle();

      final reel = demoProfileReels[index];
      final tile = find.byKey(ValueKey(reel.id));
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();
      final viewer = find.byType(ReelViewerScreen);
      final viewerWidget = tester.widget<ReelViewerScreen>(viewer);
      final insightsButton = find.byTooltip('Reel insights');
      await tester.ensureVisible(insightsButton);
      await tester.pumpAndSettle();
      expect(tester.getSize(insightsButton), const Size.square(48));
      await tester.tap(insightsButton);
      await tester.pumpAndSettle();

      final insights = find.byType(ReelInsightsScreen);
      expect(tester.widget<ReelInsightsScreen>(insights).reel, same(reel));
      expect(tester.widget<ReelInsightsScreen>(insights).reelId, reel.id);
      expect(
        tester.widget<ReelInsightsScreen>(insights).entryMode,
        ReelInsightsEntryMode.viewer,
      );
      final title = find.text('Reel insights');
      final paragraph = tester.renderObject<RenderParagraph>(title);
      expect(paragraph.text.style?.fontFamily, 'Roboto');
      expect(paragraph.text.style?.fontSize, 18);
      expect(paragraph.text.style?.fontWeight, FontWeight.w600);
      expect(paragraph.text.style?.color, const Color(0xFF171717));
      expect(paragraph.didExceedMaxLines, isFalse);

      final header = find.byKey(const ValueKey('reel-insights-header'));
      final toolbar = find.byKey(const ValueKey('reel-insights-toolbar'));
      final headerRow = find
          .ancestor(of: title, matching: find.byType(Row))
          .first;
      final toolbarRect = tester.getRect(toolbar);
      expect(tester.getRect(headerRow).top, 28);
      expect(toolbarRect.top, 24);
      expect(toolbarRect.height, greaterThanOrEqualTo(56));
      expect(tester.widget<ColoredBox>(header).color, Colors.white);
      final divider = find.byKey(
        const ValueKey('reel-insights-toolbar-divider'),
      );
      expect(tester.getRect(divider).top, closeTo(toolbarRect.bottom, 0.001));
      expect(tester.getRect(divider).width, closeTo(width, 0.001));
      final titleBounds = tester.getRect(title);
      final backButton = find.byTooltip('Back');
      final back = tester.getRect(backButton);
      final backIcon = tester.widget<Icon>(
        find.descendant(
          of: backButton,
          matching: find.byIcon(Icons.arrow_back),
        ),
      );
      expect(back.size, const Size.square(48));
      expect(titleBounds.left - back.right, closeTo(8.w, 0.001));
      expect(titleBounds.center.dy, closeTo(back.center.dy, 0.001));
      expect(backIcon.size, 24);
      expect(
        find.descendant(
          of: toolbar,
          matching: find.byIcon(Icons.trending_up_rounded),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: toolbar, matching: find.byIcon(Icons.more_vert)),
        findsOneWidget,
      );

      expect(find.byKey(const ValueKey('insights-reel-strip')), findsNothing);
      final preview = find.byKey(
        const ValueKey('reel-insights-single-preview'),
      );
      final poster = tester.widget<Image>(
        find.byKey(ValueKey('reel-insights-single-preview-image-${reel.id}')),
      );
      expect((poster.image as NetworkImage).url, reel.thumbnailUrl);
      expect(poster.fit, BoxFit.cover);
      expect(poster.alignment, Alignment.center);
      final bounds = tester.getRect(preview);
      expect(bounds.width, closeTo(width * 0.76, 0.001));
      expect(bounds.height, closeTo(bounds.width, 0.001));
      expect(bounds.center.dx, closeTo(width / 2, 1));
      expect(bounds.top, closeTo(tester.getRect(header).bottom + 16, 0.001));
      final metricCells = [
        for (final (name, count) in [
          ('likes', reel.metrics.likes),
          ('comments', reel.metrics.comments),
          ('reposts', reel.metrics.reposts),
          ('shares', reel.metrics.shares),
          ('saves', reel.metrics.saves),
        ])
          find.byWidgetPredicate(
            (widget) =>
                widget is Semantics &&
                widget.properties.label == '${formatReelMetric(count)} $name',
          ),
      ];
      final cellWidth = tester.getSize(metricCells.first).width;
      for (final (index, cell) in metricCells.indexed) {
        expect(tester.getSize(cell).width, closeTo(cellWidth, 0.001));
        expect(
          tester.getCenter(cell).dx - tester.getCenter(metricCells.first).dx,
          closeTo(cellWidth * index, 0.001),
        );
      }
      expect(find.text(formatReelViews(reel.metrics.likes!)), findsOneWidget);
      expect(find.text('Demo data'), findsNothing);
      // Network requests fail in widget tests; the poster keeps its slot.
      final fallback = find.byIcon(Icons.image_not_supported_outlined);
      expect(tester.getCenter(fallback), bounds.center);

      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await tester.pumpAndSettle();
      expect(tester.getRect(headerRow).top, 28);
      expect(tester.getSize(toolbar).height, greaterThanOrEqualTo(56));
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(tester.takeException(), isNull);

      final outer = tester
          .state<NestedScrollViewState>(find.byType(NestedScrollView))
          .outerController;
      outer.jumpTo(outer.position.maxScrollExtent);
      await tester.pumpAndSettle();
      for (final value
          in index == 0
              ? ['805,721', '90,115', '17s', '0']
              : ['937,218', '104,232', '21s', '12']) {
        expect(find.text(value), findsOneWidget);
      }
      expect(
        find.descendant(
          of: find.byType(ReelInsightsSummary),
          matching: find.text('Sample metrics'),
        ),
        findsNothing,
      );

      if (index == 0) {
        outer.jumpTo(0);
        await tester.pumpAndSettle();
        await tester.tap(backButton);
      } else {
        await tester.binding.handlePopRoute();
      }
      await tester.pumpAndSettle();
      expect(insights, findsNothing);
      expect(tester.widget<ReelViewerScreen>(viewer), same(viewerWidget));
    });
  }

  for (final width in [320.0, 390.0]) {
    testWidgets('Insights reel strip selects and updates at $width dp', (
      tester,
    ) async {
      setViewport(tester, Size(width, 844));
      final secondReel = demoProfileReels[1];
      final firstReel = demoProfileReels.first;
      await openInsights(tester, reel: secondReel);

      final strip = find.byKey(const ValueKey('insights-reel-strip'));
      expect(tester.widget<ListView>(strip).scrollDirection, Axis.horizontal);

      Finder cardFor(Reel reel) =>
          find.byKey(ValueKey('insights-reel-card-${reel.id}'));
      Finder cellFor(Reel reel) =>
          find.byKey(ValueKey('insights-reel-cell-${reel.id}'));

      void expectSelected(Reel reel) {
        expect(
          tester
              .widget<ReelInsightsSummary>(find.byType(ReelInsightsSummary))
              .reel
              .id,
          reel.id,
        );
        expect(
          tester
              .widget<ReelViewsOverTime>(find.byType(ReelViewsOverTime))
              .reel
              .id,
          reel.id,
        );
        expect(find.text(formatReelViews(reel.metrics.likes!)), findsOneWidget);
        expect(
          (tester.widget<AnimatedContainer>(cardFor(reel)).decoration
                  as BoxDecoration)
              .border,
          isNotNull,
        );
        expect(tester.getCenter(cardFor(reel)).dx, closeTo(width / 2, 1));
      }

      expectSelected(secondReel);
      for (final reel in [firstReel, secondReel, demoProfileReels[2]]) {
        final bounds = tester.getRect(cardFor(reel));
        expect(bounds.left, greaterThanOrEqualTo(tester.getRect(strip).left));
        expect(bounds.right, lessThanOrEqualTo(tester.getRect(strip).right));
      }

      await tester.tap(
        find.byKey(ValueKey('insights-reel-select-${firstReel.id}')),
      );
      await tester.pumpAndSettle();
      expectSelected(firstReel);
      expect(find.byType(ReelInsightsScreen), findsOneWidget);

      final cellWidth = tester.getSize(cellFor(firstReel)).width;
      await tester.drag(strip, Offset(-cellWidth, 0));
      await tester.pumpAndSettle();
      expectSelected(secondReel);
      expect(tester.takeException(), isNull);
    });
  }

  for (final width in [320.0, 390.0]) {
    testWidgets('Insights header stays visible at $width dp and 200% text', (
      tester,
    ) async {
      setViewport(tester, Size(width, 844), scale: 2);
      tester.view.padding = const FakeViewPadding(top: 24);
      addTearDown(tester.view.resetPadding);
      await openInsights(tester);

      final title = find.text('Insights');
      final titleBounds = tester.getRect(title);
      final paragraph = tester.renderObject<RenderParagraph>(title);
      final toolbar = find.byKey(const ValueKey('reel-insights-toolbar'));
      final toolbarBounds = tester.getRect(toolbar);
      final backButton = find.byTooltip('Back');
      final backBounds = tester.getRect(backButton);
      final backIcon = tester.widget<Icon>(
        find.descendant(
          of: backButton,
          matching: find.byIcon(Icons.arrow_back),
        ),
      );
      final divider = find.byKey(
        const ValueKey('reel-insights-toolbar-divider'),
      );

      expect(paragraph.text.style?.fontFamily, 'Roboto');
      expect(paragraph.text.style?.fontSize, 22);
      expect(paragraph.text.style?.fontWeight, FontWeight.w600);
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(titleBounds.left - backBounds.right, closeTo(8.w, 0.001));
      expect(titleBounds.center.dy, closeTo(backBounds.center.dy, 0.001));
      expect(toolbarBounds.top, 24);
      expect(toolbarBounds.height, greaterThanOrEqualTo(56));
      expect(backBounds.size, const Size.square(48));
      expect(backIcon.size, 24);
      expect(tester.getRect(divider).top, closeTo(toolbarBounds.bottom, 0.001));
      expect(tester.getRect(divider).width, closeTo(width, 0.001));
      expect(tester.takeException(), isNull);
    });
  }

  for (final (width, height, scale) in [
    (320.0, 480.0, 1.0),
    (390.0, 844.0, 1.0),
    (320.0, 480.0, 2.0),
    (390.0, 844.0, 2.0),
  ]) {
    testWidgets('Viewer fallback at $width×$height dp and $scale text', (
      tester,
    ) async {
      setViewport(tester, Size(width, height), scale: scale);
      tester.view.padding = const FakeViewPadding(top: 26, bottom: 20);
      addTearDown(tester.view.resetPadding);
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
      await tester.pumpAndSettle();

      final reel = demoProfileReels.first;
      final tile = find.byKey(ValueKey(reel.id));
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();

      // Widget tests return HTTP 400 for network images by default.
      expect(find.text('Poster unavailable'), findsOneWidget);
      final back = find.byTooltip('Back');
      expect(back, findsOneWidget);
      expect(tester.getRect(back).top, greaterThanOrEqualTo(26));
      expect(tester.getSize(back).height, greaterThanOrEqualTo(48));
      final edits = tester.getRect(find.text('Get inspired on Edits'));
      final viewLabel = '${formatReelViews(reel.viewCount)} views';
      final views = tester.getRect(find.text(viewLabel));
      final boost = tester.getRect(find.text('Boost'));
      expect(edits.right, lessThan(views.left));
      expect(views.right, lessThan(boost.left));
      final footer = find
          .ancestor(
            of: find.text('Get inspired on Edits'),
            matching: find.byType(Scrollable),
          )
          .first;
      expect(tester.getRect(footer).bottom, lessThanOrEqualTo(height - 20));
      if (scale == 2 && width == 320) {
        final position = tester.state<ScrollableState>(footer).position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
      }
      for (final label in ['Get inspired on Edits', viewLabel, 'Boost']) {
        expect(
          tester.getRect(find.text(label)).bottom,
          lessThanOrEqualTo(height - 20),
        );
      }
      expect(find.text('9,152'), findsOneWidget);
      expect(
        tester.getRect(find.text('9,152')).top,
        greaterThanOrEqualTo(tester.getRect(back).bottom),
      );
      expect(find.text('26'), findsOneWidget);
      expect(find.text('64'), findsOneWidget);
      expect(find.text('2,388'), findsOneWidget);
      expect(find.text('366'), findsOneWidget);
      if (width == 390 && scale == 1) {
        Rect glyph(String semanticsLabel) => tester.getRect(
          find.descendant(
            of: find.byWidgetPredicate(
              (widget) =>
                  widget is Semantics &&
                  widget.properties.label == semanticsLabel,
            ),
            matching: find.byType(Image),
          ),
        );

        final heart = glyph('Likes, 9,152');
        final comment = glyph('Comments, 26');
        expect(heart.width, closeTo(28, 0.001));
        expect(comment.width, closeTo(25, 0.001));
        expect(comment.center.dx, closeTo(heart.center.dx, 0.001));
        expect(comment.center.dy - heart.center.dy, inInclusiveRange(70, 74));
        for (final label in ['9,152', '2,388']) {
          final count = tester.widget<Text>(find.text(label));
          expect(count.style?.fontFamily, 'Roboto');
          expect(count.style?.fontSize, 13);
          expect(count.style?.fontWeight, FontWeight.w500);
        }
      }
      expect(tester.takeException(), isNull);

      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.byType(ReelViewerScreen), findsNothing);
    });
  }
  for (final size in [
    const Size(320, 720),
    const Size(390, 844),
    const Size(430, 932),
    const Size(800, 1024),
    const Size(720, 300),
    const Size(320, 220),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'Insights tabs at ${size.width} × ${size.height}, ${scale}x text',
        (tester) async {
          setViewport(tester, size, scale: scale);
          await openInsights(tester);

          final tabs = find.byType(TabBar);
          final pages = find.byType(TabBarView);
          final nested = tester.state<NestedScrollViewState>(
            find.byType(NestedScrollView),
          );
          final start = nested.outerController.position.pixels;
          await tester.drag(
            find.byType(NestedScrollView),
            const Offset(0, -80),
          );
          await tester.pumpAndSettle();
          expect(nested.outerController.position.pixels, greaterThan(start));
          nested.outerController.jumpTo(
            nested.outerController.position.maxScrollExtent,
          );
          await tester.pumpAndSettle();
          final controller = DefaultTabController.of(tester.element(tabs));
          expect(
            DefaultTabController.of(tester.element(pages)),
            same(controller),
          );
          expect(
            tester.widget<TabBar>(tabs).indicatorSize,
            TabBarIndicatorSize.label,
          );
          expect(
            tester.getSize(pages).height,
            inExclusiveRange(0, size.height),
          );

          final equalWidth = !tester.widget<TabBar>(tabs).isScrollable;
          const labels = ['Overview', 'Engagement', 'Audience'];
          final positions = <double>[];
          void expectSelected(int index) {
            expect(controller.index, index);
            expect(controller.animation!.value, closeTo(index, 0.001));
            expect(
              find.text(switch (index) {
                0 => 'Summary',
                1 => 'Actions after viewing',
                2 => 'Who viewed your reel',
                _ =>
                  'No additional ${labels[index].toLowerCase()} data for this reel.',
              }),
              findsOneWidget,
            );
          }

          expectSelected(0);
          for (final index in [1, 2, 0]) {
            final label = find.text(labels[index]);
            await tester.ensureVisible(label);
            await tester.pumpAndSettle();
            final bounds = tester.getRect(label);
            final bar = tester.getRect(tabs);
            expect(bounds.left, greaterThanOrEqualTo(bar.left - 0.01));
            expect(bounds.right, lessThanOrEqualTo(bar.right + 0.01));
            expect(
              tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
              isFalse,
            );
            positions.add(bounds.center.dx);
            await tester.tap(label);
            await tester.pumpAndSettle();
            expectSelected(index);
          }
          if (equalWidth) {
            expect(positions[1] - positions[0], closeTo(size.width / 3, 0.01));
            expect(positions[0] - positions[2], closeTo(size.width / 3, 0.01));
          }
          if (size.width == 320 && scale == 2) {
            expect(equalWidth, isFalse);
          }
          if (size.width == 800 && scale == 1) {
            expect(equalWidth, isTrue);
          }

          for (final (distance, selected) in [
            (-size.width * 0.7, 1),
            (size.width * 0.7, 0),
          ]) {
            final bounds = tester.getRect(pages);
            // Horizontal drags inside the plot scrub the line.
            await tester.dragFrom(
              Offset(
                distance < 0 ? bounds.right - 8 : bounds.left + 8,
                bounds.center.dy,
              ),
              Offset(distance, 0),
            );
            await tester.pumpAndSettle();
            expectSelected(selected);
            expect(find.text(labels[selected]).hitTestable(), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final width in [320.0, 390.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('Engagement section at ${width}dp and ${scale}x text', (
        tester,
      ) async {
        setViewport(tester, Size(width, 844), scale: scale);
        await showEngagementTab(
          tester,
          reel: const Reel(
            id: 'engagement-layout',
            videoUrl: 'https://example.com/reel.mp4',
            thumbnailUrl: 'https://example.com/reel.png',
            viewCount: 10000,
            insights: ReelInsights(follows: 0),
            metrics: ReelMetrics(
              likes: 11994,
              comments: 41,
              reposts: 23,
              shares: 2679,
              saves: 594,
            ),
          ),
        );

        final section = find.byType(ReelEngagementSection);
        final actionsHeading = find.text('Actions after viewing');
        final interactionsHeading = find.text('Interactions');
        expect(tester.getTopLeft(actionsHeading).dx, 16);
        expect(tester.getTopLeft(interactionsHeading).dx, 16);
        expect(
          tester.getTopLeft(interactionsHeading).dy,
          greaterThan(tester.getTopLeft(actionsHeading).dy),
        );

        final infoIcons = find.descendant(
          of: section,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is AssetImage &&
                (widget.image as AssetImage).assetName == 'assets/images/reels_screen/White Information Icon Circle.png',
          ),
        );
        expect(infoIcons, findsNWidgets(3));
        for (final icon in tester.widgetList<Image>(infoIcons)) {
          expect(icon.color, const Color(0xFF171717));
          expect(icon.colorBlendMode, BlendMode.srcIn);
        }

        const rows = [
          ('Follows', '0'),
          ('Likes', '11,994'),
          ('Comments', '41'),
          ('Reposts', '23'),
          ('Shares', '2,679'),
          ('Saves', '594'),
        ];
        var previousTop = -double.infinity;
        for (final (label, value) in rows) {
          final row = find.byKey(ValueKey('engagement-row-$label'));
          final valueText = find.descendant(
            of: row,
            matching: find.text(value),
          );
          expect(
            find.descendant(of: row, matching: find.text(label)),
            findsOneWidget,
          );
          expect(valueText, findsOneWidget);
          expect(tester.getTopLeft(row).dy, greaterThan(previousTop));
          expect(tester.getRect(valueText).right, closeTo(width - 16, 0.01));
          previousTop = tester.getTopLeft(row).dy;
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Engagement rows update with the selected reel', (tester) async {
    setViewport(tester, const Size(390, 844));
    await showEngagementTab(tester, reel: demoProfileReels.first);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('engagement-row-Likes')),
        matching: find.text('9,152'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('engagement-row-Follows')),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());

    await showEngagementTab(tester, reel: demoProfileReels[1]);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('engagement-row-Likes')),
        matching: find.text('10,482'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('engagement-row-Follows')),
        matching: find.text('12'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (320.0, 2.0),
    (390.0, 2.0),
  ]) {
    for (final mode in ReelInsightsEntryMode.values) {
      testWidgets(
        'Like timing section at ${width}dp, ${scale}x text, ${mode.name} entry',
        (tester) async {
          setViewport(tester, Size(width, 844), scale: scale);
          final reel = demoProfileReels[1];
          await showEngagementTab(tester, reel: reel, entryMode: mode);

          final heading = find.text('When people liked your reel');
          await tester.ensureVisible(heading);
          final section = find.byType(ReelLikeTimingSection);
          expect(section, findsOneWidget);
          expect(tester.getTopLeft(heading).dx, 16);
          final info = find.descendant(
            of: section,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Image &&
                  widget.image is AssetImage &&
                  (widget.image as AssetImage).assetName == 'assets/images/reels_screen/White Information Icon Circle.png',
            ),
          );
          expect(info, findsOneWidget);
          expect(tester.widget<Image>(info).color, const Color(0xFF171717));
          expect(tester.widget<Image>(info).colorBlendMode, BlendMode.srcIn);

          final preview = find.byKey(
            const ValueKey('reel-like-timing-preview'),
          );
          final previewImage = tester.widget<Image>(
            find.byKey(ValueKey('reel-like-timing-preview-image-${reel.id}')),
          );
          expect((previewImage.image as NetworkImage).url, reel.thumbnailUrl);
          expect(previewImage.fit, BoxFit.cover);
          expect(
            tester.getSize(preview).height,
            closeTo(tester.getSize(preview).width * 9 / 16, 0.01),
          );

          final chart = find.byType(ReelLikeTimingChart);
          final chartWidget = tester.widget<ReelLikeTimingChart>(chart);
          expect(
            ReelLikeTimingChart.accentColor,
            AppTypography.reelChartAccentColor,
          );
          expect(ReelLikeTimingChart.gridlineColor, const Color(0xFFE8EBEF));
          expect(chartWidget.durationSeconds, reel.durationSeconds);
          expect(
            chartWidget.points,
            same(reel.insights.likeTimingSeries!.points),
          );
          expect(find.text('Sample metrics'), findsNothing);
          final plot = find.byKey(const ValueKey('reel-like-timing-plot'));
          await revealOverviewChild(tester, plot);
          await tester.tap(plot);
          await tester.pumpAndSettle();
          final tooltip = find.byKey(
            const ValueKey('reel-like-timing-tooltip'),
          );
          expect(tooltip, findsOneWidget);
          expect(find.text('39%'), findsOneWidget);
          expect(find.text('0:13'), findsOneWidget);
          final tooltipBounds = tester.getRect(tooltip);
          final chartBounds = tester.getRect(
            find.byKey(const ValueKey('reel-like-timing-chart')),
          );
          expect(tooltipBounds.left, greaterThanOrEqualTo(chartBounds.left));
          expect(tooltipBounds.right, lessThanOrEqualTo(chartBounds.right));
          expect(tooltipBounds.top, greaterThanOrEqualTo(chartBounds.top));
          expect(tooltipBounds.bottom, lessThanOrEqualTo(chartBounds.bottom));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('Dashboard reel switch refreshes like chart and clears tooltip', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));
    await showEngagementTab(
      tester,
      reel: demoProfileReels.first,
      entryMode: ReelInsightsEntryMode.dashboard,
    );
    final plot = find.byKey(const ValueKey('reel-like-timing-plot'));
    await revealOverviewChild(tester, plot);
    final bounds = tester.getRect(plot);
    await tester.tapAt(Offset(bounds.center.dx, bounds.center.dy));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('reel-like-timing-tooltip')),
      findsOneWidget,
    );

    final outer = tester
        .state<NestedScrollViewState>(find.byType(NestedScrollView))
        .outerController;
    outer.jumpTo(0);
    await tester.pumpAndSettle();
    final nextReel = demoProfileReels[1];
    final nextThumbnail = find.byKey(
      ValueKey('insights-reel-select-${nextReel.id}'),
    );
    await tester.ensureVisible(nextThumbnail);
    await tester.tap(nextThumbnail);
    await tester.pumpAndSettle();

    expect(
      DefaultTabController.of(tester.element(find.byType(TabBar))).index,
      1,
    );
    expect(
      tester
          .widget<ReelLikeTimingChart>(find.byType(ReelLikeTimingChart))
          .points,
      same(nextReel.insights.likeTimingSeries!.points),
    );
    expect(
      find.byKey(const ValueKey('reel-like-timing-tooltip')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Like timing shows an empty state when data is missing', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));
    const reel = Reel(
      id: 'without-like-timing',
      videoUrl: 'https://example.com/reel.mp4',
      thumbnailUrl: 'https://example.com/reel.png',
      viewCount: 123,
      durationSeconds: 18,
    );
    await showEngagementTab(tester, reel: reel);
    final heading = find.text('When people liked your reel');
    await tester.ensureVisible(heading);
    expect(
      find.text('Like timing data is not available for this reel.'),
      findsOneWidget,
    );
    expect(find.byType(ReelLikeTimingChart), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Like timing preview opens its reel in the viewer', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));
    final reel = demoProfileReels[1];
    await showEngagementTab(
      tester,
      reel: reel,
      entryMode: ReelInsightsEntryMode.dashboard,
    );
    final preview = find.byKey(const ValueKey('reel-like-timing-preview'));
    await revealOverviewChild(tester, preview);
    await tester.tap(preview);
    await tester.pumpAndSettle();

    expect(
      tester.widget<ReelViewerScreen>(find.byType(ReelViewerScreen)).reel,
      same(reel),
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      DefaultTabController.of(tester.element(find.byType(TabBar))).index,
      1,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Insights preserves inner scroll when changing tabs and width', (
    tester,
  ) async {
    setViewport(tester, const Size(320, 150), scale: 2);
    await openInsights(tester);
    final nested = tester.state<NestedScrollViewState>(
      find.byType(NestedScrollView),
    );
    nested.outerController.jumpTo(
      nested.outerController.position.maxScrollExtent,
    );
    await tester.pumpAndSettle();
    final tabs = find.byType(TabBar);
    final pages = find.byType(TabBarView);
    final controller = DefaultTabController.of(tester.element(tabs));

    ScrollPosition pagePosition() => tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          ),
        )
        .position;

    Future<void> select(String name) async {
      final label = find.text(name);
      await tester.ensureVisible(label);
      await tester.pumpAndSettle();
      await tester.tap(label);
      await tester.pumpAndSettle();
    }

    await tester.drag(pages, const Offset(0, -35));
    await tester.pumpAndSettle();
    final overviewOffset = pagePosition().pixels;
    expect(overviewOffset, greaterThan(0));

    await select('Engagement');
    expect(pagePosition().pixels, 0);
    pagePosition().jumpTo(8);
    await tester.pumpAndSettle();
    await select('Overview');
    expect(pagePosition().pixels, closeTo(overviewOffset, 0.01));
    await select('Engagement');
    expect(pagePosition().pixels, closeTo(8, 0.01));

    tester.view.physicalSize = const Size(430, 150);
    await tester.pumpAndSettle();
    expect(DefaultTabController.of(tester.element(tabs)), same(controller));
    expect(controller.index, 1);
    expect(pagePosition().pixels, closeTo(8, 0.01));
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 390.0, 800.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('Summary at ${width}dp and ${scale}x text', (tester) async {
        setViewport(tester, Size(width, 900), scale: scale);
        await openInsights(tester);
        final outer = tester
            .state<NestedScrollViewState>(find.byType(NestedScrollView))
            .outerController;
        outer.jumpTo(outer.position.maxScrollExtent);
        await tester.pumpAndSettle();

        const assetPath =
            'assets/images/reels_screen/White Information Icon Circle.png';
        final info = find.descendant(
          of: find.byType(ReelInsightsSummary),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is AssetImage &&
                (widget.image as AssetImage).assetName == assetPath,
          ),
        );
        final heading = tester.getRect(find.text('Summary'));
        final icon = tester.getRect(info);
        expect(icon.center.dy, closeTo(heading.center.dy, 0.01));
        expect(icon.center.dx - 9 - heading.right, closeTo(8, 0.01));
        expect(tester.widget<Image>(info).colorBlendMode, BlendMode.srcIn);

        final cards = [
          for (final (label, value) in [
            ('Views', '805,721'),
            ('Viewers', '90,115'),
            ('Average watch time', '17s'),
            ('Follows', '0'),
          ])
            summaryCardBounds(tester, label, value),
        ];
        final (first, second, third, fourth) = (
          cards[0],
          cards[1],
          cards[2],
          cards[3],
        );
        expect(first.left, 16);
        expect(heading.left, first.left);
        if (width == 800 || (width == 390 && scale == 1)) {
          expect(second.left - first.right, closeTo(12, 0.01));
          expect(second.size, first.size);
          expect(fourth.size, third.size);
          expect(third.top - first.bottom, closeTo(12, 0.01));
          expect(fourth.top, third.top);
        } else if (scale == 2) {
          expect(second.left, first.left);
          expect(second.top - first.bottom, closeTo(12, 0.01));
          expect(fourth.top - third.bottom, closeTo(12, 0.01));
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Summary distinguishes missing metrics from zero', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));
    await openInsights(
      tester,
      reel: const Reel(
        id: 'no-analytics',
        videoUrl: 'https://example.com/reel.mp4',
        thumbnailUrl: 'https://example.com/reel.png',
        viewCount: 0,
        insights: ReelInsights(averageWatchTimeSeconds: 0),
      ),
    );
    summaryCardBounds(tester, 'Views', '0');
    summaryCardBounds(tester, 'Viewers', '—');
    summaryCardBounds(tester, 'Average watch time', '0s');
    summaryCardBounds(tester, 'Follows', '—');
    expect(find.text('Sample metrics'), findsNothing);
  });

  for (final size in [
    const Size(320, 720),
    const Size(390, 844),
    const Size(800, 1024),
    const Size(720, 300),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'Audience filters at ${size.width}×${size.height}dp and ${scale}x text',
        (tester) async {
          setViewport(tester, size, scale: scale);
          await openInsights(tester);
          final nested = tester.state<NestedScrollViewState>(
            find.byType(NestedScrollView),
          );
          nested.outerController.jumpTo(
            nested.outerController.position.maxScrollExtent,
          );
          await tester.pumpAndSettle();
          final heading = find.text('Views over time');
          await revealOverviewChild(tester, heading);

          final section = find.byType(ReelViewsOverTime);
          final icon = find.descendant(
            of: section,
            matching: find.byType(Image),
          );
          expect(tester.getTopLeft(heading).dx, 16);
          expect(
            tester.getCenter(icon).dy,
            closeTo(tester.getCenter(heading).dy, 0.01),
          );
          expect(tester.widget<Image>(icon).colorBlendMode, BlendMode.srcIn);
          expect(
            tester.widget<ReelViewsOverTime>(section).filter,
            ReelAudienceFilter.all,
          );

          Finder chip(ReelAudienceFilter option) => find.ancestor(
            of: find.text(option.label),
            matching: find.byType(ChoiceChip),
          );

          for (final option in [
            ReelAudienceFilter.followers,
            ReelAudienceFilter.nonFollowers,
            ReelAudienceFilter.all,
          ]) {
            final target = chip(option);
            await revealOverviewChild(tester, target);
            final bounds = tester.getRect(target);
            expect(bounds.width, greaterThanOrEqualTo(48));
            expect(bounds.height, greaterThanOrEqualTo(48));
            expect(bounds.left, greaterThanOrEqualTo(16));
            expect(bounds.right, lessThanOrEqualTo(size.width - 16));
            final label = tester.renderObject<RenderParagraph>(
              find.text(option.label),
            );
            expect(label.didExceedMaxLines, isFalse);
            await tester.tap(target);
            await tester.pumpAndSettle();
            expect(tester.widget<ReelViewsOverTime>(section).filter, option);
            for (final candidate in ReelAudienceFilter.values) {
              expect(
                tester.widget<ChoiceChip>(chip(candidate)).selected,
                candidate == option,
              );
            }
            expect(
              tester.getSemantics(target).flagsCollection.isSelected,
              Tristate.isTrue,
            );
          }
          if (size.width == 320 && scale == 2) {
            expect(
              tester.getTopLeft(chip(ReelAudienceFilter.nonFollowers)).dy,
              greaterThan(tester.getTopLeft(chip(ReelAudienceFilter.all)).dy),
            );
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'Audience filter survives a tab switch and defaults for another reel',
    (tester) async {
      setViewport(tester, const Size(390, 844));
      await openInsights(tester);
      final nested = tester.state<NestedScrollViewState>(
        find.byType(NestedScrollView),
      );
      nested.outerController.jumpTo(
        nested.outerController.position.maxScrollExtent,
      );
      await tester.pumpAndSettle();
      final followers = find.text('Followers');
      await tester.ensureVisible(followers);
      await tester.tap(followers);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Engagement'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Overview'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<ReelViewsOverTime>(find.byType(ReelViewsOverTime)).filter,
        ReelAudienceFilter.followers,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await openInsights(tester, reel: demoProfileReels[1]);
      final section = find.byType(ReelViewsOverTime);
      expect(
        tester.widget<ReelViewsOverTime>(section).filter,
        ReelAudienceFilter.all,
      );
    },
  );

  for (final width in [320.0, 390.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('Audience breakdown at ${width}dp and ${scale}x text', (
        tester,
      ) async {
        setViewport(tester, Size(width, 844), scale: scale);
        await showAudienceTab(tester);

        final section = find.byType(ReelAudienceSection);
        final heading = find.text('Who viewed your reel');
        expect(tester.getTopLeft(heading).dx, 16);
        expect(find.text('Sample metrics'), findsNothing);
        expect(find.text('58.0%'), findsOneWidget);
        expect(find.text('42.0%'), findsOneWidget);
        expect(
          find.text(
            'Audience demographics, such as top locations, age ranges and '
            'gender, are not available because fewer than 100 accounts '
            'interacted with your content during the selected time period.',
          ),
          findsOneWidget,
        );

        final infoIcons = find.descendant(
          of: section,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is AssetImage &&
                (widget.image as AssetImage).assetName == 'assets/images/reels_screen/White Information Icon Circle.png',
          ),
        );
        expect(infoIcons, findsNWidgets(2));
        for (final icon in tester.widgetList<Image>(infoIcons)) {
          expect(icon.color, const Color(0xFF171717));
          expect(icon.colorBlendMode, BlendMode.srcIn);
        }

        final followersTrack = find.byKey(
          const ValueKey('audience-track-Followers'),
        );
        final nonFollowersTrack = find.byKey(
          const ValueKey('audience-track-Non-followers'),
        );
        expect(tester.getSize(followersTrack).height, 8);
        expect(tester.getSize(nonFollowersTrack).height, 8);
        expect(
          tester.getSize(followersTrack).width,
          closeTo(tester.getSize(nonFollowersTrack).width, 0.01),
        );

        FractionallySizedBox fill(Finder track) => tester.widget(
          find.descendant(
            of: track,
            matching: find.byType(FractionallySizedBox),
          ),
        );
        expect(fill(followersTrack).widthFactor, closeTo(0.58, 0.0001));
        expect(fill(nonFollowersTrack).widthFactor, closeTo(0.42, 0.0001));
        expect(
          tester
              .widget<ColoredBox>(
                find.byKey(const ValueKey('audience-fill-Followers')),
              )
              .color,
          AppTypography.reelChartAccentColor,
        );
        expect(
          tester
              .widget<ColoredBox>(
                find.byKey(const ValueKey('audience-fill-Non-followers')),
              )
              .color,
          const Color(0xFF464B92),
        );

        expect(
          tester
              .widget<Semantics>(
                find.byKey(const ValueKey('audience-row-Followers')),
              )
              .properties
              .label,
          'Followers, 58.0 percent',
        );
        expect(
          tester
              .widget<Semantics>(
                find.byKey(const ValueKey('audience-row-Non-followers')),
              )
              .properties
              .label,
          'Non-followers, 42.0 percent',
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Audience percentages stack when the available width is tight', (
    tester,
  ) async {
    setViewport(tester, const Size(120, 1800), scale: 2);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ReelAudienceSection(reel: demoProfileReels.first),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final (label, text) in [
      ('Followers', '58.0%'),
      ('Non-followers', '42.0%'),
    ]) {
      final track = find.byKey(ValueKey('audience-track-$label'));
      expect(
        tester.getTopLeft(find.text(text)).dy,
        greaterThan(tester.getBottomLeft(track).dy),
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Audience breakdown updates for each selected reel', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));
    await showAudienceTab(tester, reel: demoProfileReels.first);
    expect(find.text('58.0%'), findsOneWidget);
    expect(find.text('42.0%'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());

    await showAudienceTab(tester, reel: demoProfileReels[1]);
    expect(find.text('62.0%'), findsOneWidget);
    expect(find.text('38.0%'), findsOneWidget);
    final followers = find.byKey(const ValueKey('audience-track-Followers'));
    final fill = tester.widget<FractionallySizedBox>(
      find.descendant(
        of: followers,
        matching: find.byType(FractionallySizedBox),
      ),
    );
    expect(fill.widthFactor, closeTo(0.62, 0.0001));
    expect(
      tester
          .widget<Semantics>(
            find.byKey(const ValueKey('audience-row-Followers')),
          )
          .properties
          .label,
      'Followers, 62.0 percent',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Audience breakdown distinguishes zero and unavailable data', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));
    await showAudienceTab(tester, reel: demoProfileReels[2]);
    expect(find.text('0.0%'), findsOneWidget);
    expect(find.text('100.0%'), findsOneWidget);
    final zeroTrack = find.byKey(const ValueKey('audience-track-Followers'));
    final fullTrack = find.byKey(
      const ValueKey('audience-track-Non-followers'),
    );
    FractionallySizedBox fill(Finder track) => tester.widget(
      find.descendant(of: track, matching: find.byType(FractionallySizedBox)),
    );
    expect(fill(zeroTrack).widthFactor, 0);
    expect(fill(fullTrack).widthFactor, 1);
    await tester.pumpWidget(const SizedBox.shrink());

    await showAudienceTab(
      tester,
      reel: const Reel(
        id: 'missing-audience-breakdown',
        videoUrl: 'https://example.com/reel.mp4',
        thumbnailUrl: 'https://example.com/reel.png',
        viewCount: 0,
      ),
    );
    expect(find.text('No audience breakdown available'), findsOneWidget);
    expect(
      find.text('Audience details are unavailable for this period'),
      findsOneWidget,
    );
    expect(find.text('0.0%'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());

    await showAudienceTab(
      tester,
      reel: const Reel(
        id: 'zero-audience-denominator',
        videoUrl: 'https://example.com/reel.mp4',
        thumbnailUrl: 'https://example.com/reel.png',
        viewCount: 0,
        insights: ReelInsights(
          audienceBreakdown: ReelAudienceBreakdown(
            followers: 0,
            nonFollowers: 0,
            total: 0,
          ),
        ),
      ),
    );
    expect(find.text('No audience breakdown available'), findsOneWidget);
    expect(find.text('0.0%'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());

    await showAudienceTab(
      tester,
      reel: const Reel(
        id: 'incomplete-audience-breakdown',
        videoUrl: 'https://example.com/reel.mp4',
        thumbnailUrl: 'https://example.com/reel.png',
        viewCount: 0,
        insights: ReelInsights(
          audienceBreakdown: ReelAudienceBreakdown(
            followers: 58,
            nonFollowers: 42,
            total: 101,
          ),
        ),
      ),
    );
    expect(find.text('No audience breakdown available'), findsOneWidget);
    expect(find.text('58.4%'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Audience details render available demographics', (tester) async {
    setViewport(tester, const Size(390, 844));
    await showAudienceTab(
      tester,
      reel: const Reel(
        id: 'available-audience-details',
        videoUrl: 'https://example.com/reel.mp4',
        thumbnailUrl: 'https://example.com/reel.png',
        viewCount: 100,
        insights: ReelInsights(
          audienceBreakdown: ReelAudienceBreakdown(
            followers: 58,
            nonFollowers: 42,
            total: 100,
          ),
          audienceDetailsState: ReelAudienceDetailsState.available,
          audienceDemographics: {
            ReelAudienceCategory.country: [
              ReelAudienceDemographic(label: 'United States', percentage: 44.1),
            ],
            ReelAudienceCategory.age: [
              ReelAudienceDemographic(label: '25-34', percentage: 54.2),
            ],
          },
        ),
      ),
    );
    expect(find.text('Country'), findsOneWidget);
    expect(find.text('United States'), findsOneWidget);
    expect(find.text('44.1%'), findsOneWidget);
    expect(find.text('Age'), findsOneWidget);
    expect(find.text('Gender'), findsOneWidget);
    expect(
      find.text('Audience details are unavailable for this period'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (320.0, 2.0),
    (390.0, 2.0),
  ]) {
    for (final mode in ReelInsightsEntryMode.values) {
      testWidgets(
        'Audience category chips at ${width}dp, ${scale}x text, ${mode.name} entry',
        (tester) async {
          setViewport(tester, Size(width, 844), scale: scale);
          final reel = demoProfileReels[1];
          await showAudienceTab(tester, reel: reel, entryMode: mode);

          final section = find.byType(ReelAudienceSection);
          final countryChip = find.byKey(
            const ValueKey('audience-category-country'),
          );
          await revealOverviewChild(tester, countryChip);
          final sectionWidget = tester.widget<ReelAudienceSection>(section);
          expect(sectionWidget.selectedCategory, ReelAudienceCategory.country);
          expect(
            tester
                .widgetList<ChoiceChip>(
                  find.descendant(
                    of: section,
                    matching: find.byType(ChoiceChip),
                  ),
                )
                .map((chip) => (chip.label as Text).data),
            ['Age', 'Country', 'Gender'],
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            Colors.white,
          );

          final countries = [
            'United States',
            'India',
            'Brazil',
            'Indonesia',
            'Türkiye',
          ];
          for (var index = 0; index < countries.length - 1; index++) {
            expect(
              tester
                  .getTopLeft(
                    find.byKey(
                      ValueKey(
                        'audience-detail-country-row-${countries[index]}',
                      ),
                    ),
                  )
                  .dy,
              lessThan(
                tester
                    .getTopLeft(
                      find.byKey(
                        ValueKey(
                          'audience-detail-country-row-${countries[index + 1]}',
                        ),
                      ),
                    )
                    .dy,
              ),
            );
          }
          expect(find.text('44.1%'), findsOneWidget);
          expect(
            tester
                .widget<FractionallySizedBox>(
                  find.byKey(
                    const ValueKey('audience-detail-country-fraction-India'),
                  ),
                )
                .widthFactor,
            closeTo(0.257, 0.0001),
          );

          final ageChip = find.byKey(const ValueKey('audience-category-age'));
          await revealOverviewChild(tester, ageChip);
          await tester.tap(ageChip);
          await tester.pumpAndSettle();
          expect(
            tester.widget<ReelAudienceSection>(section).selectedCategory,
            ReelAudienceCategory.age,
          );
          expect(tester.widget<ChoiceChip>(ageChip).selected, isTrue);
          final ageLabels = ['13-17', '18-24', '25-34', '35-44', '45-54'];
          for (var index = 0; index < ageLabels.length - 1; index++) {
            expect(
              tester
                  .getTopLeft(
                    find.byKey(
                      ValueKey('audience-detail-age-row-${ageLabels[index]}'),
                    ),
                  )
                  .dy,
              lessThan(
                tester
                    .getTopLeft(
                      find.byKey(
                        ValueKey(
                          'audience-detail-age-row-${ageLabels[index + 1]}',
                        ),
                      ),
                    )
                    .dy,
              ),
            );
          }
          expect(
            tester
                .widget<FractionallySizedBox>(
                  find.byKey(
                    const ValueKey('audience-detail-age-fraction-25-34'),
                  ),
                )
                .widthFactor,
            closeTo(0.402, 0.0001),
          );

          final genderChip = find.byKey(
            const ValueKey('audience-category-gender'),
          );
          await revealOverviewChild(tester, genderChip);
          await tester.tap(genderChip);
          await tester.pumpAndSettle();
          expect(
            tester.widget<ReelAudienceSection>(section).selectedCategory,
            ReelAudienceCategory.gender,
          );
          expect(find.text('Women'), findsOneWidget);
          expect(find.text('61.2%'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('Audience selection persists when Dashboard reel changes', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));
    await showAudienceTab(
      tester,
      reel: demoProfileReels[1],
      entryMode: ReelInsightsEntryMode.dashboard,
    );
    final genderChip = find.byKey(const ValueKey('audience-category-gender'));
    await revealOverviewChild(tester, genderChip);
    await tester.tap(genderChip);
    await tester.pumpAndSettle();
    expect(find.text('Women'), findsOneWidget);

    final outer = tester
        .state<NestedScrollViewState>(find.byType(NestedScrollView))
        .outerController;
    outer.jumpTo(0);
    await tester.pumpAndSettle();
    final nextReel = demoProfileReels[2];
    final nextThumbnail = find.byKey(
      ValueKey('insights-reel-select-${nextReel.id}'),
    );
    await tester.ensureVisible(nextThumbnail);
    await tester.tap(nextThumbnail);
    await tester.pumpAndSettle();

    final section = find.byType(ReelAudienceSection);
    expect(
      tester.widget<ReelAudienceSection>(section).selectedCategory,
      ReelAudienceCategory.gender,
    );
    expect(tester.widget<ChoiceChip>(genderChip).selected, isTrue);
    expect(find.text('Men'), findsOneWidget);
    expect(find.text('61.2%'), findsNothing);
    expect(find.text('52.3%'), findsOneWidget);
    expect(find.text('0.0%'), findsOneWidget);
    expect(find.text('100.0%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Null Audience details state falls back to unavailable', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));
    await showAudienceTab(
      tester,
      reel: const Reel(
        id: 'null-audience-details-state',
        videoUrl: 'https://example.com/reel.mp4',
        thumbnailUrl: 'https://example.com/reel.png',
        viewCount: 0,
        insights: ReelInsights(audienceDetailsState: null),
      ),
    );
    expect(
      find.text('Audience details are unavailable for this period'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test(
    'Views history sorts and accumulates daily data before deriving totals',
    () {
      final first = DateTime.utc(2026, 11, 25);
      final second = DateTime.utc(2026, 11, 26);
      final third = DateTime.utc(2026, 11, 27);
      final followers = ReelViewSeries(
        [
          ReelViewPoint(second, 3),
          ReelViewPoint(first, 0),
          ReelViewPoint(second, 4),
        ],
        dailyIncrements: true,
        isComplete: true,
      );
      final nonFollowers = ReelViewSeries([
        ReelViewPoint(second, 12),
        ReelViewPoint(first, 1),
      ], isComplete: true);
      final history = ReelViewHistory(
        followers: followers,
        nonFollowers: nonFollowers,
      );
      expect(history.start, first);
      expect(history.end, second);
      expect(history.followers.map((point) => point.views), [0, 7]);
      expect(history.nonFollowers.map((point) => point.views), [1, 12]);
      expect(history.all.map((point) => point.views), [1, 19]);
      final incomplete = ReelViewSeries(nonFollowers.points);
      expect(
        ReelViewHistory(followers: followers, nonFollowers: incomplete).all,
        isEmpty,
      );
      final differentDate = ReelViewSeries([
        ReelViewPoint(first, 1),
        ReelViewPoint(third, 12),
      ], isComplete: true);
      expect(
        ReelViewHistory(followers: followers, nonFollowers: differentDate).all,
        isEmpty,
      );
      final explicit = ReelViewHistory(
        all: ReelViewSeries([ReelViewPoint(first, 0)]),
        followers: followers,
        nonFollowers: nonFollowers,
      );
      expect(explicit.all.single.views, 0);
      expect(explicit.end, second);
    },
  );

  for (final width in [320.0, 390.0, 800.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('Views chart at ${width}dp and ${scale}x text', (
        tester,
      ) async {
        setViewport(tester, Size(width, 900), scale: scale);
        await openInsights(tester);
        expect(find.text('Demo analytics'), findsOneWidget);
        await showOverviewContent(tester);

        final chart = find.byType(ReelViewsChart);
        final plot = find.byKey(const ValueKey('reel-views-plot'));
        final range = tester.widget<ReelViewsChart>(chart);
        final chartSection = find.byType(ReelViewsOverTime);
        final sampleLabel = find.descendant(
          of: chartSection,
          matching: find.text('Sample metrics'),
        );
        expect(sampleLabel, findsNothing);

        Future<void> checkTooltip(
          String value,
          String date, {
          required bool atEnd,
        }) async {
          await revealOverviewChild(tester, plot);
          final bounds = tester.getRect(plot);
          await tester.tapAt(
            Offset(
              atEnd ? bounds.right - 2 : bounds.left + 2,
              bounds.center.dy,
            ),
          );
          await tester.pumpAndSettle();
          final tooltip = tester.getRect(
            find.descendant(of: chart, matching: find.text(value)),
          );
          expect(
            find.descendant(of: chart, matching: find.text(date)),
            findsOneWidget,
          );
          final chartBounds = tester.getRect(chart);
          expect(tooltip.left, greaterThanOrEqualTo(chartBounds.left));
          expect(tooltip.right, lessThanOrEqualTo(chartBounds.right));
          expect(tooltip.bottom, lessThanOrEqualTo(chartBounds.bottom));
        }

        await checkTooltip('0', 'Nov 25', atEnd: false);
        await checkTooltip('805,721', 'Dec 5', atEnd: true);

        final bounds = tester.getRect(plot);
        await tester.dragFrom(
          Offset(bounds.right - 3, bounds.center.dy),
          Offset(6 - bounds.width, 0),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('reel-views-tooltip')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: chart, matching: find.text('0')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: chart, matching: find.text('Nov 25')),
          findsOneWidget,
        );
        expect(DefaultTabController.of(tester.element(plot)).index, 0);

        for (final (chip, count) in [
          ('Followers', '91,421'),
          ('Non-followers', '714,300'),
          ('All', '805,721'),
        ]) {
          final filter = find.text(chip);
          await revealOverviewChild(tester, filter);
          await tester.tap(filter);
          await tester.pumpAndSettle();
          expect(
            find.descendant(
              of: chart,
              matching: find.byKey(const ValueKey('reel-views-tooltip')),
            ),
            findsNothing,
          );
          final selected = tester.widget<ReelViewsChart>(chart);
          expect(selected.start, range.start);
          expect(selected.end, range.end);
          await checkTooltip(count, 'Dec 5', atEnd: true);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Views chart updates for another reel and its missing filter', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));
    await openInsights(tester, reel: demoProfileReels[1]);
    await showOverviewContent(tester);
    final chart = find.byType(ReelViewsChart);
    expect(tester.widget<ReelViewsChart>(chart).points.last.views, 937218);
    await tester.pumpWidget(const SizedBox.shrink());

    await openInsights(tester, reel: demoProfileReels[2]);
    await showOverviewContent(tester);
    expect(tester.widget<ReelViewsChart>(chart).points.last.views, 1100000);
    final filter = find.text('Followers');
    await tester.ensureVisible(filter);
    await tester.tap(filter);
    await tester.pumpAndSettle();
    expect(chart, findsNothing);
    expect(find.text('No views data for this filter.'), findsOneWidget);
  });

  for (final width in [320.0, 390.0, 800.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('View impacts at ${width}dp and ${scale}x text', (
        tester,
      ) async {
        setViewport(tester, Size(width, 900), scale: scale);
        await openInsights(tester);
        await showOverviewContent(tester);
        await revealOverviewChild(tester, find.text('What impacts your views'));

        const names = [
          'Skip rate',
          'Share rate',
          'Like rate',
          'Save rate',
          'Repost rate',
          'Comment rate',
        ];
        const rates = ['0.0%', '2.0%', '4.5%', '0.4%', '0.0%', '0.0%'];
        final section = find.byType(ReelViewImpacts);
        expect(find.text('What impacts your views'), findsOneWidget);
        expect(
          find.text('Rates are listed in order of importance to reach.'),
          findsOneWidget,
        );
        expect(
          find.descendant(of: section, matching: find.text('Sample metrics')),
          findsNothing,
        );
        expect(tester.getTopLeft(find.text('What impacts your views')).dx, 16);
        expect(tester.getRect(section).right, closeTo(width - 16, 0.01));

        var previousTop = -double.infinity;
        final valueRects = <Rect>[];
        for (var index = 0; index < names.length; index++) {
          final row = find.byKey(ValueKey('impact-row-${names[index]}'));
          final badge = tester.getRect(
            find.descendant(of: row, matching: find.byType(DecoratedBox)),
          );
          final rowBounds = tester.getRect(row);
          expect(badge.width, closeTo(48.r, 0.01));
          expect(badge.height, closeTo(48.r, 0.01));
          expect(rowBounds.top, greaterThan(previousTop));
          previousTop = rowBounds.top;
          final rate = find.descendant(
            of: row,
            matching: find.text(rates[index]),
          );
          expect(rate, findsOneWidget);
          valueRects.add(tester.getRect(rate));
          final style = tester.renderObject<RenderParagraph>(rate).text.style!;
          expect(style.fontFamily, 'Roboto');
          expect(style.fontWeight, FontWeight.w600);
          expect(style.fontSize, 17);
        }
        for (final rect in valueRects) {
          expect(rect.right, closeTo(valueRects.first.right, 0.01));
        }

        const clockPath =
            'assets/images/reels_screen/Minimalist Black Dotted Clock Icon.png';
        final clock = find.descendant(
          of: find.byKey(const ValueKey('impact-row-Skip rate')),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is AssetImage &&
                (widget.image as AssetImage).assetName == clockPath,
          ),
        );
        expect(clock, findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('View impact rates update with the selected reel', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));
    await openInsights(tester);
    await showImpactContent(tester);
    expect(find.text('2.0%'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());

    await openInsights(tester, reel: demoProfileReels[1]);
    await showImpactContent(tester);
    expect(find.text('2.8%'), findsOneWidget);
    expect(find.text('2.0%'), findsNothing);
  });

  testWidgets('View impacts distinguish recorded zero from unavailable data', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));
    await openInsights(
      tester,
      reel: const Reel(
        id: 'impact-data-gaps',
        videoUrl: 'https://example.com/reel.mp4',
        thumbnailUrl: 'https://example.com/reel.png',
        viewCount: 0,
        insights: ReelInsights(
          skipRate: ReelViewImpact(rate: 0),
          shareRate: ReelViewImpact(),
          likeRate: ReelViewImpact(
            rate: 1.25,
            comparison: ReelImpactComparison.lower,
          ),
        ),
      ),
    );
    await showImpactContent(tester);

    final skipRow = find.byKey(const ValueKey('impact-row-Skip rate'));
    final shareRow = find.byKey(const ValueKey('impact-row-Share rate'));
    final likeRow = find.byKey(const ValueKey('impact-row-Like rate'));
    expect(
      find.descendant(of: skipRow, matching: find.text('0.0%')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: shareRow, matching: find.text('—')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: likeRow, matching: find.text('1.3%')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: likeRow, matching: find.text('Lower')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: skipRow, matching: find.text('Higher')),
      findsNothing,
    );
    expect(find.text('Sample metrics'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 390.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('Watch duration preview at ${width}dp and ${scale}x text', (
        tester,
      ) async {
        setViewport(tester, Size(width, 844), scale: scale);
        final semantics = tester.ensureSemantics();
        await openInsights(tester);
        await showImpactContent(tester);

        final heading = find.text('How long people watched your reel');
        await revealOverviewChild(tester, heading);
        final section = find.byType(ReelWatchDurationSection);
        final headingBounds = tester.getRect(heading);
        final infoAsset = find.descendant(
          of: section,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is AssetImage &&
                (widget.image as AssetImage).assetName == 'assets/images/reels_screen/White Information Icon Circle.png',
          ),
        );
        expect(headingBounds.left, 16);
        expect(infoAsset, findsOneWidget);
        expect(
          tester.renderObject<RenderParagraph>(heading).didExceedMaxLines,
          isFalse,
        );

        final preview = find.byKey(const ValueKey('reel-watch-preview'));
        final previewBounds = tester.getRect(preview);
        expect(previewBounds.width, closeTo(100.w, 0.01));
        expect(previewBounds.height, closeTo(75.w, 0.01));
        expect(previewBounds.center.dx, closeTo(width / 2, 0.01));
        final image = tester.widget<Image>(
          find.descendant(of: preview, matching: find.byType(Image)),
        );
        expect(image.fit, BoxFit.cover);
        expect(
          (image.image as NetworkImage).url,
          demoProfileReels.first.thumbnailUrl,
        );
        final previewSemantics = tester
            .getSemantics(preview)
            .getSemanticsData();
        semantics.dispose();
        expect(previewSemantics.label, 'Play reel preview');
        expect(previewSemantics.flagsCollection.isButton, isTrue);
        final retentionChart = find.byType(ReelRetentionChart);
        expect(retentionChart, findsOneWidget);
        final plot = find.byKey(const ValueKey('reel-retention-plot'));
        await revealOverviewChild(tester, plot);
        expect(find.text('0%'), findsOneWidget);
        expect(find.text('0:07'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Preview opens its reel and Back restores Overview scroll', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));

    for (final reel in [demoProfileReels.first, demoProfileReels[1]]) {
      await openInsights(tester, reel: reel);
      await showImpactContent(tester);
      final preview = find.byKey(const ValueKey('reel-watch-preview'));
      await revealOverviewChild(tester, preview);
      final nested = tester.state<NestedScrollViewState>(
        find.byType(NestedScrollView),
      );
      final scrollOffset = nested.innerController.position.pixels;
      final previewImage = tester.widget<Image>(
        find.descendant(of: preview, matching: find.byType(Image)),
      );
      expect((previewImage.image as NetworkImage).url, reel.thumbnailUrl);

      await tester.tap(preview);
      await tester.pumpAndSettle();
      final viewer = find.byType(ReelViewerScreen);
      expect(viewer, findsOneWidget);
      expect(tester.widget<ReelViewerScreen>(viewer).reel, same(reel));

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(ReelViewerScreen), findsNothing);
      expect(find.byType(ReelInsightsScreen), findsOneWidget);
      expect(
        DefaultTabController.of(tester.element(find.byType(TabBarView))).index,
        0,
      );
      expect(
        nested.innerController.position.pixels,
        closeTo(scrollOffset, 0.01),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('Retention tooltip opens at 0:07 and follows chart selection', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));
    await openInsights(tester);
    await showImpactContent(tester);
    final plot = find.byKey(const ValueKey('reel-retention-plot'));
    await revealOverviewChild(tester, plot);

    expect(find.text('0%'), findsOneWidget);
    expect(find.text('0:07'), findsOneWidget);
    final bounds = tester.getRect(plot);
    await tester.tapAt(Offset(bounds.left + 2, bounds.center.dy));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('0:00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 390.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('View sources at ${width}dp and ${scale}x text', (
        tester,
      ) async {
        setViewport(tester, Size(width, 844), scale: scale);
        await openInsights(tester);
        expect(find.text('Demo analytics'), findsOneWidget);
        await showImpactContent(tester);

        final heading = find.text('Top sources of views');
        await revealOverviewChild(tester, heading);
        final section = find.byType(ReelViewSourcesSection);
        expect(tester.getTopLeft(heading).dx, 16);
        expect(
          find.descendant(of: section, matching: find.text('Sample metrics')),
          findsNothing,
        );
        final infoIcon = find.descendant(
          of: section,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is AssetImage &&
                (widget.image as AssetImage).assetName == 'assets/images/reels_screen/White Information Icon Circle.png',
          ),
        );
        expect(infoIcon, findsOneWidget);
        final infoImage = tester.widget<Image>(infoIcon);
        expect(infoImage.color, const Color(0xFF171717));
        expect(infoImage.colorBlendMode, BlendMode.srcIn);
        expect(find.text('Profile'), findsOneWidget);
        expect(find.text('100.0%'), findsOneWidget);

        final track = find.byKey(const ValueKey('view-source-track-Profile'));
        expect(tester.getSize(track).height, closeTo(8, 0.01));
        final fill = find.descendant(
          of: track,
          matching: find.byType(FractionallySizedBox),
        );
        expect(tester.widget<FractionallySizedBox>(fill).widthFactor, 1.0);
        expect(
          tester.getRect(fill).width,
          closeTo(tester.getRect(track).width, 0.01),
        );

        final ad = find.text('Ad');
        final boost = find.byKey(
          const ValueKey('boost-this-reel-disabled-row'),
        );
        expect(tester.getTopLeft(ad).dx, 16);
        expect(tester.getSize(boost).height, greaterThanOrEqualTo(48));
        expect(find.text('Boost this reel'), findsOneWidget);
        final boostSemantics = tester
            .widgetList<Semantics>(
              find.descendant(of: boost, matching: find.byType(Semantics)),
            )
            .firstWhere(
              (widget) => widget.properties.label == 'Boost this reel',
            );
        expect(boostSemantics.properties.button, isTrue);
        expect(boostSemantics.properties.enabled, isFalse);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('View sources sort independently for the selected reel', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));

    await openInsights(tester, reel: demoProfileReels.first);
    await showSourcesContent(tester);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('100.0%'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());

    await openInsights(tester, reel: demoProfileReels[1]);
    await showSourcesContent(tester);
    final names = ['Reels tab', 'Profile', 'Explore'];
    final tops = [
      for (final name in names) tester.getTopLeft(find.text(name)).dy,
    ];
    expect(tops[0], lessThan(tops[1]));
    expect(tops[1], lessThan(tops[2]));
    expect(find.text('70.0%'), findsOneWidget);
    expect(find.text('20.0%'), findsOneWidget);
    expect(find.text('10.0%'), findsOneWidget);
    expect(find.text('100.0%'), findsNothing);
  });

  testWidgets('View sources show zero and unavailable data distinctly', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 844));
    await openInsights(
      tester,
      reel: Reel(
        id: 'zero-view-source',
        videoUrl: 'https://example.com/reel.mp4',
        thumbnailUrl: 'https://example.com/reel.png',
        viewCount: 0,
        insights: const ReelInsights(
          viewSources: [ReelViewSource(label: 'Explore', percentage: 0)],
        ),
      ),
    );
    await showSourcesContent(tester);
    expect(find.text('0.0%'), findsOneWidget);
    final zeroFill = find.descendant(
      of: find.byKey(const ValueKey('view-source-track-Explore')),
      matching: find.byType(FractionallySizedBox),
    );
    expect(tester.widget<FractionallySizedBox>(zeroFill).widthFactor, 0);
    await tester.pumpWidget(const SizedBox.shrink());

    await openInsights(
      tester,
      reel: const Reel(
        id: 'missing-view-sources',
        videoUrl: 'https://example.com/reel.mp4',
        thumbnailUrl: 'https://example.com/reel.png',
        viewCount: 0,
      ),
    );
    await showSourcesContent(tester);
    expect(find.text('No source data available'), findsOneWidget);
    expect(find.text('0.0%'), findsNothing);
    expect(find.text('Sample metrics'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('View source percentage stacks below the track when narrow', (
    tester,
  ) async {
    setViewport(tester, const Size(150, 1500), scale: 2);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ReelViewSourcesSection(reel: demoProfileReels.first),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final track = find.byKey(const ValueKey('view-source-track-Profile'));
    final percentage = find.text('100.0%');
    expect(
      tester.getTopLeft(percentage).dy,
      greaterThan(tester.getBottomLeft(track).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('A vertical drag on the chart scrolls the Overview', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 420));
    await openInsights(tester);
    await showOverviewContent(tester);
    final plot = find.byKey(const ValueKey('reel-views-plot'));
    await revealOverviewChild(tester, plot);
    final nested = tester.state<NestedScrollViewState>(
      find.byType(NestedScrollView),
    );
    final inner = nested.innerController.position;

    final before = inner.pixels;
    await tester.drag(plot, const Offset(0, 80));
    await tester.pumpAndSettle();
    expect(inner.pixels, lessThan(before));
    expect(find.textContaining(' · '), findsNothing);
  });

  for (final pointCount in [1, 2]) {
    testWidgets('Views chart shows a genuine zero with $pointCount points', (
      tester,
    ) async {
      setViewport(tester, const Size(320, 720));
      await openInsights(
        tester,
        reel: Reel(
          id: 'zero-history-$pointCount',
          videoUrl: 'https://example.com/reel.mp4',
          thumbnailUrl: 'https://example.com/reel.png',
          viewCount: 0,
          insights: ReelInsights(
            viewHistory: ReelViewHistory(
              all: ReelViewSeries([
                for (var index = 0; index < pointCount; index++)
                  ReelViewPoint(DateTime.utc(2026, 11, 25 + index), 0),
              ]),
            ),
          ),
        ),
      );
      await showOverviewContent(tester);
      final plot = find.byKey(const ValueKey('reel-views-plot'));
      await tester.ensureVisible(plot);
      await tester.pumpAndSettle();
      await tester.tap(plot);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('reel-views-tooltip')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('reel-views-tooltip')),
          matching: find.text('0'),
        ),
        findsOneWidget,
      );
      expect(find.text('Sample metrics'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Demo reel hides generated single-point chart and sample analytics',
    (tester) async {
      setViewport(tester, const Size(390, 844));
      final singlePointReel = Reel(
        id: 'sample-single-point',
        videoUrl: 'https://example.com/reel.mp4',
        thumbnailUrl: 'https://example.com/reel.png',
        viewCount: 600000,
        isDemo: true,
        insights: ReelInsights(
          viewHistory: ReelViewHistory(
            all: ReelViewSeries([
              ReelViewPoint(DateTime.utc(2026, 11, 30), 600000),
            ]),
          ),
        ),
      );
      await openInsights(tester, reel: singlePointReel);
      await showOverviewContent(tester);

      expect(find.byType(ReelViewsChart), findsNothing);
      expect(find.text('No analytics available'), findsOneWidget);
      expect(find.text('Demo analytics'), findsNothing);
      expect(find.text('600,000'), findsNothing);
    },
  );
}

Future<void> showOverviewContent(WidgetTester tester) async {
  final state = tester.state<NestedScrollViewState>(
    find.byType(NestedScrollView),
  );
  state.outerController.jumpTo(state.outerController.position.maxScrollExtent);
  await tester.pumpAndSettle();
}

Future<void> showImpactContent(WidgetTester tester) async {
  await showOverviewContent(tester);
  await revealOverviewChild(tester, find.text('What impacts your views'));
}

Future<void> showSourcesContent(WidgetTester tester) async {
  await showImpactContent(tester);
  await revealOverviewChild(tester, find.text('Top sources of views'));
}

Future<void> revealOverviewChild(WidgetTester tester, Finder target) async {
  final nested = tester.state<NestedScrollViewState>(
    find.byType(NestedScrollView),
  );
  final position = nested.innerController.position;
  for (
    var attempt = 0;
    attempt < 20 &&
        target.evaluate().isEmpty &&
        position.pixels < position.maxScrollExtent;
    attempt++
  ) {
    final next = position.pixels + position.viewportDimension * 0.75;
    position.jumpTo(
      next > position.maxScrollExtent ? position.maxScrollExtent : next,
    );
    await tester.pumpAndSettle();
  }
  expect(target, findsOneWidget);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  final page = find.byType(TabBarView);
  for (var attempt = 0; attempt < 3; attempt++) {
    final delta =
        tester.getRect(target).center.dy - tester.getRect(page).center.dy;
    if (delta.abs() < 1) break;
    final next = (position.pixels + delta)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    if ((next - position.pixels).abs() < 1) break;
    position.jumpTo(next);
    await tester.pumpAndSettle();
  }
}

Rect summaryCardBounds(WidgetTester tester, String label, String value) {
  final card = find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).color == const Color(0xFFF3F5F8),
    ),
  );
  final valueText = find.descendant(of: card, matching: find.text(value));
  final bounds = tester.getRect(card);
  expect(tester.getRect(find.text(label)).left, bounds.left + 16);
  expect(tester.getRect(valueText).left, bounds.left + 16);
  expect(tester.getRect(valueText).right, lessThanOrEqualTo(bounds.right - 16));
  expect(
    tester.renderObject<RenderParagraph>(valueText).didExceedMaxLines,
    isFalse,
  );
  return bounds;
}

Future<void> openInsights(
  WidgetTester tester, {
  Reel? reel,
  ReelInsightsEntryMode entryMode = ReelInsightsEntryMode.dashboard,
}) async {
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, _) => MaterialApp(
        home: ReelInsightsScreen(
          reel: reel ?? demoProfileReels.first,
          entryMode: entryMode,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> showAudienceTab(
  WidgetTester tester, {
  Reel? reel,
  ReelInsightsEntryMode entryMode = ReelInsightsEntryMode.dashboard,
}) async {
  await openInsights(tester, reel: reel, entryMode: entryMode);
  await selectInsightsTab(tester, 'Audience');
}

Future<void> showEngagementTab(
  WidgetTester tester, {
  Reel? reel,
  ReelInsightsEntryMode entryMode = ReelInsightsEntryMode.dashboard,
}) async {
  await openInsights(tester, reel: reel, entryMode: entryMode);
  await selectInsightsTab(tester, 'Engagement');
}

Future<void> selectInsightsTab(WidgetTester tester, String label) async {
  final nested = tester.state<NestedScrollViewState>(
    find.byType(NestedScrollView),
  );
  nested.outerController.jumpTo(
    nested.outerController.position.maxScrollExtent,
  );
  await tester.pumpAndSettle();
  final tab = find.text(label);
  await tester.ensureVisible(tab);
  await tester.tap(tab);
  await tester.pumpAndSettle();
}

void setViewport(WidgetTester tester, Size size, {double scale = 1}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
