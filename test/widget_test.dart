import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/dashboard_summary.dart';
import 'package:instagram/Repository/dashboard_summary_repository.dart';
import 'package:instagram/Repository/profile_reels_repository.dart';
import 'package:instagram/Res/reel_formatters.dart';
import 'package:instagram/View/Dashboard/dashboard_screen.dart';
import 'package:instagram/View/Profile/profile_screen.dart';
import 'package:instagram/View/Profile/widgets/profile_actions_row.dart';
import 'package:instagram/View/Profile/widgets/profile_bio.dart';
import 'package:instagram/View/Profile/widgets/profile_content_tabs.dart';
import 'package:instagram/View/Profile/widgets/profile_dashboard_card.dart';
import 'package:instagram/View/Profile/widgets/profile_reels_grid.dart';
import 'package:instagram/View/Profile/widgets/profile_summary.dart';
import 'package:instagram/View/Profile/widgets/profile_top_bar.dart';
import 'package:instagram/main.dart' as app;
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (320.0, 2.0),
    (390.0, 2.0),
    (800.0, 1.0),
  ]) {
    testWidgets(
      'Dashboard tabs at ${width.toInt()}dp and ${(scale * 100).toInt()}% text',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await openDashboard(tester);
        final tabBar = find.byType(TabBar);
        final pageView = find.byType(TabBarView);
        final tabs = tester.widget<TabBar>(tabBar);
        final controller = tabs.controller!;
        expect(controller.index, 0);
        expect(tabs.tabs.length, 4);
        expect(tabs.indicatorSize, TabBarIndicatorSize.tab);
        expect(tabs.indicator, isA<UnderlineTabIndicator>());
        expect(tabs.labelColor, const Color(0xFF171717));
        expect(tabs.unselectedLabelColor, const Color(0xFF73777F));
        expect(
          tester.widget<TabBarView>(pageView).controller,
          same(controller),
        );
        expect(tester.getSize(pageView).height, greaterThan(0));
        if (width == 320 || scale == 2) {
          expect(tabs.isScrollable, isTrue);
        }
        if (width == 800 && scale == 1) {
          expect(tabs.isScrollable, isFalse);
        }

        final semantics = tester.ensureSemantics();
        const labels = ['Home', 'Performance', 'Content', 'Audience'];
        for (final (index, label) in labels.indexed) {
          final tab = find.text(label);
          await tester.ensureVisible(tab);
          await tester.pumpAndSettle();
          final tabRect = tester.getRect(tab);
          final barRect = tester.getRect(tabBar);
          expect(tabRect.left, greaterThanOrEqualTo(barRect.left - 0.01));
          expect(tabRect.right, lessThanOrEqualTo(barRect.right + 0.01));
          await tester.tap(tab);
          await tester.pumpAndSettle();
          expect(controller.index, index);
          expect(tester.widget<TabBar>(tabBar).controller, same(controller));
          expect(
            tester.getSemantics(tab).flagsCollection.isSelected,
            Tristate.isTrue,
          );
          expect(
            find.byKey(PageStorageKey('dashboard-${label.toLowerCase()}')),
            findsOneWidget,
          );
        }

        final resizedWidth = width == 320 ? 390.0 : 320.0;
        tester.view.physicalSize = Size(resizedWidth, 844);
        await tester.pumpAndSettle();
        expect(tester.widget<TabBar>(tabBar).controller, same(controller));
        expect(controller.index, 3);
        expect(
          tester.getSemantics(find.text('Audience')).flagsCollection.isSelected,
          Tristate.isTrue,
        );
        expect(tester.takeException(), isNull);
        semantics.dispose();
      },
    );
  }

  testWidgets('Dashboard page swipes synchronize tabs and indicator', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await openDashboard(tester);
    final tabBar = find.byType(TabBar);
    final pageView = find.byType(TabBarView);
    final controller = tester.widget<TabBar>(tabBar).controller!;
    final semantics = tester.ensureSemantics();

    Future<void> expectSelected(String label, int index) async {
      expect(controller.index, index);
      expect(
        tester.getSemantics(find.text(label)).flagsCollection.isSelected,
        Tristate.isTrue,
      );
      await tester.pumpAndSettle();
      expect(tester.widget<TabBar>(tabBar).controller, same(controller));
    }

    await tester.drag(pageView, const Offset(-300, 0));
    await tester.pumpAndSettle();
    await expectSelected('Performance', 1);
    await tester.drag(pageView, const Offset(-300, 0));
    await tester.pumpAndSettle();
    await expectSelected('Content', 2);
    await tester.drag(pageView, const Offset(300, 0));
    await tester.pumpAndSettle();
    await expectSelected('Performance', 1);
    await tester.drag(pageView, const Offset(300, 0));
    await tester.pumpAndSettle();
    await expectSelected('Home', 0);

    final header = tester.getRect(find.byType(DashboardHeader));
    for (final (label, index) in [
      ('Performance', 1),
      ('Content', 2),
      ('Audience', 3),
    ]) {
      await tester.drag(pageView, const Offset(-300, 0));
      await tester.pumpAndSettle();
      await expectSelected(label, index);
    }
    for (final (label, index) in [
      ('Content', 2),
      ('Performance', 1),
      ('Home', 0),
    ]) {
      await tester.drag(pageView, const Offset(300, 0));
      await tester.pumpAndSettle();
      await expectSelected(label, index);
    }
    expect(tester.getRect(find.byType(DashboardHeader)).top, header.top);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (320.0, 2.0),
    (390.0, 2.0),
  ]) {
    testWidgets(
      'Dashboard navigation at ${width.toInt()}dp and ${(scale * 100).toInt()}% text',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 540);
        tester.view.padding = const FakeViewPadding(top: 24);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetPadding);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        app.main();
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
        await tester.pumpAndSettle();

        final card = find.byType(ProfileDashboardCard);
        final scrollable = find
            .descendant(
              of: find.byType(SingleChildScrollView),
              matching: find.byType(Scrollable),
            )
            .first;
        final position = tester.state<ScrollableState>(scrollable).position;
        position.jumpTo(80);
        await tester.pumpAndSettle();
        await tester.ensureVisible(card);
        await tester.pumpAndSettle();
        final profileOffset = position.pixels;
        expect(profileOffset, greaterThan(0));
        await tester.tap(card);
        await tester.pumpAndSettle();

        final dashboard = find.byType(DashboardScreen);
        final toolbar = find.byType(DashboardHeader);
        final title = find.text('Your dashboard');
        expect(dashboard, findsOneWidget);
        expect(tester.getTopLeft(toolbar).dy, 24);
        final toolbarSize = tester.getSize(toolbar);
        expect(toolbarSize.height, greaterThanOrEqualTo(56));
        if (scale == 2) expect(toolbarSize.height, greaterThan(56));
        expect(
          tester.getSize(find.byKey(const ValueKey('dashboard-back-slot'))),
          const Size(48, 48),
        );
        expect(
          tester.getSize(find.byKey(const ValueKey('dashboard-share-slot'))),
          const Size(48, 48),
        );
        expect(
          tester.getSize(find.byKey(const ValueKey('dashboard-info-slot'))),
          const Size(48, 48),
        );

        final backSlot = tester.getRect(
          find.byKey(const ValueKey('dashboard-back-slot')),
        );
        final shareSlot = tester.getRect(
          find.byKey(const ValueKey('dashboard-share-slot')),
        );
        final infoSlot = tester.getRect(
          find.byKey(const ValueKey('dashboard-info-slot')),
        );
        final titleBounds = tester.getRect(title);
        expect(titleBounds.left, greaterThanOrEqualTo(backSlot.right));
        expect(titleBounds.right, lessThanOrEqualTo(shareSlot.left));
        expect(shareSlot.right, closeTo(infoSlot.left, 0.01));
        final titleParagraph = tester.renderObject<RenderParagraph>(title);
        expect(titleParagraph.text.style?.fontFamily, 'Roboto');
        expect(titleParagraph.text.style?.fontSize, 20);
        expect(titleParagraph.text.style?.fontWeight, FontWeight.w600);
        expect(titleParagraph.text.style?.color, const Color(0xFF171717));
        expect(titleParagraph.textScaler.scale(20), closeTo(20 * scale, 0.001));
        final infoAsset = find.descendant(
          of: toolbar,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is AssetImage &&
                (widget.image as AssetImage).assetName == 'assets/images/reels_screen/White Information Icon Circle.png',
          ),
        );
        expect(infoAsset, findsOneWidget);
        final infoImage = tester.widget<Image>(infoAsset);
        expect(infoImage.color, const Color(0xFF171717));
        expect(infoImage.colorBlendMode, BlendMode.srcIn);
        final infoImageSize = tester.getSize(infoAsset);
        final visibleCircleWidth = infoImageSize.width * 796 / 1262;
        final visibleCircleHeight = infoImageSize.height * 816 / 1246;
        expect(
          (visibleCircleWidth + visibleCircleHeight) / 2,
          closeTo(26, 0.01),
        );
        final infoImageRect = tester.getRect(infoAsset);
        expect(infoImageRect.center.dx, closeTo(infoSlot.center.dx, 0.01));
        expect(infoImageRect.center.dy, closeTo(infoSlot.center.dy, 0.01));
        expect(
          infoImageRect.center.dy,
          closeTo(tester.getRect(find.byIcon(Icons.ios_share)).center.dy, 0.01),
        );
        expect(find.byIcon(Icons.ios_share), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(DashboardScreen), findsNothing);
        expect(position.pixels, closeTo(profileOffset, 0.001));

        await tester.ensureVisible(card);
        await tester.tap(card);
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(find.byType(DashboardScreen), findsNothing);
        expect(position.pixels, closeTo(profileOffset, 0.001));
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final width in [320.0, 390.0]) {
    testWidgets(
      'Shows the grouped preview below a single safe-area inset at $width',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        tester.view.padding = const FakeViewPadding(top: 24);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetPadding);
        app.main();
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
        await tester.pumpAndSettle();

        final bar = find.byType(ProfileTopBar);
        final username = find.text('regitmatrix');
        expect(username, findsOneWidget);
        final text = tester.renderObject<RenderParagraph>(username);
        expect(text.text.style?.fontFamily, 'Roboto');
        expect(text.text.style?.fontWeight, FontWeight.w500);
        expect(text.text.style?.fontStyle, FontStyle.normal);
        expect(text.text.style?.fontSize, 22);
        expect(text.text.style?.letterSpacing, 0);

        final chevron = tester.getRect(find.byIcon(Icons.keyboard_arrow_down));
        final add = tester.getRect(assetSlot('Add'));
        final brand = tester.getRect(assetSlot('Profile brand mark'));
        final menu = tester.getRect(assetSlot('Menu'));
        final title = tester.getRect(username);
        expect(
          (title.left + brand.right) / 2,
          closeTo((add.right + menu.left) / 2, 0.001),
        );
        expect(chevron.center.dy, closeTo(title.center.dy, 0.001));
        expect(chevron.left - title.right, closeTo(4.w, 0.001));
        expect(brand.left - chevron.right, closeTo(8.w, 0.001));
        expect(find.byType(ScreenUtilInit), findsOneWidget);
        expect(find.byType(MaterialApp), findsOneWidget);
        expect(tester.getTopLeft(bar).dy, 24);
        expect(tester.getSize(bar).height, greaterThanOrEqualTo(56));
        final summary = find.byType(ProfileSummary);
        expect(tester.getRect(summary).top, tester.getRect(bar).bottom + 9);
        expect(find.text('REGIT'), findsOneWidget);
        expect(find.text('Unpopular opinion...'), findsOneWidget);
        expect(find.text('2,417'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Image && widget.semanticLabel == 'Verification badge',
          ),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('Centers a short username without truncating it', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, _) => const MaterialApp(
          home: Scaffold(body: ProfileTopBar(displayName: 'Ry')),
        ),
      ),
    );
    final title = find.text('Ry');
    final chevron = tester.getRect(find.byIcon(Icons.keyboard_arrow_down));
    final leadingSlot = tester.getRect(assetSlot('Add'));
    final brand = tester.getRect(assetSlot('Profile brand mark'));
    final trailingSlot = tester.getRect(assetSlot('Menu'));
    expect(
      tester.renderObject<RenderParagraph>(title).didExceedMaxLines,
      isFalse,
    );
    expect(
      (tester.getRect(title).left + brand.right) / 2,
      closeTo((leadingSlot.right + trailingSlot.left) / 2, 0.001),
    );
    expect(brand.left - chevron.right, closeTo(8.w, 0.001));
  });

  testWidgets('Profile controls survive startup and later metric changes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size.zero;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    app.main();
    await tester.pump();
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
    await tester.pumpAndSettle();

    for (final (width, scale) in [
      (320.0, 1.0),
      (390.0, 1.0),
      (320.0, 2.0),
      (390.0, 2.0),
    ]) {
      tester.view.physicalSize = Size(width, 844);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpAndSettle();

      final summary = find.byType(ProfileSummary);
      final bio = find.byType(ProfileBio);
      final dashboard = find.byType(ProfileDashboardCard);
      final actions = find.byType(ProfileActionsRow);
      final tabs = find.byType(ProfileContentTabs);
      final grid = find.byType(ProfileReelsGrid);
      final photo = tester.getRect(
        find.descendant(of: summary, matching: find.byType(ClipOval)),
      );
      final note = find.text('Unpopular opinion...');
      final noteBounds = tester.getRect(note);
      final badge = tester.getRect(
        find.descendant(of: summary, matching: find.byIcon(Icons.add)),
      );
      expect(photo.width, closeTo(92.r, 0.001));
      expect(noteBounds.center.dx, closeTo(photo.center.dx, 0.001));
      expect(
        noteBounds.top,
        greaterThan(tester.getRect(find.byType(ProfileTopBar)).bottom),
      );
      expect(noteBounds.top, lessThan(photo.top));
      expect(photo.bottom, lessThan(tester.getRect(bio).top));
      expect(photo.right - badge.center.dx, closeTo(11.r, 0.001));
      expect(photo.bottom - badge.center.dy, closeTo(11.r, 0.001));
      expect(
        tester.getTopLeft(find.text('REGIT')).dx,
        tester.getTopLeft(find.text('4')).dx,
      );
      for (final section in [summary, bio, dashboard, actions]) {
        expect(tester.getTopLeft(section).dx, closeTo(16.w, 0.001));
        expect(tester.getTopRight(section).dx, closeTo(width - 16.w, 0.001));
      }
      expect(tester.getRect(tabs).bottom, tester.getRect(grid).top);
      final card = tester.getRect(
        find.descendant(of: dashboard, matching: find.byType(DecoratedBox)),
      );
      final buttons = find.descendant(
        of: actions,
        matching: find.byType(DecoratedBox),
      );
      final edit = tester.getRect(buttons.first);
      final share = tester.getRect(buttons.last);
      expect(edit.left, card.left);
      expect(share.right, closeTo(card.right, 0.001));
      expect(edit.size.width, closeTo(share.size.width, 0.001));
      expect(edit.height, share.height);
      expect(edit.height, greaterThanOrEqualTo(36));
      for (final (count, label) in [
        ('4', 'posts'),
        ('2,417', 'followers'),
        ('8', 'following'),
      ]) {
        final rect = tester.getRect(find.text(label));
        expect(rect.left, tester.getTopLeft(find.text(count)).dx);
        expect(
          rect.right,
          lessThanOrEqualTo(tester.getRect(summary).right + 0.001),
        );
      }

      final sentence = find.descendant(
        of: bio,
        matching: find.textContaining('Bringing GTA 6'),
      );
      for (final (finder, baseSize, weight) in [
        (find.text('regitmatrix'), 22, FontWeight.w500),
        (find.text('REGIT'), 15, FontWeight.w500),
        (find.text('4'), 16, FontWeight.w600),
        (find.text('posts'), 14.5, FontWeight.w400),
        (note, 11.5, FontWeight.w400),
        (sentence, 15.5, FontWeight.w400),
        (find.text('#gtavi #ai'), 15.5, FontWeight.w400),
        (find.text('Add banners'), 13, FontWeight.w500),
        (find.text('Your dashboard'), 16, FontWeight.w500),
        (find.text('1.9M views in the last 30 days.'), 14, FontWeight.w400),
        (find.text('Edit profile'), 14.5, FontWeight.w500),
        (find.text('Share profile'), 14.5, FontWeight.w500),
        (
          find.text(formatReelViews(demoProfileReels.first.viewCount)),
          12,
          FontWeight.w400,
        ),
        (find.text('Demo analytics'), 11.5, FontWeight.w400),
      ]) {
        final paragraph = tester.renderObject<RenderParagraph>(finder);
        final style = paragraph.text.style!;
        final fontSize = style.fontSize!;
        expect(style.fontFamily, 'Roboto');
        expect(style.fontWeight, weight);
        expect(fontSize, closeTo(baseSize, 0.001));
        expect(
          paragraph.textScaler.scale(fontSize),
          closeTo(fontSize * scale, 0.001),
        );
        // The toolbar keeps its single-line ellipsis for long usernames.
        if (baseSize != 22) expect(paragraph.didExceedMaxLines, isFalse);
      }
      final assets = find.descendant(of: tabs, matching: find.byType(Image));
      expect(assets, findsNWidgets(3));
      for (var index = 0; index < 3; index++) {
        expect(tester.getSize(assets.at(index)).height, closeTo(24.r, 0.001));
      }
      expect(
        find.descendant(
          of: tabs,
          matching: find.byIcon(Icons.account_box_outlined),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  for (final width in [320.0, 360.0, 390.0, 430.0, 210.0]) {
    final compact = width == 210;
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'Profile layout at ${width.toInt()}dp and ${(scale * 100).toInt()}% text',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(compact ? 390 : width, 844);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          const name = 'A very long display name for an independent creator';
          await tester.pumpWidget(
            ScreenUtilInit(
              designSize: const Size(390, 844),
              minTextAdapt: true,
              splitScreenMode: true,
              builder: (_, _) => MaterialApp(
                home: Scaffold(
                  body: Align(
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: width,
                      child: const SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ProfileTopBar(displayName: name),
                            ProfileSummary(
                              displayName: 'REGIT',
                              posts: '4',
                              followers: '2,417',
                              following: '8',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final nameFinder = find.text(name);
          final paragraph = tester.renderObject<RenderParagraph>(nameFinder);
          final painter = TextPainter(
            text: paragraph.text,
            textDirection: paragraph.textDirection,
            textScaler: paragraph.textScaler,
            maxLines: paragraph.maxLines,
            ellipsis: '\u2026',
          )..layout(maxWidth: paragraph.size.width);
          addTearDown(painter.dispose);

          expect(tester.takeException(), isNull);
          expect(
            tester.getTopLeft(find.text('REGIT')).dx,
            tester.getTopLeft(find.text('4')).dx,
          );
          expect(
            tester.getTopLeft(find.text('4')).dx,
            tester.getTopLeft(find.text('posts')).dx,
          );
          final following = find.text('following');
          expect(tester.getRect(following).right, lessThanOrEqualTo(width));
          expect(paragraph.textScaler.scale(22), closeTo(22 * scale, 0.001));
          expect(paragraph.overflow, TextOverflow.ellipsis);
          expect(painter.didExceedMaxLines, isTrue);

          final add = tester.getRect(assetSlot('Add'));
          final chevron = tester.getRect(
            find.byIcon(Icons.keyboard_arrow_down),
          );
          final brand = tester.getRect(assetSlot('Profile brand mark'));
          final menu = tester.getRect(assetSlot('Menu'));
          final title = tester.getRect(nameFinder);
          expect(add.center.dx - 24, inInclusiveRange(0, 4.w + 0.001));
          expect(
            width - menu.center.dx - 24,
            closeTo(add.center.dx - 24, 0.001),
          );
          expect(brand.center.dy, closeTo(add.center.dy, 0.001));
          expect(menu.center.dy, closeTo(add.center.dy, 0.001));
          expect(brand.right, lessThanOrEqualTo(menu.left));
          expect(chevron.left, greaterThanOrEqualTo(title.right - 0.001));
          expect(chevron.right, lessThanOrEqualTo(width));

          expect(chevron.center.dy, closeTo(add.center.dy, 0.001));
          expect(brand.left - chevron.right, closeTo(8.w, 0.001));
        },
      );
    }
  }
  testWidgets('Profile dashboard subtitle always uses the 30-day views total', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final repository = DashboardSummaryRepository({
      DashboardSummaryPeriod.sevenDays: const DashboardSummary(views: 616420),
      DashboardSummaryPeriod.thirtyDays: const DashboardSummary(views: 3200000),
    });
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, _) =>
            MaterialApp(home: ProfileScreen(summaryRepository: repository)),
      ),
    );
    await tester.pumpAndSettle();

    const subtitle = '3.2M views in the last 30 days.';
    expect(find.text(subtitle), findsOneWidget);

    final card = find.byType(ProfileDashboardCard);
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    await tester.tap(find.text('30 days').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 days'));
    await tester.pumpAndSettle();
    expect(find.text('616,420'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text(subtitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> openDashboard(WidgetTester tester) async {
  app.main();
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
  await tester.pumpAndSettle();
  final card = find.byType(ProfileDashboardCard);
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

Finder assetSlot(String label) => find
    .ancestor(
      of: find.byWidgetPredicate(
        (widget) => widget is Image && widget.semanticLabel == label,
      ),
      matching: find.byType(SizedBox),
    )
    .first;
