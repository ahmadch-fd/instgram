import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/dashboard_summary.dart';
import 'package:instagram/Models/reel.dart';
import 'package:instagram/Models/reel_view_history.dart';
import 'package:instagram/Repository/dashboard_summary_repository.dart';
import 'package:instagram/Repository/profile_reels_repository.dart';
import 'package:instagram/View/Dashboard/dashboard_home_page.dart';
import 'package:instagram/View/Dashboard/dashboard_screen.dart';
import 'package:instagram/View/Reels/reel_insights_screen.dart';
import 'package:instagram/View/Reels/reel_viewer_screen.dart';
import 'package:instagram/View/Reels/widgets/reel_asset_icon.dart';
import 'package:instagram/View/Reels/widgets/reel_views_chart.dart';
import 'package:instagram/View_Model/provider/dashboard_summary_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Dashboard Summary defaults to sample 30-day account metrics', (
    tester,
  ) async {
    await _pumpDashboard(tester);

    final home = find.byType(DashboardHomePage);
    expect(_within(home, 'Summary'), findsOneWidget);
    expect(_within(home, '30 days'), findsOneWidget);
    expect(_within(home, '1,889,968'), findsOneWidget);
    expect(_within(home, '-49.5% vs. Nov 5'), findsOneWidget);
    expect(_within(home, '2,417'), findsOneWidget);
    expect(_within(home, '-5.5% vs. Nov 5'), findsOneWidget);
    expect(_within(home, '-140'), findsOneWidget);
    expect(_within(home, 'Sample metrics'), findsNothing);
    final label = tester.widget<Text>(_within(home, 'Views'));
    expect(label.style?.fontFamily, 'Roboto');
    expect(label.style?.fontSize, 13);
    expect(label.style?.fontWeight, FontWeight.w400);
    final value = tester.widget<Text>(_within(home, '1,889,968'));
    expect(value.style?.fontSize, 24);
    expect(value.style?.fontWeight, FontWeight.w600);
    final comparison = tester.widget<Text>(_within(home, '-49.5% vs. Nov 5'));
    expect(comparison.style?.fontFamily, 'Roboto');
    expect(comparison.style?.fontSize, 12);
    expect(comparison.style?.fontWeight, FontWeight.w400);
    final chart = tester.widget<ReelViewsChart>(
      find.descendant(of: home, matching: find.byType(ReelViewsChart)),
    );
    expect(chart.compact, isTrue);
    expect(chart.start, DateTime.utc(2026, 11, 6));
    expect(chart.end, DateTime.utc(2026, 12, 5));
    final plot = tester.getRect(find.byKey(const ValueKey('reel-views-plot')));
    final labelRect = tester.getRect(_within(home, 'Views'));
    final valueRect = tester.getRect(_within(home, '1,889,968'));
    final comparisonRect = tester.getRect(_within(home, '-49.5% vs. Nov 5'));
    final firstDate = tester.getRect(_within(home, 'Nov 6'));
    final lastDate = tester.getRect(_within(home, 'Dec 5'));
    expect(valueRect.top - labelRect.bottom, closeTo(6, 0.01));
    expect(comparisonRect.top - valueRect.bottom, closeTo(4, 0.01));
    expect(plot.height, closeTo(96, 0.01));
    expect(plot.top - comparisonRect.bottom, closeTo(12, 0.01));
    expect(firstDate.left, closeTo(plot.left, 0.01));
    expect(lastDate.right, closeTo(plot.right, 0.01));
    expect(firstDate.top, greaterThanOrEqualTo(plot.bottom + 8));
    expect(firstDate.right, lessThan(lastDate.left));
    expect(
      find.byKey(const ValueKey('dashboard-summary-columns')),
      findsOneWidget,
    );

    final viewsCard = tester.getRect(
      find.byKey(const ValueKey('dashboard-views-card')),
    );
    final tabBar = tester.getRect(find.byType(TabBar));
    final summaryPanel = tester.getRect(
      find.byKey(const ValueKey('dashboard-summary-panel')),
    );
    expect(summaryPanel.top, closeTo(tabBar.bottom, 0.01));
    final followersCard = tester.getRect(
      find.byKey(const ValueKey('dashboard-followers-card')),
    );
    final netFollowersCard = tester.getRect(
      find.byKey(const ValueKey('dashboard-net-followers-card')),
    );
    expect(followersCard.top, closeTo(viewsCard.top, 0.01));
    expect(netFollowersCard.bottom, closeTo(viewsCard.bottom, 0.01));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Selecting a period updates metrics and resets chart selection', (
    tester,
  ) async {
    await _pumpDashboard(tester);

    await tester.tap(find.text('30 days').first);
    await tester.pumpAndSettle();
    expect(find.text('7 days'), findsOneWidget);
    await tester.tap(find.text('7 days'));
    await tester.pumpAndSettle();

    final home = find.byType(DashboardHomePage);
    expect(_within(home, '7 days'), findsOneWidget);
    expect(_within(home, '616,420'), findsOneWidget);
    expect(_within(home, '2,391'), findsOneWidget);
    expect(_within(home, '18'), findsOneWidget);
    expect(_within(home, '+14.2% vs. Nov 28'), findsOneWidget);
    expect(_within(home, '+1.4% vs. Nov 28'), findsOneWidget);
    expect(_within(home, 'Sample metrics'), findsNothing);

    final plot = find.byKey(const ValueKey('reel-views-plot'));
    await tester.tapAt(tester.getCenter(plot));
    await tester.pumpAndSettle();
    final tooltipFinder = find.byKey(const ValueKey('reel-views-tooltip'));
    expect(tooltipFinder, findsOneWidget);
    final selectedPoint = tester
        .widget<Semantics>(
          find.descendant(
            of: tooltipFinder,
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.liveRegion == true,
            ),
          ),
        )
        .properties
        .label;
    await tester.drag(plot, const Offset(70, 0));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Semantics>(
            find.descendant(
              of: tooltipFinder,
              matching: find.byWidgetPredicate(
                (w) => w is Semantics && w.properties.liveRegion == true,
              ),
            ),
          )
          .properties
          .label,
      isNot(selectedPoint),
    );

    await tester.tap(find.text('7 days').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('30 days'));
    await tester.pumpAndSettle();
    expect(tooltipFinder, findsNothing);
    expect(_within(home, '1,889,968'), findsOneWidget);

    await tester.tap(find.text('30 days').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('90 days'));
    await tester.pumpAndSettle();
    expect(_within(home, '90 days'), findsOneWidget);
    expect(_within(home, '5,421,800'), findsOneWidget);
    expect(_within(home, '2,417'), findsOneWidget);
    expect(_within(home, '212'), findsOneWidget);
    expect(_within(home, '+36.8% vs. Sep 6'), findsOneWidget);
    expect(_within(home, '+8.2% vs. Sep 6'), findsOneWidget);
    final longRangeChart = tester.widget<ReelViewsChart>(
      find.descendant(of: home, matching: find.byType(ReelViewsChart)),
    );
    expect(longRangeChart.start, DateTime.utc(2026, 9, 7));
    expect(longRangeChart.end, DateTime.utc(2026, 12, 5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard Audience uses account data for the active period', (
    tester,
  ) async {
    await _pumpDashboard(tester);
    await tester.ensureVisible(find.text('Audience'));
    await tester.tap(find.text('Audience'));
    await tester.pumpAndSettle();

    final page = find.byKey(const PageStorageKey('dashboard-audience'));
    final provider = Provider.of<DashboardSummaryProvider>(
      tester.element(page),
      listen: false,
    );
    expect(find.text('Who viewed your content'), findsOneWidget);
    expect(find.text('Who viewed your reel'), findsNothing);
    expect(find.text('Demo analytics'), findsOneWidget);
    expect(find.text('Sample metrics'), findsNothing);
    expect(find.text('63.2%'), findsOneWidget);
    expect(find.text('36.8%'), findsOneWidget);
    expect(provider.selectedAudienceCategory, ReelAudienceCategory.country);
    expect(
      tester
          .widget<FractionallySizedBox>(
            find.byKey(
              const ValueKey('audience-detail-country-fraction-India'),
            ),
          )
          .widthFactor,
      closeTo(0.201, 0.0001),
    );

    await tester.tap(find.byKey(const ValueKey('audience-category-age')));
    await tester.pumpAndSettle();
    expect(provider.selectedAudienceCategory, ReelAudienceCategory.age);

    final periodPicker = find.byKey(
      const ValueKey('dashboard-audience-period-selector'),
    );
    await tester.tap(periodPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 days'));
    await tester.pumpAndSettle();

    expect(provider.period, DashboardSummaryPeriod.sevenDays);
    expect(provider.selectedAudienceCategory, ReelAudienceCategory.age);
    expect(find.text('69.7%'), findsOneWidget);
    expect(find.text('30.3%'), findsOneWidget);
    expect(
      tester
          .widget<FractionallySizedBox>(
            find.byKey(const ValueKey('audience-detail-age-fraction-25-34')),
          )
          .widthFactor,
      closeTo(0.402, 0.0001),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard Audience shows unavailable account data', (
    tester,
  ) async {
    final repository = DashboardSummaryRepository({
      DashboardSummaryPeriod.thirtyDays: const DashboardSummary(
        isSample: false,
      ),
    });
    await _pumpDashboard(tester, repository: repository);
    await tester.ensureVisible(find.text('Audience'));
    await tester.tap(find.text('Audience'));
    await tester.pumpAndSettle();

    expect(find.text('Who viewed your content'), findsOneWidget);
    expect(find.text('No audience breakdown available'), findsOneWidget);
    expect(
      find.text('Audience details are unavailable for this period'),
      findsOneWidget,
    );
    expect(find.text('Sample metrics'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (width, scale) in [(320.0, 2.0), (390.0, 2.0)]) {
    testWidgets(
      'Dashboard Audience fits at ${width.toInt()}dp and enlarged text',
      (tester) async {
        await _pumpDashboard(tester, width: width, textScale: scale);
        await tester.ensureVisible(find.text('Audience'));
        await tester.tap(find.text('Audience'));
        await tester.pumpAndSettle();

        final page = find.byKey(const PageStorageKey('dashboard-audience'));
        for (final category in ReelAudienceCategory.values) {
          expect(
            find.byKey(ValueKey('audience-category-${category.name}')),
            findsOneWidget,
          );
        }
        await tester.drag(page, const Offset(0, -400));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('audience-category-gender')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('audience-category-gender')),
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .getSize(
                find.byKey(
                  const ValueKey('audience-detail-gender-track-Women'),
                ),
              )
              .height,
          greaterThan(0),
        );
        expect(
          tester
              .widget<ColoredBox>(
                find.byKey(const ValueKey('dashboard-audience-background')),
              )
              .color,
          Colors.white,
        );
        expect(page, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (320.0, 2.0),
    (390.0, 2.0),
  ]) {
    testWidgets(
      'Dashboard Summary layout at ${width.toInt()}dp and ${(scale * 100).toInt()}% text',
      (tester) async {
        await _pumpDashboard(tester, width: width, textScale: scale);
        expect(
          find.byKey(
            ValueKey(
              width < 350 || scale == 2
                  ? 'dashboard-summary-stacked'
                  : 'dashboard-summary-columns',
            ),
          ),
          findsOneWidget,
        );
        final panelFinder = find.byKey(
          const ValueKey('dashboard-summary-panel'),
        );
        final panelRect = tester.getRect(panelFinder);
        final panelDecoration =
            tester.widget<DecoratedBox>(panelFinder).decoration
                as BoxDecoration;
        final borderRadius = panelDecoration.borderRadius! as BorderRadius;
        final homeBackground = tester.widget<ColoredBox>(
          find.byKey(const ValueKey('dashboard-home-background')),
        );
        expect(panelRect.left, 0);
        expect(panelRect.right, width);
        expect(panelDecoration.color, Colors.white);
        expect(borderRadius.topLeft, Radius.zero);
        expect(borderRadius.topRight, Radius.zero);
        expect(borderRadius.bottomLeft, Radius.circular(16.r));
        expect(borderRadius.bottomRight, Radius.circular(16.r));
        expect(
          find.byKey(const ValueKey('dashboard-summary-tools-gap')),
          findsNothing,
        );
        expect(homeBackground.color, Colors.white);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (320.0, 2.0),
    (390.0, 2.0),
  ]) {
    testWidgets(
      'Dashboard tools layout at ${width.toInt()}dp and ${(scale * 100).toInt()}% text',
      (tester) async {
        await _pumpDashboard(tester, width: width, textScale: scale);

        final homeList = find.byKey(const PageStorageKey('dashboard-home'));
        final toolsPanelFinder = find.byKey(
          const ValueKey('dashboard-tools-panel'),
        );
        for (
          var attempt = 0;
          attempt < 12 && toolsPanelFinder.evaluate().isEmpty;
          attempt++
        ) {
          await tester.drag(homeList, const Offset(0, -120));
          await tester.pumpAndSettle();
        }

        expect(
          find.byKey(const ValueKey('dashboard-summary-tools-gap')),
          findsNothing,
        );
        final toolsPanel = tester.getRect(toolsPanelFinder);
        final toolsDecoration =
            tester.widget<DecoratedBox>(toolsPanelFinder).decoration
                as BoxDecoration;
        final toolsRadius = toolsDecoration.borderRadius! as BorderRadius;
        expect(toolsPanel.left, 0);
        expect(toolsPanel.right, width);
        expect(
          toolsPanel.top,
          lessThan(tester.getTopLeft(find.text('Tools')).dy),
        );
        expect(toolsDecoration.color, Colors.white);
        expect(toolsRadius.topLeft, Radius.circular(16.r));
        expect(toolsRadius.topRight, Radius.circular(16.r));
        expect(toolsRadius.bottomLeft, Radius.zero);
        expect(
          tester
              .widget<ColoredBox>(
                find.byKey(const ValueKey('dashboard-home-background')),
              )
              .color,
          Colors.white,
        );

        final grid = tester.widget<GridView>(
          find.byKey(const ValueKey('dashboard-tools-grid')),
        );
        final gridDelegate =
            grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(gridDelegate.crossAxisCount, scale == 1 && width == 390 ? 3 : 2);

        const labels = [
          'Account Status',
          'Ad tools',
          'Monetization',
          'Monthly recap',
          'Scheduled content',
          'Trial reels',
        ];
        const toolAssets = <String, String>{
          'Monetization': 'assets/images/dashboard1/Money Banknote.png',
          'Monthly recap': 'assets/images/dashboard1/History Clock.png',
          'Scheduled content': 'assets/images/dashboard1/Calendar.png',
          'Trial reels': 'assets/images/dashboard1/Dashed Circle Play.png',
        };
        const fallbackIcons = <String, IconData>{
          'Account Status': Icons.check_circle,
          'Ad tools': Icons.trending_up,
        };
        final tileKeys = [
          for (final label in labels)
            ValueKey(
              'dashboard-tool-${label.toLowerCase().replaceAll(' ', '-')}',
            ),
        ];
        for (final key in tileKeys) {
          expect(find.byKey(key), findsOneWidget);
        }

        final orderedIndexes =
            List<int>.generate(labels.length, (index) => index)
              ..sort((first, second) {
                final firstRect = tester.getRect(find.byKey(tileKeys[first]));
                final secondRect = tester.getRect(find.byKey(tileKeys[second]));
                if ((firstRect.top - secondRect.top).abs() < 0.01) {
                  return firstRect.left.compareTo(secondRect.left);
                }
                return firstRect.top.compareTo(secondRect.top);
              });
        expect(orderedIndexes, [0, 1, 2, 3, 4, 5]);

        for (final (index, label) in labels.indexed) {
          final tile = find.byKey(tileKeys[index]);
          final tileRect = tester.getRect(tile);
          final labelFinder = find.descendant(
            of: tile,
            matching: find.text(label),
          );
          final labelRect = tester.getRect(labelFinder);
          final iconSlot = find.descendant(
            of: tile,
            matching: find.byKey(
              ValueKey(
                'dashboard-tool-icon-${label.toLowerCase().replaceAll(' ', '-')}',
              ),
            ),
          );
          final iconRect = tester.getRect(iconSlot);
          final labelWidget = tester.widget<Text>(labelFinder);
          expect(labelWidget.style?.fontFamily, 'Roboto');
          expect(labelWidget.style?.fontWeight, FontWeight.w500);
          expect(
            labelRect.left,
            greaterThanOrEqualTo(tileRect.left + 12.w - 0.01),
          );
          expect(
            labelRect.right,
            lessThanOrEqualTo(tileRect.right - 12.w + 0.01),
          );
          expect(labelRect.bottom, lessThanOrEqualTo(iconRect.top));
          final assetPath = toolAssets[label];
          if (assetPath != null) {
            final imageFinder = find.descendant(
              of: iconSlot,
              matching: find.byType(Image),
            );
            expect(imageFinder, findsOneWidget);
            final image = tester.widget<Image>(imageFinder);
            expect(image.fit, BoxFit.contain);
            final imageProvider = image.image is ResizeImage
                ? (image.image as ResizeImage).imageProvider
                : image.image;
            expect(imageProvider, isA<AssetImage>());
            expect((imageProvider as AssetImage).assetName, assetPath);
          } else {
            final iconFinder = find.descendant(
              of: iconSlot,
              matching: find.byType(Icon),
            );
            expect(iconFinder, findsOneWidget);
            expect(tester.widget<Icon>(iconFinder).icon, fallbackIcons[label]);
            if (label == 'Account Status') {
              expect(
                tester.widget<Icon>(iconFinder).color,
                const Color(0xFF168B4F),
              );
            }
          }
          expect(
            iconRect.bottom,
            lessThanOrEqualTo(tileRect.bottom - 12.w + 0.01),
          );
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final (width, height, scale) in [
    (320.0, 844.0, 1.0),
    (390.0, 844.0, 1.0),
    (320.0, 844.0, 2.0),
    (390.0, 844.0, 2.0),
    (600.0, 390.0, 1.0),
    (600.0, 390.0, 2.0),
  ]) {
    testWidgets(
      'Performance header at ${width.toInt()}x${height.toInt()}dp and ${(scale * 100).toInt()}% text',
      (tester) async {
        await _pumpDashboard(
          tester,
          width: width,
          height: height,
          textScale: scale,
        );
        await tester.tap(find.text('Performance'));
        await tester.pumpAndSettle();

        final performancePage = find.byKey(
          const PageStorageKey('dashboard-performance'),
        );
        final selector = find.descendant(
          of: performancePage,
          matching: find.byKey(
            const ValueKey('dashboard-performance-period-selector'),
          ),
        );
        expect(_within(performancePage, '30 days'), findsOneWidget);
        await tester.tap(selector);
        await tester.pumpAndSettle();
        expect(find.text('90 days'), findsOneWidget);
        await tester.tap(find.text('90 days'));
        await tester.pumpAndSettle();
        expect(_within(performancePage, '90 days'), findsOneWidget);

        final header = find.byKey(
          const ValueKey('dashboard-performance-header'),
        );
        final rowLayout = find.byKey(
          const ValueKey('dashboard-performance-header-row'),
        );
        final stackedLayout = find.byKey(
          const ValueKey('dashboard-performance-header-stacked'),
        );
        expect(
          rowLayout.evaluate().isNotEmpty ^ stackedLayout.evaluate().isNotEmpty,
          isTrue,
        );
        if (width == 320 && scale == 2) {
          expect(stackedLayout, findsOneWidget);
        }

        final headerRect = tester.getRect(header);
        final titleFinder = _within(header, 'All content');
        final titleRect = tester.getRect(titleFinder);
        final selectorRect = tester.getRect(selector);
        final chevronRect = tester.getRect(
          find.descendant(
            of: selector,
            matching: find.byKey(const ValueKey('dashboard-period-chevron')),
          ),
        );
        expect(titleRect.left, greaterThanOrEqualTo(headerRect.left - 0.01));
        expect(titleRect.right, lessThanOrEqualTo(headerRect.right + 0.01));
        expect(selectorRect.left, greaterThanOrEqualTo(headerRect.left - 0.01));
        expect(selectorRect.right, closeTo(headerRect.right - 16.w, 0.01));
        expect(chevronRect.left, greaterThanOrEqualTo(selectorRect.left));
        expect(chevronRect.right, lessThanOrEqualTo(selectorRect.right));
        expect(selectorRect.width, greaterThanOrEqualTo(48));
        expect(selectorRect.height, greaterThanOrEqualTo(48));

        final heading = tester.widget<Text>(titleFinder);
        final periodLabel = tester.widget<Text>(_within(selector, '90 days'));
        expect(heading.style?.fontFamily, 'Roboto');
        expect(heading.style?.fontSize, 18);
        expect(heading.style?.fontWeight, FontWeight.w600);
        expect(periodLabel.style?.fontFamily, 'Roboto');
        expect(periodLabel.style?.fontSize, 15);
        expect(periodLabel.style?.fontWeight, FontWeight.w500);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Performance period survives tab switching and resizing', (
    tester,
  ) async {
    await _pumpDashboard(tester);
    await tester.tap(find.text('Performance'));
    await tester.pumpAndSettle();

    final performancePage = find.byKey(
      const PageStorageKey('dashboard-performance'),
    );
    final selector = find.descendant(
      of: performancePage,
      matching: find.byKey(
        const ValueKey('dashboard-performance-period-selector'),
      ),
    );
    await tester.tap(selector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('90 days'));
    await tester.pumpAndSettle();
    expect(_within(performancePage, '90 days'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('90 days'), findsOneWidget);
    tester.view.physicalSize = const Size(320, 844);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Performance'));
    await tester.pumpAndSettle();
    expect(_within(performancePage, '90 days'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (320.0, 2.0),
    (390.0, 2.0),
    (600.0, 1.0),
  ]) {
    testWidgets(
      'Content filter layout at ${width.toInt()}dp and ${(scale * 100).toInt()}% text',
      (tester) async {
        await _pumpDashboard(tester, width: width, textScale: scale);
        await tester.ensureVisible(find.text('Content'));
        await tester.tap(find.text('Content'));
        await tester.pumpAndSettle();

        final contentPage = find.byKey(
          const PageStorageKey('dashboard-content'),
        );
        final contentPicker = find.byKey(
          const ValueKey('dashboard-content-type-picker'),
        );
        final periodPicker = find.byKey(
          const ValueKey('dashboard-content-period-picker'),
        );
        expect(_within(contentPage, 'All content'), findsOneWidget);
        expect(_within(contentPage, '30 days'), findsOneWidget);
        expect(
          find.descendant(
            of: contentPicker,
            matching: find.byKey(
              const ValueKey('dashboard-content-type-chevron'),
            ),
          ),
          findsOneWidget,
        );
        expect(tester.getSize(contentPicker).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(periodPicker).height, greaterThanOrEqualTo(48));
        final contentLabel = tester.widget<Text>(
          find.descendant(
            of: contentPicker,
            matching: find.text('All content'),
          ),
        );
        final periodLabel = tester.widget<Text>(
          find.descendant(of: periodPicker, matching: find.text('30 days')),
        );
        expect(contentLabel.style?.fontFamily, 'Roboto');
        expect(contentLabel.style?.fontSize, 18);
        expect(contentLabel.style?.fontWeight, FontWeight.w600);
        expect(periodLabel.style?.fontFamily, 'Roboto');
        expect(periodLabel.style?.fontSize, 15);
        expect(periodLabel.style?.fontWeight, FontWeight.w500);

        final singleRowFits = width >= 600 && scale == 1;
        expect(
          find.byKey(
            ValueKey(
              singleRowFits
                  ? 'dashboard-content-filter-row'
                  : 'dashboard-content-filter-stacked',
            ),
          ),
          findsOneWidget,
        );
        if (!singleRowFits) {
          expect(
            tester.getRect(periodPicker).right,
            closeTo(width - 16.w, 0.5),
          );
        }

        final sortStrip = find.byKey(
          const ValueKey('dashboard-content-sort-strip'),
        );
        expect(sortStrip, findsOneWidget);
        expect(
          tester.widget<SingleChildScrollView>(sortStrip).scrollDirection,
          Axis.horizontal,
        );
        final sortOptions = DashboardContentSortOption.values;
        for (final (index, option) in sortOptions.indexed) {
          final chip = find.byKey(
            ValueKey('dashboard-content-sort-${option.name}'),
          );
          expect(_within(sortStrip, option.label), findsOneWidget);
          expect(tester.getSize(chip).height, greaterThanOrEqualTo(48));
          final semantics = tester.widget<Semantics>(
            find.descendant(of: chip, matching: find.byType(Semantics)).first,
          );
          expect(semantics.properties.selected, index == 0);
          final material = tester.widget<Material>(
            find.descendant(of: chip, matching: find.byType(Material)),
          );
          expect(
            material.color,
            index == 0 ? const Color(0xFFF2F3F5) : Colors.white,
          );
          final shape = material.shape! as StadiumBorder;
          expect(shape.side.width, 1);
          expect(
            shape.side.color,
            index == 0 ? Colors.transparent : const Color(0xFFD4D5D8),
          );
        }
        final firstChip = find.byKey(
          const ValueKey('dashboard-content-sort-latest'),
        );
        expect(
          tester.getRect(firstChip).left,
          closeTo(tester.getRect(sortStrip).left, 0.5),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Content type and period filters combine and persist across tabs',
    (tester) async {
      await _pumpDashboard(tester);
      await tester.tap(find.text('Content'));
      await tester.pumpAndSettle();

      final contentPage = find.byKey(const PageStorageKey('dashboard-content'));
      final contentPicker = find.byKey(
        const ValueKey('dashboard-content-type-picker'),
      );
      final periodPicker = find.byKey(
        const ValueKey('dashboard-content-period-picker'),
      );
      final provider = Provider.of<DashboardSummaryProvider>(
        tester.element(contentPage),
        listen: false,
      );
      expect(provider.selectedContentFilter, DashboardContentFilter.allContent);
      expect(provider.contentPeriod, DashboardSummaryPeriod.thirtyDays);
      expect(provider.period, DashboardSummaryPeriod.thirtyDays);

      for (final filter in DashboardContentFilter.values.skip(1)) {
        await tester.tap(contentPicker);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(
            ValueKey('dashboard-content-filter-option-${filter.name}'),
          ),
        );
        await tester.pumpAndSettle();
        expect(provider.selectedContentFilter, filter);
        expect(_within(contentPage, filter.label), findsOneWidget);
      }

      await tester.tap(periodPicker);
      await tester.pumpAndSettle();
      await tester.tap(find.text('7 days'));
      await tester.pumpAndSettle();
      expect(provider.contentPeriod, DashboardSummaryPeriod.sevenDays);
      expect(provider.period, DashboardSummaryPeriod.thirtyDays);
      expect(provider.selectedContentFilter, DashboardContentFilter.liveVideos);

      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();
      expect(provider.period, DashboardSummaryPeriod.thirtyDays);
      await tester.tap(find.text('Content'));
      await tester.pumpAndSettle();
      expect(_within(contentPage, 'Live videos'), findsOneWidget);
      expect(_within(contentPage, '7 days'), findsOneWidget);
      expect(provider.selectedContentFilter, DashboardContentFilter.liveVideos);
      expect(provider.contentPeriod, DashboardSummaryPeriod.sevenDays);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Content sort chips scroll, select, and persist with both filters',
    (tester) async {
      await _pumpDashboard(tester, width: 320);
      await tester.ensureVisible(find.text('Content'));
      await tester.tap(find.text('Content'));
      await tester.pumpAndSettle();

      final contentPage = find.byKey(const PageStorageKey('dashboard-content'));
      final strip = find.byKey(const ValueKey('dashboard-content-sort-strip'));
      final scrollable = find.descendant(
        of: strip,
        matching: find.byType(Scrollable),
      );
      final scrollState = tester.state<ScrollableState>(scrollable);
      final tabController = tester
          .widget<TabBar>(find.byType(TabBar))
          .controller!;
      await tester.drag(strip, const Offset(-180, 0));
      await tester.pumpAndSettle();
      expect(scrollState.position.pixels, greaterThan(0));
      expect(tabController.index, 2);

      final provider = Provider.of<DashboardSummaryProvider>(
        tester.element(contentPage),
        listen: false,
      );
      for (final option in DashboardContentSortOption.values) {
        final chip = find.byKey(
          ValueKey('dashboard-content-sort-${option.name}'),
        );
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(provider.selectedContentSort, option);
        expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 2);
        for (final other in DashboardContentSortOption.values) {
          final otherChip = find.byKey(
            ValueKey('dashboard-content-sort-${other.name}'),
          );
          final semantics = tester.widget<Semantics>(
            find
                .descendant(of: otherChip, matching: find.byType(Semantics))
                .first,
          );
          expect(semantics.properties.selected, other == option);
        }
      }

      final followsChip = find.byKey(
        const ValueKey('dashboard-content-sort-follows'),
      );
      final stripRect = tester.getRect(strip);
      final followsRect = tester.getRect(followsChip);
      expect(followsRect.left, greaterThanOrEqualTo(stripRect.left - 0.5));
      expect(followsRect.right, lessThanOrEqualTo(stripRect.right + 0.5));

      final contentPicker = find.byKey(
        const ValueKey('dashboard-content-type-picker'),
      );
      await tester.ensureVisible(contentPicker);
      await tester.tap(contentPicker);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('dashboard-content-filter-option-stories')),
      );
      await tester.pumpAndSettle();
      expect(provider.selectedContentFilter, DashboardContentFilter.stories);
      expect(provider.selectedContentSort, DashboardContentSortOption.follows);

      final periodPicker = find.byKey(
        const ValueKey('dashboard-content-period-picker'),
      );
      await tester.tap(periodPicker);
      await tester.pumpAndSettle();
      await tester.tap(find.text('7 days'));
      await tester.pumpAndSettle();
      expect(provider.contentPeriod, DashboardSummaryPeriod.sevenDays);
      expect(provider.selectedContentSort, DashboardContentSortOption.follows);

      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Content'));
      await tester.pumpAndSettle();
      expect(provider.selectedContentSort, DashboardContentSortOption.follows);
      expect(
        tester
            .widget<Semantics>(
              find
                  .descendant(of: followsChip, matching: find.byType(Semantics))
                  .first,
            )
            .properties
            .selected,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (320.0, 2.0),
    (390.0, 2.0),
  ]) {
    testWidgets('Content reel rows fit at $width dp with text scale $scale', (
      tester,
    ) async {
      await _pumpDashboard(tester, width: width, textScale: scale);
      await tester.ensureVisible(find.text('Content'));
      await tester.tap(find.text('Content'));
      await tester.pumpAndSettle();

      expect(find.text('Sample reels - sample metrics'), findsNothing);
      const expectedDates = {
        'big-buck-bunny-trailer': '12/4',
        'sintel-trailer': '11/30',
        'w3c-sample-clip': '11/25',
      };
      final dateColumnLefts = <double>[];
      final metricRightEdges = <double>[];
      for (final reel in demoProfileReels) {
        final row = find.byKey(
          ValueKey('dashboard-content-reel-row-${reel.id}'),
        );
        expect(row, findsOneWidget);
        final thumbnail = find.byKey(
          ValueKey('dashboard-content-reel-thumbnail-${reel.id}'),
        );
        expect(tester.getSize(thumbnail).width, greaterThanOrEqualTo(52));
        expect(tester.getSize(thumbnail).height, greaterThanOrEqualTo(70));

        final date = find.byKey(
          ValueKey('dashboard-content-reel-date-${reel.id}'),
        );
        expect(date, findsOneWidget);
        expect(tester.widget<Text>(date).data, expectedDates[reel.id]);
        final dateText = tester.widget<Text>(date);
        expect(dateText.maxLines, 1);
        expect(dateText.softWrap, isFalse);
        expect(dateText.style?.fontFamily, 'Roboto');
        expect(dateText.style?.fontWeight, FontWeight.w400);
        expect(dateText.style?.color, const Color(0xFF707782));
        final metricLabel = find.descendant(
          of: row,
          matching: find.text('Views'),
        );
        expect(metricLabel, findsOneWidget);
        metricRightEdges.add(tester.getRect(metricLabel).right);
        final dateColumn = find.byKey(
          ValueKey('dashboard-content-reel-date-column-${reel.id}'),
        );
        if (width == 390 && scale == 1) {
          expect(dateColumn, findsOneWidget);
          dateColumnLefts.add(tester.getRect(dateColumn).left);
        } else {
          expect(dateColumn, findsNothing);
          final title = find.descendant(
            of: row,
            matching: find.text(reel.title!),
          );
          expect(
            tester.getRect(date).top,
            greaterThan(tester.getRect(title).bottom),
          );
        }

        final badge = find.descendant(
          of: thumbnail,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is AssetImage &&
                (widget.image as AssetImage).assetName == 'assets/images/reels_screen/White Rounded Rectangle with Black Play Triangle.png',
          ),
        );
        expect(badge, findsOneWidget);
        final badgeWidget = tester.widget<Image>(badge);
        expect(badgeWidget.width, 14);
        expect(badgeWidget.fit, BoxFit.contain);
        final badgePosition = tester.widget<PositionedDirectional>(
          find.ancestor(
            of: badge,
            matching: find.byType(PositionedDirectional),
          ),
        );
        expect(badgePosition.end, 4);
        expect(badgePosition.bottom, 4);
      }
      final firstRow = find.byKey(
        const ValueKey('dashboard-content-reel-row-big-buck-bunny-trailer'),
      );
      for (final count in ['9.2K', '26', '2.4K']) {
        final countText = find.descendant(
          of: firstRow,
          matching: find.text(count),
        );
        expect(countText, findsOneWidget);
        expect(tester.widget<Text>(countText).style?.fontSize, 12.5);
      }
      final engagementIcons = tester.widgetList<ReelAssetIcon>(
        find.descendant(of: firstRow, matching: find.byType(ReelAssetIcon)),
      );
      expect(engagementIcons, hasLength(3));
      for (final icon in engagementIcons) {
        expect(
          icon.icon.width.r * icon.scale,
          closeTo(icon.icon.width.r * 0.5 + 2, 0.01),
        );
      }
      if (dateColumnLefts.isNotEmpty) {
        for (final left in dateColumnLefts.skip(1)) {
          expect(left, closeTo(dateColumnLefts.first, 0.01));
        }
      }
      for (final right in metricRightEdges.skip(1)) {
        expect(right, closeTo(metricRightEdges.first, 0.01));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Content reel filters and sorting use the selected period metrics',
    (tester) async {
      await _pumpDashboard(tester, width: 320);
      await tester.tap(find.text('Content'));
      await tester.pumpAndSettle();

      List<String> rowOrder() {
        const ids = [
          'big-buck-bunny-trailer',
          'sintel-trailer',
          'w3c-sample-clip',
        ];
        final present = ids
            .where(
              (id) => find
                  .byKey(ValueKey('dashboard-content-reel-row-$id'))
                  .evaluate()
                  .isNotEmpty,
            )
            .toList();
        present.sort(
          (first, second) => tester
              .getTopLeft(
                find.byKey(ValueKey('dashboard-content-reel-row-$first')),
              )
              .dy
              .compareTo(
                tester
                    .getTopLeft(
                      find.byKey(
                        ValueKey('dashboard-content-reel-row-$second'),
                      ),
                    )
                    .dy,
              ),
        );
        return present;
      }

      expect(rowOrder(), [
        'big-buck-bunny-trailer',
        'sintel-trailer',
        'w3c-sample-clip',
      ]);

      final expectedOrders = {
        DashboardContentSortOption.views: [
          'w3c-sample-clip',
          'sintel-trailer',
          'big-buck-bunny-trailer',
        ],
        DashboardContentSortOption.viewers: [
          'w3c-sample-clip',
          'sintel-trailer',
          'big-buck-bunny-trailer',
        ],
        DashboardContentSortOption.follows: [
          'sintel-trailer',
          'w3c-sample-clip',
          'big-buck-bunny-trailer',
        ],
      };
      for (final entry in expectedOrders.entries) {
        final option = entry.key;
        final order = entry.value;
        final chip = find.byKey(
          ValueKey('dashboard-content-sort-${option.name}'),
        );
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(rowOrder(), order);
        final metricLabel = option.label;
        expect(
          find.descendant(
            of: find.byKey(
              ValueKey('dashboard-content-reel-row-${order.first}'),
            ),
            matching: find.text(metricLabel),
          ),
          findsOneWidget,
        );
      }

      final viewsChip = find.byKey(
        const ValueKey('dashboard-content-sort-views'),
      );
      await tester.ensureVisible(viewsChip);
      await tester.tap(viewsChip);
      await tester.pumpAndSettle();
      final periodPicker = find.byKey(
        const ValueKey('dashboard-content-period-picker'),
      );
      await tester.ensureVisible(periodPicker);
      await tester.tap(periodPicker);
      await tester.pumpAndSettle();
      await tester.tap(find.text('7 days'));
      await tester.pumpAndSettle();
      expect(rowOrder(), ['sintel-trailer', 'big-buck-bunny-trailer']);
      final sintelRow = find.byKey(
        const ValueKey('dashboard-content-reel-row-sintel-trailer'),
      );
      expect(
        find.descendant(of: sintelRow, matching: find.text('410K')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sintelRow, matching: find.text('Views')),
        findsOneWidget,
      );

      final contentPicker = find.byKey(
        const ValueKey('dashboard-content-type-picker'),
      );
      await tester.ensureVisible(contentPicker);
      await tester.tap(contentPicker);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('dashboard-content-filter-option-stories')),
      );
      await tester.pumpAndSettle();
      expect(rowOrder(), isEmpty);
      expect(find.text('No reels match these filters.'), findsOneWidget);

      await tester.tap(contentPicker);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('dashboard-content-filter-option-reels')),
      );
      await tester.pumpAndSettle();
      expect(rowOrder(), ['sintel-trailer', 'big-buck-bunny-trailer']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Content rows open matching Insights and preserve dashboard state',
    (tester) async {
      await _pumpDashboard(tester, width: 320, height: 844, textScale: 2);
      await tester.ensureVisible(find.text('Content'));
      await tester.tap(find.text('Content'));
      await tester.pumpAndSettle();

      final contentPage = find.byKey(const PageStorageKey('dashboard-content'));
      final provider = Provider.of<DashboardSummaryProvider>(
        tester.element(contentPage),
        listen: false,
      );
      final contentPicker = find.byKey(
        const ValueKey('dashboard-content-type-picker'),
      );
      await tester.tap(contentPicker);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('dashboard-content-filter-option-reels')),
      );
      await tester.pumpAndSettle();

      final periodPicker = find.byKey(
        const ValueKey('dashboard-content-period-picker'),
      );
      await tester.tap(periodPicker);
      await tester.pumpAndSettle();
      await tester.tap(find.text('90 days'));
      await tester.pumpAndSettle();

      final followsChip = find.byKey(
        const ValueKey('dashboard-content-sort-follows'),
      );
      await tester.ensureVisible(followsChip);
      await tester.tap(followsChip);
      await tester.pumpAndSettle();
      expect(provider.selectedContentFilter, DashboardContentFilter.reels);
      expect(provider.contentPeriod, DashboardSummaryPeriod.ninetyDays);
      expect(provider.selectedContentSort, DashboardContentSortOption.follows);

      final pageScrollable = find
          .descendant(of: contentPage, matching: find.byType(Scrollable))
          .first;
      final scrollState = tester.state<ScrollableState>(pageScrollable);
      expect(scrollState.position.maxScrollExtent, greaterThan(0));
      scrollState.position.jumpTo(scrollState.position.maxScrollExtent * 0.4);
      await tester.pumpAndSettle();

      for (final reel in [demoProfileReels.first, demoProfileReels.last]) {
        final row = find.byKey(
          ValueKey('dashboard-content-reel-row-${reel.id}'),
        );
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        final scrollOffset = scrollState.position.pixels;
        await tester.tap(row);
        await tester.pumpAndSettle();

        final insights = find.byType(ReelInsightsScreen);
        expect(tester.widget<ReelInsightsScreen>(insights).reel, same(reel));
        expect(tester.widget<ReelInsightsScreen>(insights).reel.id, reel.id);
        expect(
          tester.widget<ReelInsightsScreen>(insights).entryMode,
          ReelInsightsEntryMode.dashboard,
        );
        expect(
          find.byKey(const ValueKey('insights-reel-strip')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('reel-insights-single-preview')),
          findsNothing,
        );
        expect(find.byType(ReelViewerScreen), findsNothing);

        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(insights, findsNothing);
        expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 2);
        expect(provider.selectedContentFilter, DashboardContentFilter.reels);
        expect(provider.contentPeriod, DashboardSummaryPeriod.ninetyDays);
        expect(
          provider.selectedContentSort,
          DashboardContentSortOption.follows,
        );
        final restoredPageScrollable = find
            .descendant(of: contentPage, matching: find.byType(Scrollable))
            .first;
        expect(
          tester.state<ScrollableState>(restoredPageScrollable).position.pixels,
          closeTo(scrollOffset, 0.001),
        );
      }
      expect(tester.takeException(), isNull);
    },
  );

  for (final (width, height, scale) in [
    (320.0, 844.0, 1.0),
    (390.0, 844.0, 1.0),
    (600.0, 844.0, 1.0),
    (320.0, 844.0, 2.0),
    (390.0, 844.0, 2.0),
    (600.0, 844.0, 2.0),
  ]) {
    testWidgets(
      'Performance metrics layout at ${width.toInt()}dp and ${(scale * 100).toInt()}% text',
      (tester) async {
        await _pumpDashboard(
          tester,
          width: width,
          height: height,
          textScale: scale,
        );
        await tester.tap(find.text('Performance'));
        await tester.pumpAndSettle();

        final strip = find.byKey(
          const ValueKey('dashboard-performance-metric-selector'),
        );
        final scrollView = tester.widget<SingleChildScrollView>(strip);
        expect(scrollView.scrollDirection, Axis.horizontal);
        expect(
          tester
              .getRect(
                find.byKey(
                  const ValueKey('dashboard-performance-metric-views'),
                ),
              )
              .width,
          greaterThan(0),
        );
        expect(_within(strip, 'Views'), findsOneWidget);
        expect(_within(strip, 'Viewers'), findsOneWidget);
        expect(_within(strip, 'Follower views'), findsOneWidget);
        expect(_within(strip, 'Non-follower views'), findsOneWidget);
        expect(_within(strip, '1,889,968'), findsOneWidget);
        expect(_within(strip, '156,838'), findsOneWidget);
        expect(_within(strip, '-91.5% vs. Nov 5'), findsOneWidget);
        expect(
          _within(
            find.byKey(const PageStorageKey('dashboard-performance')),
            'Sample metrics',
          ),
          findsNothing,
        );

        final cardRects = [
          for (final metric in DashboardPerformanceMetric.values)
            tester.getRect(
              find.byKey(
                ValueKey('dashboard-performance-metric-${metric.name}'),
              ),
            ),
        ];
        for (final rect in cardRects.skip(1)) {
          expect(rect.width, closeTo(cardRects.first.width, 0.5));
          expect(rect.height, closeTo(cardRects.first.height, 0.5));
        }
        expect(cardRects[1].left - cardRects[0].right, closeTo(12.w, 0.01));

        final firstCard = tester.widget<Material>(
          find.descendant(
            of: find.byKey(
              const ValueKey('dashboard-performance-metric-views'),
            ),
            matching: find.byType(Material),
          ),
        );
        final firstShape = firstCard.shape! as RoundedRectangleBorder;
        expect(firstShape.side.width, 2);
        expect(firstShape.side.color, const Color(0xFF171717));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Selecting a Performance metric survives period changes and tabs',
    (tester) async {
      await _pumpDashboard(tester);
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();

      final page = find.byKey(const PageStorageKey('dashboard-performance'));
      final strip = find.byKey(
        const ValueKey('dashboard-performance-metric-selector'),
      );
      await tester.drag(strip, const Offset(-1000, 0));
      await tester.pumpAndSettle();

      final nonFollowerCard = find.byKey(
        const ValueKey('dashboard-performance-metric-nonFollowerViews'),
      );
      expect(
        tester.getRect(nonFollowerCard).right,
        lessThanOrEqualTo(tester.getRect(strip).right + 0.01),
      );
      await tester.tap(nonFollowerCard);
      await tester.pumpAndSettle();

      final provider = Provider.of<DashboardSummaryProvider>(
        tester.element(page),
        listen: false,
      );
      expect(
        provider.selectedPerformanceMetric,
        DashboardPerformanceMetric.nonFollowerViews,
      );
      expect(_within(nonFollowerCard, '228'), findsOneWidget);
      expect(_within(nonFollowerCard, '-100.0% vs. Nov 5'), findsOneWidget);
      Finder cardMaterial(Finder card) =>
          find.descendant(of: card, matching: find.byType(Material));
      var selectedShape =
          tester.widget<Material>(cardMaterial(nonFollowerCard)).shape!
              as RoundedRectangleBorder;
      expect(selectedShape.side.color, const Color(0xFF171717));
      final viewsShape =
          tester
                  .widget<Material>(
                    cardMaterial(
                      find.byKey(
                        const ValueKey('dashboard-performance-metric-views'),
                      ),
                    ),
                  )
                  .shape!
              as RoundedRectangleBorder;
      expect(viewsShape.side.color, Colors.transparent);
      expect(viewsShape.side.width, 2);

      final periodSelector = find.byKey(
        const ValueKey('dashboard-performance-period-selector'),
      );
      await tester.ensureVisible(periodSelector);
      await tester.tap(periodSelector);
      await tester.pumpAndSettle();
      await tester.tap(find.text('7 days'));
      await tester.pumpAndSettle();
      expect(_within(nonFollowerCard, '1,107'), findsOneWidget);
      expect(_within(nonFollowerCard, '+15.1% vs. Nov 28'), findsOneWidget);
      expect(
        provider.selectedPerformanceMetric,
        DashboardPerformanceMetric.nonFollowerViews,
      );
      selectedShape =
          tester.widget<Material>(cardMaterial(nonFollowerCard)).shape!
              as RoundedRectangleBorder;
      expect(selectedShape.side.color, const Color(0xFF171717));

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();
      expect(
        provider.selectedPerformanceMetric,
        DashboardPerformanceMetric.nonFollowerViews,
      );
      expect(_within(page, '+15.1% vs. Nov 28'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Performance trend follows selected metric and period', (
    tester,
  ) async {
    await _pumpDashboard(tester);
    await tester.tap(find.text('Performance'));
    await tester.pumpAndSettle();

    final page = find.byKey(const PageStorageKey('dashboard-performance'));
    final provider = Provider.of<DashboardSummaryProvider>(
      tester.element(page),
      listen: false,
    );
    final summary = provider.summary!;
    final chartFinder = find.descendant(
      of: page,
      matching: find.byType(ReelViewsChart),
    );
    await tester.ensureVisible(chartFinder);
    var chart = tester.widget<ReelViewsChart>(chartFinder);
    expect(chart.points, equals(summary.viewsTrend));
    expect(chart.metricLabel, 'Views');
    expect(chart.start, DateTime.utc(2026, 11, 6));
    expect(chart.end, DateTime.utc(2026, 12, 5));
    expect(find.text('Demo analytics'), findsOneWidget);
    expect(_within(page, 'Sample data'), findsNothing);

    final plot = find.descendant(
      of: chartFinder,
      matching: find.byKey(const ValueKey('reel-views-plot')),
    );
    var plotRect = tester.getRect(plot);
    await tester.tapAt(Offset(plotRect.left + 2, plotRect.center.dy));
    await tester.pumpAndSettle();
    var tooltip = find.descendant(
      of: chartFinder,
      matching: find.text('45,000'),
    );
    expect(tooltip, findsOneWidget);
    expect(
      find.descendant(of: chartFinder, matching: find.text('Nov 6')),
      findsWidgets,
    );
    var tooltipRect = tester.getRect(tooltip);
    expect(tooltipRect.left, greaterThanOrEqualTo(plotRect.left - 0.01));
    expect(tooltipRect.right, lessThanOrEqualTo(plotRect.right + 0.01));

    plotRect = tester.getRect(plot);
    await tester.tapAt(Offset(plotRect.right - 2, plotRect.center.dy));
    await tester.pumpAndSettle();
    tooltip = find.descendant(of: chartFinder, matching: find.text('45,000'));
    expect(tooltip, findsOneWidget);
    expect(
      find.descendant(of: chartFinder, matching: find.text('Dec 5')),
      findsWidgets,
    );
    tooltipRect = tester.getRect(tooltip);
    expect(tooltipRect.left, greaterThanOrEqualTo(plotRect.left - 0.01));
    expect(tooltipRect.right, lessThanOrEqualTo(plotRect.right + 0.01));

    plotRect = tester.getRect(plot);
    await tester.tapAt(Offset(plotRect.left + 2, plotRect.center.dy));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: chartFinder, matching: find.text('45,000')),
      findsOneWidget,
    );
    plotRect = tester.getRect(plot);
    final longPress = await tester.startGesture(plotRect.center);
    await tester.pump(const Duration(milliseconds: 600));
    await longPress.moveTo(Offset(plotRect.right - 2, plotRect.center.dy));
    await tester.pump();
    await longPress.up();
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: chartFinder, matching: find.text('45,000')),
      findsOneWidget,
    );

    await tester.drag(page, const Offset(0, 1000));
    await tester.pumpAndSettle();
    for (final metric in DashboardPerformanceMetric.values.skip(1)) {
      final card = find.byKey(
        ValueKey('dashboard-performance-metric-${metric.name}'),
      );
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pumpAndSettle();

      chart = tester.widget<ReelViewsChart>(chartFinder);
      expect(chart.metricLabel, metric.label);
      expect(chart.points, equals(summary.performanceMetricTrend(metric)));
      expect(provider.selectedPerformanceMetric, metric);
      expect(
        find.descendant(of: chartFinder, matching: find.text('45,000')),
        findsNothing,
      );
    }

    final viewersCard = find.byKey(
      const ValueKey('dashboard-performance-metric-viewers'),
    );
    await tester.ensureVisible(viewersCard);
    await tester.tap(viewersCard);
    await tester.pumpAndSettle();
    expect(_within(viewersCard, '156,838'), findsOneWidget);
    final viewerPlot = find.descendant(
      of: chartFinder,
      matching: find.byKey(const ValueKey('reel-views-plot')),
    );
    await tester.tapAt(
      Offset(
        tester.getRect(viewerPlot).left + 2,
        tester.getRect(viewerPlot).center.dy,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: chartFinder, matching: find.text('4,100')),
      findsOneWidget,
    );
    chart = tester.widget<ReelViewsChart>(chartFinder);
    final dailyViewerCount = chart.points.fold<int>(
      0,
      (total, point) => total + point.views,
    );
    expect(dailyViewerCount, isNot(summary.viewers));

    final periodSelector = find.byKey(
      const ValueKey('dashboard-performance-period-selector'),
    );
    await tester.drag(page, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.ensureVisible(periodSelector);
    await tester.tap(periodSelector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 days'));
    await tester.pumpAndSettle();

    expect(
      provider.selectedPerformanceMetric,
      DashboardPerformanceMetric.viewers,
    );
    expect(
      find.descendant(of: chartFinder, matching: find.text('4,100')),
      findsNothing,
    );
    expect(_within(viewersCard, '48,261'), findsOneWidget);
    chart = tester.widget<ReelViewsChart>(chartFinder);
    expect(
      chart.points,
      equals(
        provider.summary!.performanceMetricTrend(
          DashboardPerformanceMetric.viewers,
        ),
      ),
    );
    expect(chart.points, hasLength(7));
    expect(chart.start, DateTime.utc(2026, 11, 29));
    expect(chart.end, DateTime.utc(2026, 12, 5));
    expect(
      chart.points.fold<int>(0, (total, point) => total + point.views),
      isNot(48261),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Performance trend handles empty, zero, and single-point series',
    (tester) async {
      const period = DashboardSummaryPeriod.thirtyDays;
      final repository = DashboardSummaryRepository({
        period: DashboardSummary(
          views: 0,
          viewers: 17,
          viewsTrend: [
            ReelViewPoint(DateTime.utc(2026, 11, 6), 0),
            ReelViewPoint(DateTime.utc(2026, 11, 8), 0),
          ],
          viewersTrend: [ReelViewPoint(DateTime.utc(2026, 11, 7), 17)],
        ),
      });
      await _pumpDashboard(tester, repository: repository);
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();

      final page = find.byKey(const PageStorageKey('dashboard-performance'));
      var chartFinder = find.descendant(
        of: page,
        matching: find.byType(ReelViewsChart),
      );
      await tester.ensureVisible(chartFinder);
      var chart = tester.widget<ReelViewsChart>(chartFinder);
      expect(chart.points, hasLength(2));
      final plot = find.descendant(
        of: chartFinder,
        matching: find.byKey(const ValueKey('reel-views-plot')),
      );
      await tester.tapAt(
        Offset(tester.getRect(plot).right - 2, tester.getRect(plot).center.dy),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: chartFinder, matching: find.text('0')),
        findsWidgets,
      );
      expect(
        find.descendant(of: chartFinder, matching: find.text('Nov 8')),
        findsWidgets,
      );

      final viewersCard = find.byKey(
        const ValueKey('dashboard-performance-metric-viewers'),
      );
      await tester.drag(page, const Offset(0, 1000));
      await tester.pumpAndSettle();
      await tester.ensureVisible(viewersCard);
      await tester.tap(viewersCard);
      await tester.pumpAndSettle();
      chartFinder = find.descendant(
        of: page,
        matching: find.byType(ReelViewsChart),
      );
      chart = tester.widget<ReelViewsChart>(chartFinder);
      expect(chart.points, hasLength(1));
      expect(chart.metricLabel, 'Viewers');
      final singlePointPlot = find.descendant(
        of: chartFinder,
        matching: find.byKey(const ValueKey('reel-views-plot')),
      );
      await tester.tapAt(
        Offset(
          tester.getRect(singlePointPlot).left + 2,
          tester.getRect(singlePointPlot).center.dy,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: chartFinder, matching: find.text('17')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: chartFinder, matching: find.text('Nov 7')),
        findsWidgets,
      );

      final followerCard = find.byKey(
        const ValueKey('dashboard-performance-metric-followerViews'),
      );
      await tester.ensureVisible(followerCard);
      await tester.tap(followerCard);
      await tester.pumpAndSettle();
      expect(find.text('No trend data for this period.'), findsOneWidget);
      expect(find.byType(ReelViewsChart), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (800.0, 1.0),
    (320.0, 2.0),
    (390.0, 2.0),
    (800.0, 2.0),
  ]) {
    testWidgets(
      'Performance trend at ${width.toInt()}dp and ${(scale * 100).toInt()}% text',
      (tester) async {
        await _pumpDashboard(tester, width: width, textScale: scale);
        await tester.tap(find.text('Performance'));
        await tester.pumpAndSettle();

        final page = find.byKey(const PageStorageKey('dashboard-performance'));
        final chart = find.descendant(
          of: page,
          matching: find.byType(ReelViewsChart),
        );
        await tester.ensureVisible(chart);
        final plot = find.descendant(
          of: chart,
          matching: find.byKey(const ValueKey('reel-views-plot')),
        );
        expect(tester.getRect(plot).width, greaterThan(0));
        final chartWidget = tester.widget<ReelViewsChart>(chart);
        expect(chartWidget.start, DateTime.utc(2026, 11, 6));
        expect(chartWidget.end, DateTime.utc(2026, 12, 5));
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final width in [320.0, 390.0]) {
    testWidgets('Performance chart panel gap spans $width dp', (tester) async {
      await _pumpDashboard(tester, width: width);
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();

      final page = find.byKey(const PageStorageKey('dashboard-performance'));
      final panel = find.byKey(const ValueKey('dashboard-performance-panel'));
      final gap = find.byKey(
        const ValueKey('dashboard-performance-section-gap'),
      );
      final contentPanel = find.byKey(
        const ValueKey('dashboard-content-type-panel'),
      );
      await tester.ensureVisible(gap);

      final panelRect = tester.getRect(panel);
      final gapRect = tester.getRect(gap);
      final contentPanelRect = tester.getRect(contentPanel);
      final panelDecoration =
          tester.widget<DecoratedBox>(panel).decoration as BoxDecoration;
      final panelRadius = panelDecoration.borderRadius! as BorderRadius;
      final contentDecoration =
          tester.widget<DecoratedBox>(contentPanel).decoration as BoxDecoration;
      final contentRadius = contentDecoration.borderRadius! as BorderRadius;
      expect(tester.getRect(page).width, width);
      expect(panelRect.left, 0);
      expect(panelRect.right, width);
      expect(gapRect.left, 0);
      expect(gapRect.right, width);
      expect(gapRect.height, closeTo(10.h, 0.01));
      expect(gapRect.top, closeTo(panelRect.bottom, 0.01));
      expect(contentPanelRect.left, 0);
      expect(contentPanelRect.right, width);
      expect(gapRect.bottom, closeTo(contentPanelRect.top, 0.01));
      expect(panelDecoration.color, Colors.white);
      expect(panelRadius.bottomLeft, Radius.circular(16.r));
      expect(panelRadius.bottomRight, Radius.circular(16.r));
      expect(contentDecoration.color, Colors.white);
      expect(contentRadius.topLeft, Radius.circular(16.r));
      expect(contentRadius.topRight, Radius.circular(16.r));
      expect(
        tester
            .widget<ColoredBox>(
              find.byKey(const ValueKey('dashboard-performance-background')),
            )
            .color,
        const Color(0xFFF2F3F5),
      );
      expect(find.descendant(of: page, matching: gap), findsOneWidget);
      expect(find.descendant(of: page, matching: contentPanel), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (320.0, 2.0),
    (390.0, 2.0),
  ]) {
    testWidgets(
      'Content type panel at ${width.toInt()}dp and ${(scale * 100).toInt()}% text',
      (tester) async {
        await _pumpDashboard(tester, width: width, textScale: scale);
        await tester.tap(find.text('Performance'));
        await tester.pumpAndSettle();

        final page = find.byKey(const PageStorageKey('dashboard-performance'));
        final panel = find.byKey(
          const ValueKey('dashboard-content-type-panel'),
        );
        await _scrollUntilFound(tester, page, panel);
        await tester.ensureVisible(panel);
        final panelRect = tester.getRect(panel);
        expect(panelRect.left, 0);
        expect(panelRect.right, width);
        expect(_within(panel, 'Views by content type'), findsOneWidget);
        expect(_within(panel, 'Sample data'), findsNothing);
        expect(find.text('Demo analytics'), findsOneWidget);
        expect(_within(panel, 'Followers'), findsNWidgets(2));
        expect(_within(panel, 'Non-followers'), findsNWidgets(2));
        expect(_within(panel, '918'), findsOneWidget);
        expect(_within(panel, '263'), findsOneWidget);
        expect(_within(panel, '0'), findsNWidgets(5));
        expect(_within(panel, 'Live videos'), findsNWidgets(2));
        final rowTops = [
          for (final type in DashboardContentType.values)
            tester
                .getRect(
                  _within(
                    find.byKey(ValueKey('dashboard-content-type-${type.name}')),
                    type.label,
                  ),
                )
                .top,
        ];
        expect(rowTops, orderedEquals([...rowTops]..sort()));

        final info = find.descendant(
          of: panel,
          matching: find.byKey(
            const ValueKey('dashboard-content-type-info-slot'),
          ),
        );
        final infoImage = tester.widget<Image>(
          find.descendant(of: info, matching: find.byType(Image)),
        );
        expect(infoImage.color, const Color(0xFF171717));
        expect(infoImage.image, isA<AssetImage>());
        expect(
          (infoImage.image as AssetImage).assetName,
          'assets/images/reels_screen/White Information Icon Circle.png',
        );
        expect(infoImage.semanticLabel, 'Information');

        final trackRects = <Rect>[];
        for (final type in DashboardContentType.values) {
          final track = find.byKey(
            ValueKey('dashboard-content-type-track-${type.name}'),
          );
          await tester.ensureVisible(track);
          trackRects.add(tester.getRect(track));
        }
        for (final rect in trackRects.skip(1)) {
          expect(rect.left, closeTo(trackRects.first.left, 0.01));
          expect(rect.width, closeTo(trackRects.first.width, 0.5));
        }
        for (final type in DashboardContentType.values) {
          final countRect = tester.getRect(
            find.byKey(ValueKey('dashboard-content-type-count-${type.name}')),
          );
          expect(countRect.right, closeTo(panelRect.right - 16.w, 0.5));
        }

        final reelsFollower = tester.getRect(
          find.byKey(const ValueKey('dashboard-content-type-followers-reels')),
        );
        final reelsNonFollower = tester.getRect(
          find.byKey(
            const ValueKey('dashboard-content-type-non-followers-reels'),
          ),
        );
        final storiesFollower = tester.getRect(
          find.byKey(
            const ValueKey('dashboard-content-type-followers-stories'),
          ),
        );
        final storiesNonFollower = tester.getRect(
          find.byKey(
            const ValueKey('dashboard-content-type-non-followers-stories'),
          ),
        );
        final postsFollower = tester.getRect(
          find.byKey(const ValueKey('dashboard-content-type-followers-posts')),
        );
        final postsNonFollower = tester.getRect(
          find.byKey(
            const ValueKey('dashboard-content-type-non-followers-posts'),
          ),
        );
        final liveVideosFollower = tester.getRect(
          find.byKey(
            const ValueKey('dashboard-content-type-followers-liveVideos'),
          ),
        );
        final liveVideosNonFollower = tester.getRect(
          find.byKey(
            const ValueKey('dashboard-content-type-non-followers-liveVideos'),
          ),
        );
        expect(
          reelsFollower.width + reelsNonFollower.width,
          closeTo(trackRects.first.width, 0.5),
        );
        expect(
          storiesFollower.width + storiesNonFollower.width,
          closeTo(trackRects.first.width * 263 / 918, 0.5),
        );
        expect(postsFollower.width, 0);
        expect(postsNonFollower.width, 0);
        expect(liveVideosFollower.width, 0);
        expect(liveVideosNonFollower.width, 0);
        expect(find.descendant(of: page, matching: panel), findsOneWidget);
        final renderException = tester.takeException();
        expect(
          renderException,
          isNull,
          reason: renderException is FlutterError
              ? renderException.toStringDeep()
              : '$renderException',
        );
      },
    );
  }

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (320.0, 2.0),
    (390.0, 2.0),
  ]) {
    testWidgets(
      'Interaction filters at ${width.toInt()}dp and ${(scale * 100).toInt()}% text',
      (tester) async {
        await _pumpDashboard(tester, width: width, textScale: scale);
        await tester.tap(find.text('Performance'));
        await tester.pumpAndSettle();

        final page = find.byKey(const PageStorageKey('dashboard-performance'));
        final panel = find.byKey(
          const ValueKey('dashboard-content-type-panel'),
        );
        final strip = find.byKey(
          const ValueKey('dashboard-interaction-filter-strip'),
        );
        final interactionsHeading = _within(
          panel,
          'Interactions by content type',
        );
        await _scrollUntilFound(tester, page, interactionsHeading);
        await tester.ensureVisible(interactionsHeading);
        await tester.ensureVisible(strip);
        final stripScrollable = find.descendant(
          of: strip,
          matching: find.byType(Scrollable),
        );
        tester.state<ScrollableState>(stripScrollable).position.jumpTo(0);
        await tester.pumpAndSettle();

        final panelRect = tester.getRect(panel);
        final viewsHeading = _within(panel, 'Views by content type');
        expect(interactionsHeading, findsOneWidget);
        expect(
          tester.getRect(interactionsHeading).left,
          closeTo(tester.getRect(viewsHeading).left, 0.5),
        );
        expect(
          tester
              .getRect(
                find.byKey(const ValueKey('dashboard-interactions-info-slot')),
              )
              .width,
          48,
        );
        final infoImage = tester.widget<Image>(
          find.descendant(
            of: find.byKey(const ValueKey('dashboard-interactions-info-slot')),
            matching: find.byType(Image),
          ),
        );
        expect(infoImage.color, const Color(0xFF171717));
        expect(
          (infoImage.image as AssetImage).assetName,
          'assets/images/reels_screen/White Information Icon Circle.png',
        );

        final allChip = find.byKey(
          const ValueKey('dashboard-interaction-filter-all'),
        );
        expect(
          tester.getRect(allChip).left,
          closeTo(panelRect.left + 16.w, 0.5),
        );
        expect(_within(panel, 'Sample interaction data'), findsNothing);
        final interactionTrackRects = <Rect>[];
        for (final type in DashboardContentType.values) {
          final row = find.byKey(
            ValueKey('dashboard-interaction-content-type-${type.name}'),
          );
          expect(_within(row, type.label), findsOneWidget);
          interactionTrackRects.add(
            tester.getRect(
              find.byKey(ValueKey('dashboard-interaction-track-${type.name}')),
            ),
          );
          expect(
            tester
                .getRect(
                  find.byKey(
                    ValueKey('dashboard-interaction-count-${type.name}'),
                  ),
                )
                .right,
            closeTo(panelRect.right - 16.w, 0.5),
          );
        }
        for (final rect in interactionTrackRects.skip(1)) {
          expect(rect.left, closeTo(interactionTrackRects.first.left, 0.01));
          expect(rect.width, closeTo(interactionTrackRects.first.width, 0.5));
        }
        final iconAssets = {
          DashboardInteractionFilter.likes: '03_heart.png',
          DashboardInteractionFilter.comments: '04_comment.png',
          DashboardInteractionFilter.reposts: '05_repost.png',
          DashboardInteractionFilter.shares: '06_send.png',
          DashboardInteractionFilter.saves: '07_bookmark.png',
        };
        for (final filter in DashboardInteractionFilter.values) {
          final chip = find.byKey(
            ValueKey('dashboard-interaction-filter-${filter.name}'),
          );
          await tester.ensureVisible(chip);
          expect(tester.getSize(chip).height, greaterThanOrEqualTo(48));
          expect(_within(panel, filter.label), findsOneWidget);
          if (iconAssets.containsKey(filter)) {
            final image = tester.widget<Image>(
              find.descendant(of: chip, matching: find.byType(Image)),
            );
            expect(
              (image.image as AssetImage).assetName,
              'assets/images/reels_screen/${iconAssets[filter]}',
            );
            expect(image.color, const Color(0xFF171717));
            expect(image.colorBlendMode, BlendMode.srcIn);
            expect(image.fit, BoxFit.contain);
          } else {
            expect(
              find.descendant(of: chip, matching: find.byType(Image)),
              findsNothing,
            );
          }
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Interaction filters scroll, select exclusively, and persist after period changes',
    (tester) async {
      await _pumpDashboard(tester);
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();

      final page = find.byKey(const PageStorageKey('dashboard-performance'));
      final strip = find.byKey(
        const ValueKey('dashboard-interaction-filter-strip'),
      );
      final interactionsHeading = _within(
        find.byKey(const ValueKey('dashboard-content-type-panel')),
        'Interactions by content type',
      );
      await _scrollUntilFound(tester, page, interactionsHeading);
      await tester.ensureVisible(interactionsHeading);
      final pageScrollable = find
          .descendant(
            of: page,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Scrollable &&
                  widget.axisDirection == AxisDirection.down,
            ),
          )
          .first;
      final pagePosition = tester
          .state<ScrollableState>(pageScrollable)
          .position;
      pagePosition.jumpTo(pagePosition.maxScrollExtent);
      await tester.pumpAndSettle();

      final provider = Provider.of<DashboardSummaryProvider>(
        tester.element(page),
        listen: false,
      );
      expect(
        provider.selectedInteractionFilter,
        DashboardInteractionFilter.all,
      );
      final reelsInteractionCount = find.byKey(
        const ValueKey('dashboard-interaction-count-reels'),
      );
      final storiesInteractionCount = find.byKey(
        const ValueKey('dashboard-interaction-count-stories'),
      );
      final profileVisitsCount = find.byKey(
        const ValueKey('dashboard-profile-activity-count-profile-visits'),
      );
      final bioLinkTapsCount = find.byKey(
        const ValueKey('dashboard-profile-activity-count-bio-link-taps'),
      );
      expect(tester.widget<Text>(reelsInteractionCount).data, '106K');
      expect(tester.widget<Text>(storiesInteractionCount).data, '1');
      expect(tester.widget<Text>(profileVisitsCount).data, '73');
      expect(tester.widget<Text>(bioLinkTapsCount).data, '0');
      expect(
        tester.widget<Text>(reelsInteractionCount).semanticsLabel,
        '106,000 interactions for Reels',
      );
      expect(
        tester.widget<Text>(storiesInteractionCount).semanticsLabel,
        '1 interaction for Stories',
      );
      final reelsTrack = find.byKey(
        const ValueKey('dashboard-interaction-track-reels'),
      );
      final storiesTrack = find.byKey(
        const ValueKey('dashboard-interaction-track-stories'),
      );
      final storiesFollowerSegment = find.byKey(
        const ValueKey('dashboard-interaction-followers-stories'),
      );
      expect(
        tester.getRect(storiesFollowerSegment).width,
        greaterThanOrEqualTo(1),
      );
      expect(
        tester.getRect(storiesFollowerSegment).width,
        lessThan(tester.getRect(storiesTrack).width),
      );
      expect(
        tester
            .getRect(
              find.byKey(
                const ValueKey('dashboard-interaction-followers-reels'),
              ),
            )
            .width,
        closeTo(tester.getRect(reelsTrack).width * 105000 / 106000, 0.5),
      );
      final scrollable = find.descendant(
        of: strip,
        matching: find.byType(Scrollable),
      );
      final scrollState = tester.state<ScrollableState>(scrollable);
      await tester.drag(strip, const Offset(-260, 0));
      await tester.pumpAndSettle();
      expect(scrollState.position.pixels, greaterThan(0));
      expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 1);
      final savesChip = find.byKey(
        const ValueKey('dashboard-interaction-filter-saves'),
      );
      await tester.ensureVisible(savesChip);
      final savesRect = tester.getRect(savesChip);
      final stripRect = tester.getRect(strip);
      expect(savesRect.left, greaterThanOrEqualTo(stripRect.left - 0.5));
      expect(savesRect.right, lessThanOrEqualTo(stripRect.right + 0.5));

      const displayedReelsCounts = {
        DashboardInteractionFilter.all: '106K',
        DashboardInteractionFilter.likes: '51.8K',
        DashboardInteractionFilter.comments: '4.6K',
        DashboardInteractionFilter.reposts: '1.3K',
        DashboardInteractionFilter.shares: '5.8K',
        DashboardInteractionFilter.saves: '3.4K',
      };
      for (final filter in DashboardInteractionFilter.values) {
        final chip = find.byKey(
          ValueKey('dashboard-interaction-filter-${filter.name}'),
        );
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(provider.selectedInteractionFilter, filter);
        expect(
          tester.widget<Text>(reelsInteractionCount).data,
          displayedReelsCounts[filter],
        );
        expect(tester.widget<Text>(profileVisitsCount).data, '73');
        expect(tester.widget<Text>(bioLinkTapsCount).data, '0');
        expect(tester.widget<Semantics>(chip).properties.selected, isTrue);
        for (final other in DashboardInteractionFilter.values.where(
          (candidate) => candidate != filter,
        )) {
          final otherChip = find.byKey(
            ValueKey('dashboard-interaction-filter-${other.name}'),
          );
          expect(
            tester.widget<Semantics>(otherChip).properties.selected,
            isFalse,
          );
        }
      }

      await tester.drag(page, const Offset(0, 1200));
      await tester.pumpAndSettle();
      final periodSelector = find.byKey(
        const ValueKey('dashboard-performance-period-selector'),
      );
      await tester.ensureVisible(periodSelector);
      await tester.tap(periodSelector);
      await tester.pumpAndSettle();
      await tester.tap(find.text('7 days'));
      await tester.pumpAndSettle();
      expect(provider.period, DashboardSummaryPeriod.sevenDays);
      expect(tester.widget<Text>(profileVisitsCount).data, '17');
      expect(tester.widget<Text>(bioLinkTapsCount).data, '0');
      expect(
        provider.selectedInteractionFilter,
        DashboardInteractionFilter.saves,
      );
      expect(tester.widget<Text>(reelsInteractionCount).data, '690');
      expect(
        tester
            .widget<Semantics>(
              find.byKey(const ValueKey('dashboard-interaction-filter-saves')),
            )
            .properties
            .selected,
        isTrue,
      );
      expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 1);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (320.0, 2.0),
    (390.0, 2.0),
  ]) {
    testWidgets(
      'Profile activity at ${width.toInt()}dp and ${(scale * 100).toInt()}% text',
      (tester) async {
        await _pumpDashboard(tester, width: width, textScale: scale);
        await tester.tap(find.text('Performance'));
        await tester.pumpAndSettle();

        final page = find.byKey(const PageStorageKey('dashboard-performance'));
        final panel = find.byKey(
          const ValueKey('dashboard-content-type-panel'),
        );
        final heading = _within(panel, 'Profile activity');
        await _scrollUntilFound(tester, page, heading);
        await tester.ensureVisible(heading);

        final viewsHeading = _within(panel, 'Views by content type');
        expect(heading, findsOneWidget);
        expect(
          tester.getRect(heading).left,
          closeTo(tester.getRect(viewsHeading).left, 0.5),
        );
        expect(_within(panel, 'Sample data'), findsNothing);
        expect(find.text('Demo analytics'), findsOneWidget);
        expect(tester.widget<Text>(heading).style?.fontFamily, 'Roboto');

        final infoSlot = find.byKey(
          const ValueKey('dashboard-profile-activity-info-slot'),
        );
        expect(tester.getSize(infoSlot), const Size(48, 48));
        final infoImage = tester.widget<Image>(
          find.descendant(of: infoSlot, matching: find.byType(Image)),
        );
        expect(infoImage.color, const Color(0xFF171717));
        expect(
          (infoImage.image as AssetImage).assetName,
          'assets/images/reels_screen/White Information Icon Circle.png',
        );

        for (final (row, label, value, asset) in [
          (
            'profile-visits',
            'Profile visits',
            '73',
            'assets/images/reels_screen/Profile Icon (1).png',
          ),
          (
            'bio-link-taps',
            'Bio link taps',
            '0',
            'assets/images/reels_screen/External Link Icon.png',
          ),
        ]) {
          final rowFinder = find.byKey(
            ValueKey('dashboard-profile-activity-$row'),
          );
          final circle = find.byKey(
            ValueKey('dashboard-profile-activity-icon-circle-$row'),
          );
          final iconFinder = find.byKey(
            ValueKey('dashboard-profile-activity-icon-$row'),
          );
          final count = find.byKey(
            ValueKey('dashboard-profile-activity-count-$row'),
          );
          expect(_within(rowFinder, label), findsOneWidget);
          expect(tester.getSize(circle), const Size(48, 48));
          final image = tester.widget<Image>(iconFinder);
          expect((image.image as AssetImage).assetName, asset);
          expect(image.fit, BoxFit.contain);
          expect(image.width, 32);
          expect(image.height, 32);
          expect(image.color, isNull);
          expect(image.colorBlendMode, isNull);
          expect(tester.widget<Text>(count).data, value);
          expect(tester.widget<Text>(count).style?.fontFamily, 'Roboto');
          await tester.ensureVisible(rowFinder);
        }

        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Profile activity follows date range and shows zero or missing counts',
    (tester) async {
      await _pumpDashboard(tester);
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();

      final page = find.byKey(const PageStorageKey('dashboard-performance'));
      final panel = find.byKey(const ValueKey('dashboard-content-type-panel'));
      final heading = _within(panel, 'Profile activity');
      await _scrollUntilFound(tester, page, heading);
      await tester.ensureVisible(heading);

      final visits = find.byKey(
        const ValueKey('dashboard-profile-activity-count-profile-visits'),
      );
      final taps = find.byKey(
        const ValueKey('dashboard-profile-activity-count-bio-link-taps'),
      );
      expect(tester.widget<Text>(visits).data, '73');
      expect(tester.widget<Text>(taps).data, '0');

      final periodSelector = find.byKey(
        const ValueKey('dashboard-performance-period-selector'),
      );
      await tester.ensureVisible(periodSelector);
      await tester.tap(periodSelector);
      await tester.pumpAndSettle();
      await tester.tap(find.text('7 days'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(heading);
      expect(tester.widget<Text>(visits).data, '17');
      expect(tester.widget<Text>(taps).data, '0');

      final repository = DashboardSummaryRepository({
        DashboardSummaryPeriod.thirtyDays: const DashboardSummary(
          profileVisits: 0,
          isSample: false,
        ),
      });
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await _pumpDashboard(tester, repository: repository);
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();
      final missingDataPanel = find.byKey(
        const ValueKey('dashboard-content-type-panel'),
      );
      final missingDataHeading = _within(missingDataPanel, 'Profile activity');
      final missingDataPage = find.byKey(
        const PageStorageKey('dashboard-performance'),
      );
      await _scrollUntilFound(tester, missingDataPage, missingDataHeading);
      await tester.ensureVisible(missingDataHeading);

      final zeroCount = find.byKey(
        const ValueKey('dashboard-profile-activity-count-profile-visits'),
      );
      final missingCount = find.byKey(
        const ValueKey('dashboard-profile-activity-count-bio-link-taps'),
      );
      expect(tester.widget<Text>(zeroCount).data, '0');
      expect(tester.widget<Text>(missingCount).data, '—');
      expect(tester.widget<Text>(zeroCount).semanticsLabel, '0 Profile visits');
      expect(
        tester.widget<Text>(missingCount).semanticsLabel,
        'Bio link taps unavailable',
      );
      expect(_within(missingDataPanel, 'Sample data'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Content type bars update on reporting period and show unavailable data',
    (tester) async {
      const period = DashboardSummaryPeriod.thirtyDays;
      final repository = DashboardSummaryRepository({
        period: const DashboardSummary(
          isSample: false,
          contentTypeViews: {
            DashboardContentType.reels: DashboardContentTypeViews(
              followers: 0,
              nonFollowers: 0,
            ),
            DashboardContentType.stories: DashboardContentTypeViews(
              followers: 5,
            ),
          },
        ),
      });
      await _pumpDashboard(tester, repository: repository);
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();

      final page = find.byKey(const PageStorageKey('dashboard-performance'));
      final panel = find.byKey(const ValueKey('dashboard-content-type-panel'));
      await _scrollUntilFound(tester, page, panel);
      await tester.ensureVisible(panel);
      expect(_within(panel, '0'), findsOneWidget);
      expect(_within(panel, '—'), findsNWidgets(9));
      final storiesCount = tester.widget<Text>(
        find.byKey(const ValueKey('dashboard-content-type-count-stories')),
      );
      expect(storiesCount.semanticsLabel, 'Stories views unavailable');
      expect(find.text('Sample data'), findsNothing);
      final reelsTrack = find.byKey(
        const ValueKey('dashboard-content-type-track-reels'),
      );
      expect(
        find.byKey(const ValueKey('dashboard-content-type-followers-reels')),
        findsNothing,
      );
      expect(
        find.byKey(
          const ValueKey('dashboard-content-type-non-followers-reels'),
        ),
        findsNothing,
      );
      expect(tester.getSize(reelsTrack).height, greaterThan(0));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Interaction breakdown handles tiny, zero, and unavailable splits',
    (tester) async {
      const all = DashboardInteractionFilter.all;
      const zeroCounts = {
        DashboardContentType.reels: DashboardContentTypeInteractionCounts(
          total: 0,
          followers: 0,
          nonFollowers: 0,
        ),
        DashboardContentType.stories: DashboardContentTypeInteractionCounts(
          total: 0,
          followers: 0,
          nonFollowers: 0,
        ),
        DashboardContentType.posts: DashboardContentTypeInteractionCounts(
          total: 0,
          followers: 0,
          nonFollowers: 0,
        ),
        DashboardContentType.liveVideos: DashboardContentTypeInteractionCounts(
          total: 0,
          followers: 0,
          nonFollowers: 0,
        ),
      };
      final repository = DashboardSummaryRepository({
        DashboardSummaryPeriod.thirtyDays: DashboardSummary(
          interactionsByContentType: {
            all: {
              DashboardContentType.reels:
                  const DashboardContentTypeInteractionCounts(
                    total: 106000,
                    followers: 105000,
                    nonFollowers: 1000,
                  ),
              DashboardContentType.stories:
                  const DashboardContentTypeInteractionCounts(
                    total: 1,
                    followers: 1,
                    nonFollowers: 0,
                  ),
              DashboardContentType.posts:
                  const DashboardContentTypeInteractionCounts(
                    total: 0,
                    followers: 0,
                    nonFollowers: 0,
                  ),
              DashboardContentType.liveVideos:
                  const DashboardContentTypeInteractionCounts(
                    total: 0,
                    followers: 0,
                    nonFollowers: 0,
                  ),
            },
          },
        ),
        DashboardSummaryPeriod.sevenDays: DashboardSummary(
          interactionsByContentType: {all: zeroCounts},
        ),
        DashboardSummaryPeriod.ninetyDays: DashboardSummary(
          interactionsByContentType: {
            all: const {
              DashboardContentType.reels: DashboardContentTypeInteractionCounts(
                total: 4200,
              ),
            },
          },
        ),
      });
      await _pumpDashboard(tester, repository: repository);
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();

      final page = find.byKey(const PageStorageKey('dashboard-performance'));
      final provider = Provider.of<DashboardSummaryProvider>(
        tester.element(page),
        listen: false,
      );
      final panel = find.byKey(const ValueKey('dashboard-content-type-panel'));
      final reelsCount = find.byKey(
        const ValueKey('dashboard-interaction-count-reels'),
      );
      final reelsTrack = find.byKey(
        const ValueKey('dashboard-interaction-track-reels'),
      );
      await _scrollUntilFound(tester, page, reelsCount);
      expect(tester.widget<Text>(reelsCount).data, '106K');
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('dashboard-interaction-count-stories')),
            )
            .data,
        '1',
      );
      final storiesFollower = tester.getRect(
        find.byKey(const ValueKey('dashboard-interaction-followers-stories')),
      );
      expect(storiesFollower.width, greaterThanOrEqualTo(1));

      provider.selectPeriod(DashboardSummaryPeriod.sevenDays);
      await tester.pumpAndSettle();
      for (final type in DashboardContentType.values) {
        expect(
          tester
              .widget<Text>(
                find.byKey(
                  ValueKey('dashboard-interaction-count-${type.name}'),
                ),
              )
              .data,
          '0',
        );
        expect(
          find.byKey(ValueKey('dashboard-interaction-followers-${type.name}')),
          findsNothing,
        );
        expect(
          find.byKey(
            ValueKey('dashboard-interaction-non-followers-${type.name}'),
          ),
          findsNothing,
        );
      }

      provider.selectPeriod(DashboardSummaryPeriod.ninetyDays);
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(reelsCount).data, '4.2K');
      expect(
        tester.widget<Text>(reelsCount).semanticsLabel,
        '4,200 interactions for Reels; audience split unavailable',
      );
      final neutralFill = find.byKey(
        const ValueKey('dashboard-interaction-neutral-reels'),
      );
      expect(neutralFill, findsOneWidget);
      expect(
        tester.getSize(neutralFill).width,
        closeTo(tester.getSize(reelsTrack).width, 0.5),
      );
      expect(
        tester
            .widget<ColoredBox>(
              find.descendant(
                of: neutralFill,
                matching: find.byType(ColoredBox),
              ),
            )
            .color,
        const Color(0xFF9A9AA3),
      );
      expect(find.descendant(of: page, matching: panel), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Content type bars update when the period changes', (
    tester,
  ) async {
    await _pumpDashboard(tester);
    await tester.tap(find.text('Performance'));
    await tester.pumpAndSettle();

    final panel = find.byKey(const ValueKey('dashboard-content-type-panel'));
    final page = find.byKey(const PageStorageKey('dashboard-performance'));
    await _scrollUntilFound(tester, page, panel);
    await tester.ensureVisible(panel);
    expect(_within(panel, '918'), findsOneWidget);

    final periodSelector = find.byKey(
      const ValueKey('dashboard-performance-period-selector'),
    );
    await tester.ensureVisible(periodSelector);
    await tester.tap(periodSelector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 days'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(panel);
    expect(_within(panel, '521'), findsOneWidget);
    expect(_within(panel, '132'), findsOneWidget);
    expect(_within(panel, '0'), findsNWidgets(5));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Performance metric strip keeps horizontal and page gestures distinct',
    (tester) async {
      await _pumpDashboard(tester);
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();

      final strip = find.byKey(
        const ValueKey('dashboard-performance-metric-selector'),
      );
      final stripScrollable = find.descendant(
        of: strip,
        matching: find.byType(Scrollable),
      );
      final stripState = tester.state<ScrollableState>(stripScrollable);
      await tester.drag(strip, const Offset(-240, 0));
      await tester.pumpAndSettle();
      expect(stripState.position.pixels, greaterThan(0));
      expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 1);

      final chart = find.descendant(
        of: find.byKey(const PageStorageKey('dashboard-performance')),
        matching: find.byType(ReelViewsChart),
      );
      await tester.ensureVisible(chart);
      final plot = find.descendant(
        of: chart,
        matching: find.byKey(const ValueKey('reel-views-plot')),
      );
      await tester.fling(plot, const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 2);

      await _pumpDashboard(tester, width: 320, height: 390, textScale: 2);
      await tester.tap(find.text('Performance'));
      await tester.pumpAndSettle();
      final page = find.byKey(const PageStorageKey('dashboard-performance'));
      final verticalScrollable = find.descendant(
        of: page,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      final verticalState = tester.state<ScrollableState>(verticalScrollable);
      final narrowStrip = find.byKey(
        const ValueKey('dashboard-performance-metric-selector'),
      );
      final visibleStripRect = tester
          .getRect(narrowStrip)
          .intersect(const Rect.fromLTWH(0, 0, 320, 390));
      expect(visibleStripRect.height, greaterThan(0));
      await tester.dragFrom(visibleStripRect.center, const Offset(0, -180));
      await tester.pumpAndSettle();
      expect(verticalState.position.pixels, greaterThan(0));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Missing summary values and trend show unavailable states', (
    tester,
  ) async {
    const period = DashboardSummaryPeriod.thirtyDays;
    final repository = DashboardSummaryRepository({
      period: const DashboardSummary(viewsTrend: [], isSample: false),
    });
    await _pumpDashboard(tester, repository: repository);

    final home = find.byType(DashboardHomePage);
    expect(_within(home, '—'), findsNWidgets(3));
    expect(_within(home, 'Views trend data unavailable'), findsOneWidget);
    expect(_within(home, 'Sample metrics'), findsNothing);
    expect(_within(home, 'vs.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Recorded zero values remain distinct from missing values', (
    tester,
  ) async {
    const period = DashboardSummaryPeriod.thirtyDays;
    final repository = DashboardSummaryRepository({
      period: const DashboardSummary(
        views: 0,
        followers: 0,
        netFollowers: 0,
        isSample: false,
      ),
    });
    await _pumpDashboard(tester, repository: repository);

    final home = find.byType(DashboardHomePage);
    expect(_within(home, '0'), findsNWidgets(3));
    expect(_within(home, '—'), findsNothing);
    expect(_within(home, 'vs.'), findsNothing);
    expect(_within(home, 'Views trend data unavailable'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Finder _within(Finder parent, String text) =>
    find.descendant(of: parent, matching: find.text(text));

Future<void> _scrollUntilFound(
  WidgetTester tester,
  Finder scrollable,
  Finder target,
) async {
  for (var attempt = 0; attempt < 8 && target.evaluate().isEmpty; attempt++) {
    await tester.drag(scrollable, const Offset(0, -400));
    await tester.pumpAndSettle();
  }
  expect(target, findsOneWidget);
}

Future<void> _pumpDashboard(
  WidgetTester tester, {
  DashboardSummaryRepository? repository,
  double width = 390,
  double height = 844,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, _) =>
          MaterialApp(home: DashboardScreen(summaryRepository: repository)),
    ),
  );
  await tester.pumpAndSettle();
}
