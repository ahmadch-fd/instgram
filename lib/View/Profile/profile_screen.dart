import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../Models/dashboard_summary.dart';
import '../../Repository/dashboard_summary_repository.dart';
import '../../Repository/profile_reels_repository.dart';
import '../Dashboard/dashboard_screen.dart';
import '../Reels/reel_viewer_screen.dart';
import 'widgets/profile_actions_row.dart';
import 'widgets/profile_bio.dart';
import 'widgets/profile_content_tabs.dart';
import 'widgets/profile_dashboard_card.dart';
import 'widgets/profile_reels_grid.dart';
import 'widgets/profile_summary.dart';
import 'widgets/profile_top_bar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.demoNote = 'Unpopular opinion...',
    this.summaryRepository,
  });

  final String? demoNote;
  final DashboardSummaryRepository? summaryRepository;

  @override
  Widget build(BuildContext context) {
    final dashboardRepository =
        summaryRepository ?? DashboardSummaryRepository.demo();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Color(0xFFF6F8FC),
        body: ColoredBox(
          color: Colors.white,
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const ProfileTopBar(displayName: demoProfileUsername),
                  const SizedBox(height: 9),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ProfileSummary(
                          displayName: 'REGIT',
                          posts: '4',
                          followers: '2,417',
                          following: '8',
                          note: demoNote,
                        ),
                        const ProfileBio(),
                        ProfileDashboardCard(
                          viewsLast30Days: dashboardRepository
                              .summaryFor(DashboardSummaryPeriod.thirtyDays)
                              ?.views,
                          onTap: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => DashboardScreen(
                                summaryRepository: dashboardRepository,
                              ),
                            ),
                          ),
                        ),
                        const ProfileActionsRow(),
                      ],
                    ),
                  ),
                  const ProfileContentTabs(),
                  ProfileReelsGrid(
                    reels: demoProfileReels,
                    onReelTap: (reel) => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => ReelViewerScreen(reel: reel),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
