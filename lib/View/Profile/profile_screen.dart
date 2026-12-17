import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../Models/dashboard_summary.dart';
import '../../Models/reel.dart';
import '../../Repository/dashboard_summary_repository.dart';
import '../../Repository/qa_season_2_seed.dart';
import '../../Repository/profile_repository.dart';
import '../../Res/app_typography.dart';
import '../../Res/reel_formatters.dart';
import '../../View_Model/provider/profile_provider.dart';
import '../Dashboard/dashboard_screen.dart';
import '../Reels/reel_viewer_screen.dart';
import 'widgets/profile_actions_row.dart';
import 'widgets/profile_bio.dart';
import 'widgets/profile_content_tabs.dart';
import 'widgets/profile_dashboard_card.dart';
import 'widgets/profile_reels_grid.dart';
import 'widgets/profile_summary.dart';
import 'widgets/profile_top_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.demoNote, this.summaryRepository});

  final String? demoNote;
  final DashboardSummaryRepository? summaryRepository;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileContentTab _selectedTab = ProfileContentTab.reels;

  ProfileProvider? _watchProfileProvider(BuildContext context) {
    try {
      return context.watch<ProfileProvider>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  List<Reel> _reelsTabDisplayList(List<Reel> reels) {
    if (reels.length < 2) return List<Reel>.of(reels);
    return [reels[1], reels[0], ...reels.skip(2)];
  }

  List<Reel> _repostsTabDisplayList(List<Reel> reels) {
    if (reels.isEmpty) return const [];
    if (reels.length <= 2) return reels.reversed.toList();
    return reels.sublist(1, math.min(4, reels.length)).reversed.toList();
  }

  void _openReelViewer(BuildContext context, Reel reel) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ReelViewerScreen(reel: reel)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = _watchProfileProvider(context);
    final dashboardRepository =
        widget.summaryRepository ??
        (profileProvider?.activeProfile?.id == qaSeason2ProfileId
            ? QaSeason2Seed.summaryRepository()
            : DashboardSummaryRepository.demo());
    if (profileProvider != null && !profileProvider.hasProfiles) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'No profiles saved',
                      textAlign: TextAlign.center,
                      style: AppTypography.dashboardTitle,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Create a profile in Dashboard to preview it here.',
                      textAlign: TextAlign.center,
                      style: AppTypography.profileDashboardSubtitle,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    final profile =
        profileProvider?.activeProfile ??
        ProfileRepository(summaryRepository: dashboardRepository).seedProfile();
    final providedSummary = widget.summaryRepository?.summaryFor(
      DashboardSummaryPeriod.thirtyDays,
    );
    final int? viewsLast30Days;
    if (providedSummary != null) {
      viewsLast30Days = providedSummary.isSample ? null : providedSummary.views;
    } else {
      viewsLast30Days = profile.isSampleMetrics
          ? null
          : profile.viewsLast30Days;
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F8FC),
        body: ColoredBox(
          color: Colors.white,
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileTopBar(displayName: profile.username),
                  const SizedBox(height: 9),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ProfileSummary(
                          displayName: profile.displayName,
                          posts: formatReelMetric(profile.postsCount),
                          followers: formatReelMetric(profile.followersCount),
                          following: formatReelMetric(profile.followingCount),
                          avatar: profile.resolvePhotoProvider(),
                          note: widget.demoNote ?? profile.note,
                        ),
                        ProfileBio(
                          bio: profile.bio,
                          hashtags: profile.hashtags,
                        ),
                        ProfileDashboardCard(
                          viewsLast30Days: viewsLast30Days,
                          isSample: false,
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
                  ProfileContentTabs(
                    selectedTab: _selectedTab,
                    onTabSelected: (tab) => setState(() => _selectedTab = tab),
                  ),
                  switch (_selectedTab) {
                    ProfileContentTab.posts => ProfileReelsGrid(
                      key: const ValueKey('profile-grid-posts'),
                      reels: profile.reels,
                      onReelTap: (reel) => _openReelViewer(context, reel),
                    ),
                    ProfileContentTab.reels => ProfileReelsGrid(
                      key: const ValueKey('profile-grid-reels'),
                      reels: _reelsTabDisplayList(profile.reels),
                      showDraftTile: true,
                      onReelTap: (reel) => _openReelViewer(context, reel),
                    ),
                    ProfileContentTab.reposts => ProfileReelsGrid(
                      key: const ValueKey('profile-grid-reposts'),
                      reels: _repostsTabDisplayList(profile.reels),
                      showViewCounts: false,
                    ),
                    ProfileContentTab.tagged =>
                      const _ProfileTaggedEmptyState(),
                  },
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileTaggedEmptyState extends StatelessWidget {
  const _ProfileTaggedEmptyState();

  static const _badgeAsset =
      'assets/images/profile_screen/Black Outline Profile Badge Icon.png';

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      key: const ValueKey('profile-tagged-empty-state'),
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 48.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              _badgeAsset,
              width: 72.r,
              height: 72.r,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
            SizedBox(height: 16.h),
            Text(
              'Photos and videos of you',
              textAlign: TextAlign.center,
              style: AppTypography.dashboardTitle.copyWith(
                color: const Color(0xFF040608),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              "When people tag you in photos and videos, they'll appear here.",
              textAlign: TextAlign.center,
              style: AppTypography.profileDashboardSubtitle.copyWith(
                color: const Color(0xFF686C76),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
