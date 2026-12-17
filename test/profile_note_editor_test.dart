import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram/Models/profile_record.dart';
import 'package:instagram/Repository/profile_repository.dart';
import 'package:instagram/View/Profile/profile_screen.dart';
import 'package:instagram/View/Profile/widgets/profile_avatar.dart';
import 'package:instagram/View/Settings/profile_editor_screen.dart';
import 'package:instagram/View_Model/provider/profile_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'Profile note field prefills, trims, updates only edited profile, hides bubble when cleared, and persists across restart',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});

      final repo = ProfileRepository();
      final provider = ProfileProvider(repository: repo);

      const profileA = ProfileRecord(
        id: 'profile-a',
        username: 'creator_a',
        displayName: 'Creator A',
        postsCount: 2,
        followersCount: 100,
        followingCount: 10,
        bio: 'Bio A',
        hashtags: '#a',
        note: 'Initial note',
        isSampleMetrics: false,
      );
      const profileB = ProfileRecord(
        id: 'profile-b',
        username: 'creator_b',
        displayName: 'Creator B',
        postsCount: 1,
        followersCount: 50,
        followingCount: 5,
        bio: 'Bio B',
        hashtags: '#b',
        note: 'Keep B note',
        isSampleMetrics: false,
      );

      await provider.saveProfile(profileB, makeActive: false);
      await provider.saveProfile(profileA, makeActive: true);

      Widget wrap(ProfileProvider p, Widget child) =>
          ChangeNotifierProvider<ProfileProvider>.value(
            value: p,
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              minTextAdapt: true,
              splitScreenMode: true,
              ensureScreenSize: true,
              builder: (_, _) => MaterialApp(key: UniqueKey(), home: child),
            ),
          );

      // 1) Prefills existing note, trims whitespace on save, and leaves profileB untouched.
      await tester.pumpWidget(
        wrap(provider, const ProfileEditorScreen(existingProfile: profileA)),
      );
      await tester.pumpAndSettle();

      final noteField = find.byKey(const ValueKey('field-profile-note'));
      expect(noteField, findsOneWidget);
      expect(find.text('Initial note'), findsOneWidget);

      await tester.enterText(noteField, '  Updated QA note  ');
      await tester.tap(find.byKey(const ValueKey('save-profile-button')));
      await tester.pumpAndSettle();

      expect(provider.activeProfile!.note, 'Updated QA note');
      expect(
        provider.profiles.firstWhere((p) => p.id == 'profile-b').note,
        'Keep B note',
      );

      // Simulate restart with a fresh ProfileProvider.
      final restarted1 = ProfileProvider(repository: ProfileRepository());
      await restarted1.load();
      expect(restarted1.activeProfile!.note, 'Updated QA note');
      expect(
        restarted1.profiles.firstWhere((p) => p.id == 'profile-b').note,
        'Keep B note',
      );

      // Verify note bubble renders above avatar in ProfileScreen without clipping/overflow.
      await tester.pumpWidget(wrap(restarted1, const ProfileScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Updated QA note'), findsOneWidget);
      final bubbleTop = tester.getTopLeft(find.text('Updated QA note')).dy;
      final avatarHeightWithNote = tester
          .getSize(find.byType(ProfileAvatar))
          .height;
      expect(
        bubbleTop,
        lessThan(tester.getBottomLeft(find.byType(ProfileAvatar)).dy),
      );

      // 2) Clearing with whitespace-only saves null, hides bubble, and persists across restart.
      await tester.pumpWidget(
        wrap(
          restarted1,
          ProfileEditorScreen(existingProfile: restarted1.activeProfile),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(noteField, '   ');
      await tester.tap(find.byKey(const ValueKey('save-profile-button')));
      await tester.pumpAndSettle();

      expect(restarted1.activeProfile!.note, isNull);

      final restarted2 = ProfileProvider(repository: ProfileRepository());
      await restarted2.load();
      expect(restarted2.activeProfile!.note, isNull);

      await tester.pumpWidget(wrap(restarted2, const ProfileScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Updated QA note'), findsNothing);
      expect(
        tester.getSize(find.byType(ProfileAvatar)).height,
        avatarHeightWithNote,
      );
    },
  );
}
