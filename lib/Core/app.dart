import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../Repository/profile_repository.dart';
import '../Repository/qa_season_2_seed.dart';
import '../Res/app_typography.dart';
import '../View/Start/start_screen.dart';
import '../View_Model/provider/profile_provider.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.profileRepository});

  final ProfileRepository? profileRepository;

  @override
  Widget build(BuildContext context) {
    final repository = profileRepository ?? ProfileRepository();
    return ChangeNotifierProvider<ProfileProvider>(
      create: (_) {
        final provider = ProfileProvider(repository: repository);
        if (profileRepository == null) {
          provider.load().then((_) async {
            await QaSeason2Seed.seedIfAbsent(
              provider: provider,
              repository: repository,
            );
          });
        } else {
          provider.load();
        }
        return provider;
      },
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        ensureScreenSize: true,
        builder: (_, _) => MaterialApp(
          title: 'Creator Studio',
          debugShowCheckedModeBanner: false,
          theme: AppTypography.buildTheme(),
          home: const StartScreen(),
        ),
      ),
    );
  }
}
