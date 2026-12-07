import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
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
        (find.text('New tools are now available.'), 14, FontWeight.w400),
        (find.text('Edit profile'), 14.5, FontWeight.w500),
        (find.text('Share profile'), 14.5, FontWeight.w500),
        (find.text('805K'), 12, FontWeight.w400),
        (find.text('Sample reels'), 11.5, FontWeight.w400),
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
}

Finder assetSlot(String label) => find
    .ancestor(
      of: find.byWidgetPredicate(
        (widget) => widget is Image && widget.semanticLabel == label,
      ),
      matching: find.byType(SizedBox),
    )
    .first;
