import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Core/app.dart';
import 'package:instagram/Repository/profile_reels_repository.dart';
import 'package:instagram/Res/reel_formatters.dart';
import 'package:instagram/View/Profile/profile_screen.dart';
import 'package:instagram/View/Reels/reel_viewer_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Each tile opens its own poster and preserves scroll on Back', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 540));
    await tester.pumpWidget(const MyApp());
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
      expect(find.text('Demo data'), findsOneWidget);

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
      expect(
        tester.getRect(find.text('Demo data')).bottom,
        lessThanOrEqualTo(height - 20),
      );
      expect(find.text('9,152'), findsOneWidget);
      expect(
        tester.getRect(find.text('9,152')).top,
        greaterThanOrEqualTo(tester.getRect(back).bottom),
      );
      expect(find.text('26'), findsOneWidget);
      expect(find.text('64'), findsOneWidget);
      expect(find.text('2,388'), findsOneWidget);
      expect(find.text('366'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.byType(ReelViewerScreen), findsNothing);
    });
  }
}

void setViewport(WidgetTester tester, Size size, {double scale = 1}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
