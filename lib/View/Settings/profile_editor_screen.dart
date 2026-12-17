import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../Models/profile_record.dart';
import '../../Models/reel.dart';
import '../../Res/app_typography.dart';
import '../../Res/reel_formatters.dart';
import '../../View_Model/provider/profile_provider.dart';
import '../Profile/widgets/profile_avatar.dart';
import 'add_reel_screen.dart';
import 'reel_analytics_editor_screen.dart';

class ProfileEditorScreen extends StatefulWidget {
  const ProfileEditorScreen({
    super.key,
    this.existingProfile,
    this.pickPhoto,
    this.pickVideo,
    this.pickPoster,
  });

  final ProfileRecord? existingProfile;
  final Future<String?> Function()? pickPhoto;
  final Future<String?> Function()? pickVideo;
  final Future<String?> Function()? pickPoster;

  @override
  State<ProfileEditorScreen> createState() => _ProfileEditorScreenState();
}

class _ProfileEditorScreenState extends State<ProfileEditorScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _usernameController;
  late final TextEditingController _displayNameController;
  late final TextEditingController _postsController;
  late final TextEditingController _followersController;
  late final TextEditingController _followingController;
  late final TextEditingController _bioController;
  late final TextEditingController _hashtagsController;
  late final TextEditingController _noteController;
  late final TextEditingController _views30Controller;

  String? _draftPhotoPath;
  late List<Reel> _draftReels;
  var _isSaving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingProfile;
    _usernameController = TextEditingController(text: existing?.username ?? '');
    _displayNameController = TextEditingController(
      text: existing?.displayName ?? '',
    );
    _postsController = TextEditingController(
      text: existing == null ? '' : '${existing.postsCount}',
    );
    _followersController = TextEditingController(
      text: existing == null ? '' : '${existing.followersCount}',
    );
    _followingController = TextEditingController(
      text: existing == null ? '' : '${existing.followingCount}',
    );
    _bioController = TextEditingController(text: existing?.bio ?? '');
    _hashtagsController = TextEditingController(text: existing?.hashtags ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');
    _views30Controller = TextEditingController(
      text: existing?.viewsLast30Days == null
          ? ''
          : '${existing!.viewsLast30Days}',
    );
    _draftPhotoPath = existing?.photoPath;
    _draftReels = List<Reel>.of(existing?.reels ?? const <Reel>[]);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _displayNameController.dispose();
    _postsController.dispose();
    _followersController.dispose();
    _followingController.dispose();
    _bioController.dispose();
    _hashtagsController.dispose();
    _noteController.dispose();
    _views30Controller.dispose();
    super.dispose();
  }

  ImageProvider? _resolveDraftPhoto() {
    final path = _draftPhotoPath?.trim();
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('assets/')) return AssetImage(path);
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return NetworkImage(path);
    }
    return FileImage(File(path));
  }

  Future<void> _pickPhoto() async {
    String? picked;
    if (widget.pickPhoto != null) {
      picked = await widget.pickPhoto!();
    } else {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      picked = file?.path;
    }
    if (!mounted || picked == null || picked.trim().isEmpty) return;
    setState(() => _draftPhotoPath = picked!.trim());
  }

  Future<void> _editReel(int index) async {
    final existing = widget.existingProfile;
    final outcome = await Navigator.of(context).push<ReelEditorOutcome>(
      MaterialPageRoute<ReelEditorOutcome>(
        builder: (_) => AddReelScreen(
          profileId: existing?.id ?? '',
          existingReel: _draftReels[index],
          username: _usernameController.text.trim().isEmpty
              ? existing?.username
              : _usernameController.text.trim(),
          commitDirectly: existing != null,
          pickVideo: widget.pickVideo,
          pickPoster: widget.pickPoster,
        ),
      ),
    );
    if (!mounted || outcome == null) return;
    if (outcome.deletedReelId != null) {
      setState(() => _draftReels.removeAt(index));
    } else if (outcome.reel != null) {
      setState(() => _draftReels[index] = outcome.reel!);
    }
  }

  Future<void> _addReel() async {
    final existing = widget.existingProfile;
    if (existing != null) {
      final outcome = await Navigator.of(context).push<ReelEditorOutcome>(
        MaterialPageRoute<ReelEditorOutcome>(
          builder: (_) => AddReelScreen(
            profileId: existing.id,
            username: _usernameController.text.trim().isEmpty
                ? existing.username
                : _usernameController.text.trim(),
            pickVideo: widget.pickVideo,
            pickPoster: widget.pickPoster,
          ),
        ),
      );
      final created = outcome?.reel;
      if (!mounted || created == null) return;
      setState(() => _draftReels.insert(0, created));
      return;
    }

    final provider = context.read<ProfileProvider>();
    final newReel = Reel(
      id: provider.nextReelId(),
      videoUrl: 'https://media.w3.org/2010/05/bunny/trailer.mp4',
      thumbnailUrl: 'https://media.w3.org/2010/05/bunny/poster.png',
      viewCount: 0,
      title: 'New reel',
      publishedAt: DateTime.utc(2026, 12, 5),
      username: _usernameController.text.trim().isEmpty
          ? null
          : _usernameController.text.trim(),
      isDemo: false,
      periodMetrics: const {30: ReelPeriodMetrics(views: 0)},
    );
    final saved = await Navigator.of(context).push<Reel>(
      MaterialPageRoute<Reel>(
        builder: (_) => ReelAnalyticsEditorScreen(reel: newReel),
      ),
    );
    if (!mounted || saved == null) return;
    setState(() => _draftReels.add(saved));
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    final provider = context.read<ProfileProvider>();
    String? committedPhotoPath = _draftPhotoPath;
    try {
      if (committedPhotoPath != null && committedPhotoPath.trim().isNotEmpty) {
        committedPhotoPath = await provider.persistPickedPhoto(
          committedPhotoPath,
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _saveError = 'Could not save photo: $error';
      });
      return;
    }

    final existing = widget.existingProfile;
    final username = _usernameController.text.trim();
    final updatedReels = [
      for (final reel in _draftReels) reel.copyWith(username: username),
    ];

    final views30Text = _views30Controller.text.trim();
    final trimmedNote = _noteController.text.trim();
    final record = ProfileRecord(
      id: existing?.id ?? provider.nextProfileId(),
      username: username,
      displayName: _displayNameController.text.trim(),
      photoPath: committedPhotoPath,
      postsCount: int.parse(_postsController.text.trim()),
      followersCount: int.parse(_followersController.text.trim()),
      followingCount: int.parse(_followingController.text.trim()),
      bio: _bioController.text.trim(),
      hashtags: _hashtagsController.text.trim(),
      note: trimmedNote.isEmpty ? null : trimmedNote,
      viewsLast30Days: views30Text.isEmpty ? null : int.parse(views30Text),
      isSampleMetrics: false,
      reels: updatedReels,
    );

    final ok = await provider.saveProfile(record);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _isSaving = false;
        _saveError = provider.lastError ?? 'Failed to save profile.';
      });
    }
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  String? _validateNonNegativeInt(
    String? value,
    String label, {
    bool optional = false,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return optional ? null : '$label is required';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 0) {
      return 'Enter a valid non-negative integer';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isCreating = widget.existingProfile == null;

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
            isCreating ? 'Create profile' : 'Edit profile',
            style: AppTypography.dashboardTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            Padding(
              padding: EdgeInsetsDirectional.only(end: 8.w),
              child: TextButton(
                key: const ValueKey('save-profile-button'),
                onPressed: _isSaving ? null : _save,
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text(
                  _isSaving ? 'Saving...' : 'Save',
                  style: AppTypography.profileAction.copyWith(
                    color: _isSaving
                        ? const Color(0xFF9AA0A6)
                        : const Color(0xFF181818),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 12, 16.w, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_saveError != null) ...[
                    DecoratedBox(
                      key: const ValueKey('profile-save-error'),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCE8E6),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 10,
                        ),
                        child: Text(
                          _saveError!,
                          style: AppTypography.profileStatLabel.copyWith(
                            color: const Color(0xFFB3261E),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final avatar = ProfileAvatar(
                        size: 72.r,
                        photo: _resolveDraftPhoto(),
                      );
                      final actions = Wrap(
                        spacing: 8.w,
                        runSpacing: 8,
                        children: [
                          OutlinedButton(
                            key: const ValueKey('pick-photo-button'),
                            onPressed: _pickPhoto,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 48),
                            ),
                            child: const Text('Choose photo'),
                          ),
                          if (_draftPhotoPath != null)
                            TextButton(
                              key: const ValueKey('clear-photo-button'),
                              onPressed: () =>
                                  setState(() => _draftPhotoPath = null),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(48, 48),
                              ),
                              child: const Text('Remove'),
                            ),
                        ],
                      );
                      if (constraints.maxWidth < 340) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 12,
                          children: [avatar, actions],
                        );
                      }
                      return Row(
                        children: [
                          avatar,
                          SizedBox(width: 12.w),
                          Expanded(child: actions),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const ValueKey('field-profile-note'),
                    controller: _noteController,
                    minLines: 1,
                    maxLines: 3,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      labelText: 'Profile note',
                      hintText: 'Optional note shown above your profile photo',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('field-username'),
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _validateRequired(v, 'Username'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('field-display-name'),
                    controller: _displayNameController,
                    decoration: const InputDecoration(
                      labelText: 'Display name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _validateRequired(v, 'Display name'),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final fields = [
                        TextFormField(
                          key: const ValueKey('field-posts'),
                          controller: _postsController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Posts',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => _validateNonNegativeInt(v, 'Posts'),
                        ),
                        TextFormField(
                          key: const ValueKey('field-followers'),
                          controller: _followersController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Followers',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) =>
                              _validateNonNegativeInt(v, 'Followers'),
                        ),
                        TextFormField(
                          key: const ValueKey('field-following'),
                          controller: _followingController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Following',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) =>
                              _validateNonNegativeInt(v, 'Following'),
                        ),
                      ];
                      if (constraints.maxWidth < 340) {
                        return Column(spacing: 12, children: fields);
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8.w,
                        children: [
                          for (final field in fields) Expanded(child: field),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('field-bio'),
                    controller: _bioController,
                    maxLines: 3,
                    minLines: 1,
                    decoration: const InputDecoration(
                      labelText: 'Bio',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('field-hashtags'),
                    controller: _hashtagsController,
                    decoration: const InputDecoration(
                      labelText: 'Hashtags',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('field-views-30d'),
                    controller: _views30Controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Last 30 days views (Your dashboard)',
                      helperText: 'Shown in profile dashboard card',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _validateNonNegativeInt(
                      v,
                      'Last 30 days views',
                      optional: true,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8.w,
                    runSpacing: 4,
                    children: [
                      Text(
                        'Reel analytics',
                        style: AppTypography.dashboardSummaryHeading,
                      ),
                      TextButton(
                        key: const ValueKey('add-reel-button'),
                        onPressed: _addReel,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: const Text('+ Add reel'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_draftReels.isEmpty)
                    Text(
                      'No reels attached to this profile yet.',
                      style: AppTypography.profileDashboardSubtitle,
                    )
                  else
                    for (var i = 0; i < _draftReels.length; i++) ...[
                      Material(
                        color: const Color(0xFFF2F3F6),
                        borderRadius: BorderRadius.circular(10.r),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          key: ValueKey('edit-reel-${_draftReels[i].id}'),
                          onTap: () => _editReel(i),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _draftReels[i].title ??
                                            _draftReels[i].id,
                                        style:
                                            AppTypography.profileDashboardTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${formatReelViews(_draftReels[i].viewCount)} views · '
                                        '${formatReelMetric(_draftReels[i].metrics.likes)} likes',
                                        style: AppTypography
                                            .profileDashboardSubtitle,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
