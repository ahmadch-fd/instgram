import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Core/app.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/View/Profile/profile_screen.dart';
import 'package:instagram/View/Settings/profile_settings_screen.dart';
import 'package:instagram/View/Start/start_screen.dart';
import 'package:instagram/View_Model/provider/profile_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _FailingProfileStorage implements ProfileStorage {
  @override
  Future<String?> readRaw() async => null;

  @override
  Future<void> writeRaw(String value) async {
    throw StateError('Simulated storage write failure');
  }
}

void main() {
  for (final width in [320.0, 390.0]) {
    testWidgets(
      'StartScreen opens Instagram and Dashboard routes and returns at ${width.toInt()}dp',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();

        expect(find.byType(StartScreen), findsOneWidget);
        expect(find.text('Instagram'), findsOneWidget);
        expect(find.text('Dashboard'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
        await tester.pumpAndSettle();
        expect(find.byType(ProfileScreen), findsOneWidget);
        expect(find.text('regitmatrix'), findsOneWidget);
        expect(find.text('REGIT'), findsOneWidget);
        expect(find.text('No analytics available'), findsOneWidget);
        expect(find.text('1.9M views in the last 30 days.'), findsNothing);
        expect(find.text('Demo analytics'), findsNothing);
        expect(find.text('Sample metrics'), findsNothing);
        expect(find.text('Sample reels'), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(StartScreen), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('launch-dashboard-button')));
        await tester.pumpAndSettle();
        expect(find.byType(ProfileSettingsScreen), findsOneWidget);
        expect(find.text('Profile settings'), findsOneWidget);
        expect(find.text('@regitmatrix'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byType(StartScreen), findsOneWidget);
      },
    );
  }

  testWidgets(
    'Shared saveProfile updates preview immediately and persists across restart',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('launch-dashboard-button')));
      await tester.pumpAndSettle();
      final settingsProvider = tester
          .element(find.byType(ProfileSettingsScreen))
          .read<ProfileProvider>();

      final updated = settingsProvider.profile.copyWith(
        username: 'creatorhub',
        displayName: 'CREATOR HUB',
        photoPath: 'assets/images/profile_screen/blue_mark.png',
        postsCount: 18,
        followersCount: 12450,
        followingCount: 95,
        bio: 'Building daily Flutter reels',
        hashtags: '#flutter #reels',
        viewsLast30Days: 2500000,
        isSampleMetrics: false,
      );

      final saved = await settingsProvider.saveProfile(updated);
      expect(saved, isTrue);
      await tester.pumpAndSettle();

      expect(find.text('CREATOR HUB'), findsOneWidget);
      expect(find.text('@creatorhub'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
      await tester.pumpAndSettle();

      expect(find.text('creatorhub'), findsOneWidget);
      expect(find.text('CREATOR HUB'), findsOneWidget);
      expect(find.text('18'), findsOneWidget);
      expect(find.text('12,450'), findsOneWidget);
      expect(find.text('95'), findsOneWidget);
      expect(find.text('Building daily Flutter reels'), findsOneWidget);
      expect(find.text('#flutter #reels'), findsOneWidget);
      expect(find.text('2.5M views in the last 30 days.'), findsOneWidget);
      expect(find.text('Demo analytics'), findsNothing);
      expect(find.text('Sample metrics'), findsNothing);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.semanticLabel == 'Profile photo' &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'assets/images/profile_screen/blue_mark.png',
        ),
        findsOneWidget,
      );

      // Simulate app restart with a fresh widget tree reading SharedPreferences.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
      await tester.pumpAndSettle();

      expect(find.text('creatorhub'), findsOneWidget);
      expect(find.text('CREATOR HUB'), findsOneWidget);
      expect(find.text('12,450'), findsOneWidget);
      expect(find.text('Building daily Flutter reels'), findsOneWidget);
      expect(find.text('#flutter #reels'), findsOneWidget);
      expect(find.text('2.5M views in the last 30 days.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Failed saveProfile leaves the last saved profile visible', (
    tester,
  ) async {
    final repository = ProfileRepository(storage: _FailingProfileStorage());
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(MyApp(profileRepository: repository));
    await tester.pumpAndSettle();

    final provider = tester
        .element(find.byType(StartScreen))
        .read<ProfileProvider>();
    final original = provider.profile;

    final ok = await provider.saveProfile(
      original.copyWith(username: 'should_not_appear', displayName: 'FAILED'),
    );
    expect(ok, isFalse);
    expect(provider.profile, equals(original));
    expect(provider.lastError, isNotNull);

    await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
    await tester.pumpAndSettle();

    expect(find.text(original.username), findsOneWidget);
    expect(find.text(original.displayName), findsOneWidget);
    expect(find.text('should_not_appear'), findsNothing);
    expect(find.text('FAILED'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
