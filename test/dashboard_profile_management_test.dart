import 'dart:convert';
import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Core/app.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Repository/profile_reels_repository.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/View/Dashboard/dashboard_screen.dart';
import 'package:instagram/View/Profile/widgets/profile_dashboard_card.dart';
import 'package:instagram/View/Reels/reel_insights_screen.dart';
import 'package:instagram/View/Reels/reel_viewer_screen.dart';
import 'package:instagram/View/Settings/profile_editor_screen.dart';
import 'package:instagram/View/Settings/profile_settings_screen.dart';
import 'package:instagram/View/Settings/reel_analytics_editor_screen.dart';
import 'package:instagram/View_Model/provider/profile_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _FailingStorage implements ProfileStorage {
  @override
  Future<String?> readRaw() async => null;

  @override
  Future<void> writeRaw(String value) async {
    throw StateError('Simulated write failure');
  }
}

void main() {
  testWidgets(
    'Create, reopen, edit, cancel delete, confirm delete, and empty state after restart',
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
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('+ Create'), findsOneWidget);

      // Create a second profile from blank form.
      await tester.tap(find.byKey(const ValueKey('create-profile-button')));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileEditorScreen), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('field-username')),
        'secondcreator',
      );
      await tester.enterText(
        find.byKey(const ValueKey('field-display-name')),
        'Second Creator',
      );
      await tester.enterText(find.byKey(const ValueKey('field-posts')), '10');
      await tester.enterText(
        find.byKey(const ValueKey('field-followers')),
        '500',
      );
      await tester.enterText(
        find.byKey(const ValueKey('field-following')),
        '20',
      );
      await tester.enterText(
        find.byKey(const ValueKey('field-bio')),
        'Second bio',
      );
      await tester.enterText(
        find.byKey(const ValueKey('field-hashtags')),
        '#second',
      );
      await tester.enterText(
        find.byKey(const ValueKey('field-views-30d')),
        '420000',
      );

      await tester.tap(find.byKey(const ValueKey('save-profile-button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProfileSettingsScreen), findsOneWidget);
      expect(find.text('Second Creator'), findsOneWidget);
      expect(find.text('@secondcreator'), findsOneWidget);

      final provider = tester
          .element(find.byType(ProfileSettingsScreen))
          .read<ProfileProvider>();
      expect(provider.profiles.length, 2);
      final createdId = provider.profiles.last.id;
      expect(createdId, isNot(ProfileRecord.defaultId));

      // Reopen and edit the newly created profile.
      await tester.tap(find.byKey(ValueKey('profile-card-$createdId')));
      await tester.pumpAndSettle();
      expect(find.text('Second Creator'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('field-display-name')),
        'Second Updated',
      );
      await tester.tap(find.byKey(const ValueKey('save-profile-button')));
      await tester.pumpAndSettle();
      expect(find.text('Second Updated'), findsOneWidget);

      // Tap Delete -> Cancel does not open editor and keeps profile.
      await tester.tap(find.byKey(ValueKey('delete-profile-$createdId')));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileEditorScreen), findsNothing);
      expect(find.text('Delete Second Updated?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('cancel-delete-button')));
      await tester.pumpAndSettle();
      expect(find.text('Second Updated'), findsOneWidget);

      // Confirm Delete on active profile switches back to default profile.
      await tester.tap(find.byKey(ValueKey('delete-profile-$createdId')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-delete-button')));
      await tester.pumpAndSettle();
      expect(find.text('Second Updated'), findsNothing);
      expect(provider.profiles.length, 1);
      expect(provider.activeProfileId, ProfileRecord.defaultId);

      // Delete the last remaining profile -> empty state + persists across restart.
      await tester.tap(
        find.byKey(const ValueKey('delete-profile-${ProfileRecord.defaultId}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-delete-button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('empty-profiles-state')),
        findsOneWidget,
      );

      // Simulate restart -> empty state remains (does not re-seed).
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('launch-dashboard-button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('empty-profiles-state')),
        findsOneWidget,
      );

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
      await tester.pumpAndSettle();
      expect(find.text('No profiles saved'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('Legacy single-profile v1 record survives migration', () async {
    final legacyJson = jsonEncode(<String, dynamic>{
      'username': 'legacyuser',
      'displayName': 'LEGACY CREATOR',
      'photoPath': 'assets/images/profile_screen/blue_mark.png',
      'postsCount': 9,
      'followersCount': 3200,
      'followingCount': 45,
      'bio': 'Migrated bio',
      'hashtags': '#migrated',
      'note': 'Legacy note',
      'viewsLast30Days': 750000,
      'isSampleMetrics': true,
    });
    SharedPreferences.setMockInitialValues({
      SharedPreferencesProfileStorage.legacyV1Key: legacyJson,
    });

    final repo = ProfileRepository();
    final state = await repo.loadState();
    expect(state.profiles.length, 1);
    final migrated = state.profiles.first;
    expect(migrated.id, ProfileRecord.defaultId);
    expect(migrated.username, 'legacyuser');
    expect(migrated.displayName, 'LEGACY CREATOR');
    expect(migrated.followersCount, 3200);
    expect(migrated.bio, 'Migrated bio');
    expect(migrated.hashtags, '#migrated');
    expect(migrated.viewsLast30Days, 750000);
    expect(migrated.reels.length, demoProfileReels.length);
  });

  testWidgets(
    'Picked photo saves to app-private storage and survives restart',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final tempRoot = Directory.systemTemp.createTempSync('ig_photo_test_');
      final gallerySource = File('${tempRoot.path}/picked_gallery.png')
        ..writeAsBytesSync(
          File('assets/images/profile_screen/blue_dot.png').readAsBytesSync(),
        );
      final appDocs = Directory('${tempRoot.path}/app_docs')..createSync();
      addTearDown(() async {
        PaintingBinding.instance.imageCache.clear();
        PaintingBinding.instance.imageCache.clearLiveImages();
        try {
          if (tempRoot.existsSync()) {
            tempRoot.deleteSync(recursive: true);
          }
        } catch (_) {
          // Ignore Windows file-lock cleanup errors in temp directory.
        }
      });

      final repo = ProfileRepository(
        appDocumentsDirectoryProvider: () async => appDocs,
      );

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => ProfileProvider(repository: repo)..load(),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, _) => MaterialApp(
              home: ProfileSettingsScreen(
                pickPhoto: () async => gallerySource.path,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('profile-card-${ProfileRecord.defaultId}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pick-photo-button')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('save-profile-button')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      final savedProfile = tester
          .element(find.byType(ProfileSettingsScreen))
          .read<ProfileProvider>()
          .activeProfile!;
      expect(savedProfile.photoPath, isNotNull);
      expect(savedProfile.photoPath, contains('profile_photos'));
      expect(File(savedProfile.photoPath!).existsSync(), isTrue);

      // Restart with a fresh MyApp reading SharedPreferences.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(MyApp(profileRepository: repo));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      final avatarImage = tester.widget<Image>(
        find.byWidgetPredicate(
          (w) => w is Image && w.semanticLabel == 'Profile photo',
        ),
      );
      expect(avatarImage.image, isA<FileImage>());
      expect(
        (avatarImage.image as FileImage).file.path,
        savedProfile.photoPath,
      );
    },
  );

  testWidgets(
    'Failed save keeps draft in editor and preserves committed data',
    (tester) async {
      final repo = ProfileRepository(storage: _FailingStorage());
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(MyApp(profileRepository: repo));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('launch-dashboard-button')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('profile-card-${ProfileRecord.defaultId}')),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('field-display-name')),
        'UNSAVED DRAFT',
      );
      await tester.tap(find.byKey(const ValueKey('save-profile-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('profile-save-error')), findsOneWidget);
      expect(find.text('UNSAVED DRAFT'), findsOneWidget);

      final provider = tester
          .element(find.byType(ProfileEditorScreen))
          .read<ProfileProvider>();
      expect(provider.activeProfile?.displayName, 'REGIT');
    },
  );

  testWidgets(
    'Editing Likes, Shares, Audience split, and Dated views updates Viewer, Dashboard Content, and both Insights routes while keeping Reel 2 isolated',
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
      await tester.tap(
        find.byKey(const ValueKey('profile-card-${ProfileRecord.defaultId}')),
      );
      await tester.pumpAndSettle();

      final firstReelFinder = find.byKey(
        const ValueKey('edit-reel-big-buck-bunny-trailer'),
      );
      await tester.ensureVisible(firstReelFinder);
      await tester.pumpAndSettle();
      await tester.tap(firstReelFinder);
      await tester.pumpAndSettle();

      final editAnalyticsBtn = find.byKey(
        const ValueKey('add-reel-advanced-analytics-button'),
      );
      await tester.ensureVisible(editAnalyticsBtn);
      await tester.pumpAndSettle();
      await tester.tap(editAnalyticsBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ReelAnalyticsEditorScreen), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('reel-field-likes')),
        '9999',
      );
      await tester.enterText(
        find.byKey(const ValueKey('reel-field-shares')),
        '4444',
      );
      final audienceFollowers = find.byKey(
        const ValueKey('reel-field-audience-followers'),
      );
      await tester.ensureVisible(audienceFollowers);
      await tester.pumpAndSettle();
      await tester.enterText(audienceFollowers, '75');
      await tester.enterText(
        find.byKey(const ValueKey('reel-field-audience-nonfollowers')),
        '25',
      );

      final datedAllZero = find.byKey(const ValueKey('dated-view-all-0'));
      await tester.ensureVisible(datedAllZero);
      await tester.pumpAndSettle();
      await tester.enterText(datedAllZero, '50000');

      await tester.tap(
        find.byKey(const ValueKey('save-reel-analytics-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save-reel-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save-profile-button')));
      await tester.pumpAndSettle();

      // Return to StartScreen and open Instagram preview.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('launch-instagram-button')));
      await tester.pumpAndSettle();

      // Open Reel 1 Viewer.
      final reel1Tile = find.byKey(const ValueKey('big-buck-bunny-trailer'));
      await tester.ensureVisible(reel1Tile);
      await tester.pumpAndSettle();
      await tester.tap(reel1Tile);
      await tester.pumpAndSettle();

      expect(find.byType(ReelViewerScreen), findsOneWidget);
      expect(find.text('9,999'), findsOneWidget);
      expect(find.text('4,444'), findsOneWidget);

      // Open Reel Insights from Viewer.
      await tester.tap(find.byTooltip('Reel insights'));
      await tester.pumpAndSettle();
      expect(find.byType(ReelInsightsScreen), findsOneWidget);
      expect(find.text('10K'), findsOneWidget);
      expect(find.text('4.4K'), findsOneWidget);

      await tester.tap(find.text('Engagement'));
      await tester.pumpAndSettle();
      expect(find.text('9,999'), findsOneWidget);
      expect(find.text('4,444'), findsOneWidget);

      await tester.tap(find.text('Audience'));
      await tester.pumpAndSettle();
      expect(find.text('75.0%'), findsOneWidget);
      expect(find.text('25.0%'), findsOneWidget);

      // Back to Viewer -> Back to Profile -> Verify Reel 2 retains its own values.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      final reel2Tile = find.byKey(const ValueKey('sintel-trailer'));
      await tester.ensureVisible(reel2Tile);
      await tester.pumpAndSettle();
      await tester.tap(reel2Tile);
      await tester.pumpAndSettle();
      expect(find.text('10,482'), findsOneWidget);
      expect(find.text('2,716'), findsOneWidget);

      // Back to Profile -> Open Dashboard Content -> Open Insights from Dashboard.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      final dashboardCard = find.byType(ProfileDashboardCard);
      await tester.ensureVisible(dashboardCard);
      await tester.pumpAndSettle();
      await tester.tap(dashboardCard);
      await tester.pumpAndSettle();

      expect(find.byType(DashboardScreen), findsOneWidget);
      await tester.tap(find.text('Content'));
      await tester.pumpAndSettle();

      final contentRow1 = find.byKey(
        const ValueKey('dashboard-content-reel-row-big-buck-bunny-trailer'),
      );
      expect(
        find.descendant(of: contentRow1, matching: find.text('10K')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: contentRow1, matching: find.text('4.4K')),
        findsOneWidget,
      );

      await tester.tap(contentRow1);
      await tester.pumpAndSettle();
      expect(find.byType(ReelInsightsScreen), findsOneWidget);
      expect(find.text('10K'), findsOneWidget);
      expect(find.text('4.4K'), findsOneWidget);
      await tester.tap(find.text('Engagement'));
      await tester.pumpAndSettle();
      expect(find.text('9,999'), findsOneWidget);
      expect(find.text('4,444'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final width in [320.0, 390.0]) {
    testWidgets(
      'Editor screens fit at ${width.toInt()}dp with 2.0x text and keyboard open',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetViewInsets);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('launch-dashboard-button')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(
          find.byKey(const ValueKey('profile-card-${ProfileRecord.defaultId}')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ProfileEditorScreen), findsOneWidget);
        expect(tester.takeException(), isNull);

        final firstReel = find.byKey(
          const ValueKey('edit-reel-big-buck-bunny-trailer'),
        );
        await tester.ensureVisible(firstReel);
        await tester.pumpAndSettle();
        await tester.tap(firstReel);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final editAnalyticsBtn = find.byKey(
          const ValueKey('add-reel-advanced-analytics-button'),
        );
        await tester.ensureVisible(editAnalyticsBtn);
        await tester.pumpAndSettle();
        await tester.tap(editAnalyticsBtn);
        await tester.pumpAndSettle();
        expect(find.byType(ReelAnalyticsEditorScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
