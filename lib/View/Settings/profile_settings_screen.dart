import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../Models/profile_record.dart';
import '../../Res/app_typography.dart';
import '../../View_Model/provider/profile_provider.dart';
import '../Profile/widgets/profile_avatar.dart';
import 'profile_editor_screen.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({
    super.key,
    this.pickPhoto,
    this.pickVideo,
    this.pickPoster,
  });

  final Future<String?> Function()? pickPhoto;
  final Future<String?> Function()? pickVideo;
  final Future<String?> Function()? pickPoster;

  Future<void> _openEditor(
    BuildContext context, {
    ProfileRecord? existing,
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProfileEditorScreen(
          existingProfile: existing,
          pickPhoto: pickPhoto,
          pickVideo: pickVideo,
          pickPoster: pickPoster,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ProfileRecord profile,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${profile.displayName}?'),
        content: Text(
          'This will remove @${profile.username} and its sample reels from saved profiles.',
        ),
        actions: [
          TextButton(
            key: const ValueKey('cancel-delete-button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const ValueKey('confirm-delete-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFD93025)),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<ProfileProvider>().deleteProfile(profile.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();
    final profiles = provider.profiles;
    final activeId = provider.activeProfileId;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF181818),
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(
            'Profile settings',
            style: AppTypography.dashboardTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Profile',
                        style: AppTypography.dashboardSummaryHeading,
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('create-profile-button'),
                      onPressed: () => _openEditor(context),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: const Color(0xFF181818),
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                      ),
                      child: Text(
                        '+ Create',
                        style: AppTypography.profileAction,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (profiles.isEmpty)
                  DecoratedBox(
                    key: const ValueKey('empty-profiles-state'),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F3F6),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 20,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'No profiles saved',
                            style: AppTypography.profileDashboardTitle,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap + Create to add a profile.',
                            textAlign: TextAlign.center,
                            style: AppTypography.profileDashboardSubtitle,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (final profile in profiles) ...[
                    _ProfileCard(
                      key: ValueKey('profile-card-${profile.id}'),
                      profile: profile,
                      isActive: profile.id == activeId,
                      onTap: () => _openEditor(context, existing: profile),
                      onDelete: () => _confirmDelete(context, profile),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    super.key,
    required this.profile,
    required this.isActive,
    required this.onTap,
    required this.onDelete,
  });

  final ProfileRecord profile;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF2F3F6),
      borderRadius: BorderRadius.circular(12.r),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12),
                child: Row(
                  children: [
                    ProfileAvatar(
                      size: 48.r,
                      photo: profile.resolvePhotoProvider(),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6.w,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                profile.displayName,
                                style: AppTypography.profileDashboardTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (isActive)
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF181818),
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6.w,
                                      vertical: 2,
                                    ),
                                    child: Text(
                                      'Active',
                                      style: AppTypography.profileReelViewCount
                                          .copyWith(fontSize: 10),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '@${profile.username}',
                            style: AppTypography.profileDashboardSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox.square(
            dimension: 48,
            child: IconButton(
              key: ValueKey('delete-profile-${profile.id}'),
              tooltip: 'Delete ${profile.displayName}',
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 22.r,
                color: const Color(0xFFD93025),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
