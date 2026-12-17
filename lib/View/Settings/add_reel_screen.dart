import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../../Models/reel.dart';
import '../../Res/app_typography.dart';
import '../../View_Model/provider/profile_provider.dart';
import 'reel_analytics_editor_screen.dart';
import 'widgets/reel_media_upload_section.dart';
import 'widgets/reel_music_audio_section.dart';
import 'widgets/thumbnail_crop_sheet.dart';

final class ReelEditorOutcome {
  const ReelEditorOutcome.saved(this.reel) : deletedReelId = null;
  const ReelEditorOutcome.deleted(this.deletedReelId) : reel = null;

  final Reel? reel;
  final String? deletedReelId;
}

class AddReelScreen extends StatefulWidget {
  const AddReelScreen({
    super.key,
    required this.profileId,
    this.existingReel,
    this.username,
    this.commitDirectly = true,
    this.pickVideo,
    this.pickPoster,
    this.pickMusicArtwork,
    this.pickAudio,
    this.probeAudioDuration,
  });

  final String profileId;
  final Reel? existingReel;
  final String? username;
  final bool commitDirectly;
  final Future<String?> Function()? pickVideo;
  final Future<String?> Function()? pickPoster;
  final Future<String?> Function()? pickMusicArtwork;
  final Future<String?> Function()? pickAudio;
  final Future<Duration?> Function(String path)? probeAudioDuration;

  @override
  State<AddReelScreen> createState() => _AddReelScreenState();
}

class _AddReelScreenState extends State<AddReelScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _captionController = TextEditingController();
  final _publishDateController = TextEditingController(text: '2026-12-05');
  final _musicTitleController = TextEditingController();
  final _musicArtistController = TextEditingController();

  final _viewsController = TextEditingController(text: '0');
  final _viewersController = TextEditingController();
  final _avgWatchController = TextEditingController();
  final _likesController = TextEditingController();
  final _commentsController = TextEditingController();
  final _repostsController = TextEditingController();
  final _sharesController = TextEditingController();
  final _savesController = TextEditingController();
  final _followsController = TextEditingController();
  final _audienceFollowersController = TextEditingController();
  final _audienceNonFollowersController = TextEditingController();

  String? _draftVideoPath;
  String? _draftPosterPath;
  String? _draftMusicArtworkPath;
  String? _draftAudioFilePath;
  int? _audioDurationMs;
  int _audioStartPositionMs = 0;
  double _musicVolume = 1.0;
  double _originalVideoVolume = 1.0;
  String? _audioErrorMessage;
  String? _mediaErrorMessage;
  ReelInsights _advancedInsights = const ReelInsights();
  Map<int, ReelPeriodMetrics> _periodMetrics = const <int, ReelPeriodMetrics>{};
  int? _durationSeconds;
  var _isSaving = false;
  String? _errorMessage;

  bool get _isEditing => widget.existingReel != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingReel;
    if (existing == null) return;
    _titleController.text = existing.title ?? '';
    _captionController.text = existing.caption ?? '';
    if (existing.publishedAt != null) {
      final d = existing.publishedAt!.toUtc();
      final m = d.month.toString().padLeft(2, '0');
      final day = d.day.toString().padLeft(2, '0');
      _publishDateController.text = '${d.year}-$m-$day';
    }
    _viewsController.text = '${existing.viewCount}';
    _viewersController.text = existing.insights.viewers == null
        ? ''
        : '${existing.insights.viewers}';
    _avgWatchController.text = existing.insights.averageWatchTimeSeconds == null
        ? ''
        : '${existing.insights.averageWatchTimeSeconds}';
    _likesController.text = existing.metrics.likes == null
        ? ''
        : '${existing.metrics.likes}';
    _commentsController.text = existing.metrics.comments == null
        ? ''
        : '${existing.metrics.comments}';
    _repostsController.text = existing.metrics.reposts == null
        ? ''
        : '${existing.metrics.reposts}';
    _sharesController.text = existing.metrics.shares == null
        ? ''
        : '${existing.metrics.shares}';
    _savesController.text = existing.metrics.saves == null
        ? ''
        : '${existing.metrics.saves}';
    _followsController.text = existing.insights.follows == null
        ? ''
        : '${existing.insights.follows}';
    final breakdown = existing.insights.audienceBreakdown;
    _audienceFollowersController.text = breakdown == null
        ? ''
        : '${breakdown.followers}';
    _audienceNonFollowersController.text = breakdown == null
        ? ''
        : '${breakdown.nonFollowers}';
    _draftVideoPath = existing.videoUrl.trim().isEmpty
        ? null
        : existing.videoUrl.trim();
    _draftPosterPath = existing.thumbnailUrl.trim().isEmpty
        ? null
        : existing.thumbnailUrl.trim();
    _draftMusicArtworkPath = existing.resolvedAudioCoverPath;
    _draftAudioFilePath = (existing.audioFilePath?.trim().isEmpty ?? true)
        ? null
        : existing.audioFilePath!.trim();
    _musicTitleController.text = existing.audioTitle ?? '';
    _musicArtistController.text = existing.audioArtist ?? '';
    _audioDurationMs = existing.audioDurationMs;
    _audioStartPositionMs = existing.audioStartPositionMs;
    _musicVolume = existing.musicVolume;
    _originalVideoVolume = existing.originalVideoVolume;
    _advancedInsights = existing.insights;
    _periodMetrics = existing.periodMetrics;
    _durationSeconds = existing.durationSeconds;
  }

  @override
  void dispose() {
    for (final c in [
      _titleController,
      _captionController,
      _publishDateController,
      _musicTitleController,
      _musicArtistController,
      _viewsController,
      _viewersController,
      _avgWatchController,
      _likesController,
      _commentsController,
      _repostsController,
      _sharesController,
      _savesController,
      _followsController,
      _audienceFollowersController,
      _audienceNonFollowersController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickVideo() async {
    String? picked;
    try {
      if (widget.pickVideo != null) {
        picked = await widget.pickVideo!();
      } else {
        final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
        picked = file?.path;
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _mediaErrorMessage = 'Could not access video: $error');
      return;
    }
    if (!mounted || picked == null || picked.trim().isEmpty) return;
    final videoPath = picked.trim();
    setState(() {
      _draftVideoPath = videoPath;
      _errorMessage = null;
      _mediaErrorMessage = null;
    });
    await _probeVideoDuration(videoPath);
  }

  Future<void> _probeVideoDuration(String videoPath) async {
    if (videoPath.startsWith('assets/') ||
        videoPath.startsWith('http://') ||
        videoPath.startsWith('https://')) {
      return;
    }
    final probe = VideoPlayerController.file(File(videoPath));
    try {
      await probe.initialize().timeout(const Duration(seconds: 3));
      if (!mounted || _draftVideoPath != videoPath) return;
      if (probe.value.duration.inSeconds > 0) {
        setState(() {
          _durationSeconds ??= probe.value.duration.inSeconds;
        });
      }
    } catch (_) {
      // Non-fatal in test/unsupported environments.
    } finally {
      try {
        await probe.dispose();
      } catch (_) {
        // Non-fatal in test/unsupported environments.
      }
    }
  }

  Future<void> _pickPoster() async {
    String? picked;
    try {
      if (widget.pickPoster != null) {
        picked = await widget.pickPoster!();
      } else {
        final file = await ImagePicker().pickImage(source: ImageSource.gallery);
        picked = file?.path;
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _mediaErrorMessage = 'Could not pick thumbnail: $error');
      return;
    }
    if (!mounted || picked == null || picked.trim().isEmpty) return;
    final path = picked.trim();
    final hasDot = audioFileBasename(path).contains('.');
    if (hasDot && !_isSupportedThumbnailPath(path)) {
      setState(
        () => _mediaErrorMessage =
            'Unsupported image format. Please choose JPG, JPEG, PNG, or WebP.',
      );
      return;
    }
    setState(() {
      _draftPosterPath = path;
      _mediaErrorMessage = null;
    });
  }

  bool _isSupportedThumbnailPath(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp');
  }

  Future<void> _cropPoster() async {
    final current = _draftPosterPath?.trim();
    if (current == null || current.isEmpty) return;
    final croppedPath = await ThumbnailCropSheet.show(context, current);
    if (!mounted || croppedPath == null || croppedPath.trim().isEmpty) return;
    setState(() {
      _draftPosterPath = croppedPath.trim();
      _mediaErrorMessage = null;
    });
  }

  Future<void> _pickMusicArtwork() async {
    String? picked;
    if (widget.pickMusicArtwork != null) {
      picked = await widget.pickMusicArtwork!();
    } else {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      picked = file?.path;
    }
    if (!mounted || picked == null || picked.trim().isEmpty) return;
    setState(() => _draftMusicArtworkPath = picked!.trim());
  }

  Future<void> _pickAudio() async {
    String? picked;
    String? pickedDisplayName;
    String? pickedExt;
    try {
      if (widget.pickAudio != null) {
        picked = await widget.pickAudio!();
      } else {
        final files = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: supportedAudioExtensions.toList(),
        );
        final file = files.firstOrNull;
        picked = file?.path;
        pickedDisplayName = file?.name;
        pickedExt = file?.extension?.toLowerCase();
      }
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _audioErrorMessage = 'Could not open file manager: $error',
      );
      return;
    }

    if (!mounted || picked == null || picked.trim().isEmpty) return;
    final path = picked.trim();
    final hasDotInBasename = audioFileBasename(path).contains('.');
    final hasSupportedFormat =
        isSupportedAudioPath(path) ||
        (pickedDisplayName != null &&
            isSupportedAudioPath(pickedDisplayName)) ||
        (pickedExt != null && supportedAudioExtensions.contains(pickedExt)) ||
        !hasDotInBasename;
    if (!hasSupportedFormat) {
      setState(
        () => _audioErrorMessage = 'Unsupported audio format. Please choose MP3, WAV, M4A, AAC, OGG, or FLAC.',
      );
      return;
    }

    final file = File(path);
    if (!file.existsSync()) {
      setState(
        () => _audioErrorMessage = 'Selected audio file is unavailable.',
      );
      return;
    }
    if (file.lengthSync() <= 0) {
      setState(() => _audioErrorMessage = 'Selected audio file is empty.');
      return;
    }

    Duration? duration;
    if (widget.probeAudioDuration != null) {
      try {
        duration = await widget.probeAudioDuration!(path);
      } catch (_) {
        if (!mounted) return;
        setState(
          () =>
              _audioErrorMessage = 'Could not decode the selected audio file.',
        );
        return;
      }
    } else {
      final probe = AudioPlayer();
      try {
        duration = await probe.setFilePath(path);
      } catch (_) {
        if (!mounted) return;
        setState(
          () =>
              _audioErrorMessage = 'Could not decode the selected audio file.',
        );
        return;
      } finally {
        await probe.dispose();
      }
    }

    if (!mounted) return;
    final titleSource =
        (pickedDisplayName != null && pickedDisplayName.trim().isNotEmpty)
        ? pickedDisplayName.trim()
        : path;
    final previousAutoTitle = _draftAudioFilePath == null
        ? null
        : defaultAudioTitleFromPath(_draftAudioFilePath!);
    final currentTitle = _musicTitleController.text.trim();
    final shouldUpdateTitle =
        currentTitle.isEmpty ||
        (previousAutoTitle != null && currentTitle == previousAutoTitle);

    setState(() {
      _draftAudioFilePath = path;
      _audioDurationMs = duration?.inMilliseconds;
      _audioStartPositionMs = 0;
      _audioErrorMessage = null;
      if (shouldUpdateTitle) {
        _musicTitleController.text = defaultAudioTitleFromPath(titleSource);
      }
    });
  }

  int? _parseOptionalInt(TextEditingController c) {
    final text = c.text.trim();
    if (text.isEmpty) return null;
    return int.parse(text);
  }

  Reel _buildDraftReel(
    String id,
    String videoPath,
    String posterPath,
    String? artworkPath,
    String? audioFilePath,
  ) {
    final viewCount = int.tryParse(_viewsController.text.trim()) ?? 0;
    final viewers = _parseOptionalInt(_viewersController);
    final follows = _parseOptionalInt(_followsController);
    final likes = _parseOptionalInt(_likesController);
    final comments = _parseOptionalInt(_commentsController);
    final reposts = _parseOptionalInt(_repostsController);
    final shares = _parseOptionalInt(_sharesController);
    final saves = _parseOptionalInt(_savesController);
    final fSplit = _parseOptionalInt(_audienceFollowersController);
    final nfSplit = _parseOptionalInt(_audienceNonFollowersController);
    final breakdown = (fSplit != null && nfSplit != null)
        ? ReelAudienceBreakdown(
            followers: fSplit,
            nonFollowers: nfSplit,
            total: fSplit + nfSplit,
          )
        : _advancedInsights.audienceBreakdown;

    final rawDate = _publishDateController.text.trim();
    final publishedAt =
        DateTime.tryParse('${rawDate}T00:00:00Z') ??
        DateTime.tryParse(rawDate)?.toUtc() ??
        DateTime.utc(2026, 12, 5);

    final periodEntry = ReelPeriodMetrics(
      views: viewCount,
      viewers: viewers,
      follows: follows,
      likes: likes,
      comments: comments,
      shares: shares,
    );
    final existing = widget.existingReel;
    final metricsUnchanged =
        existing != null &&
        existing.viewCount == viewCount &&
        existing.insights.viewers == viewers &&
        existing.insights.follows == follows &&
        existing.metrics.likes == likes &&
        existing.metrics.comments == comments &&
        existing.metrics.shares == shares;
    final nextPeriodMetrics = metricsUnchanged && _periodMetrics.isNotEmpty
        ? _periodMetrics
        : {..._periodMetrics, 30: periodEntry, 90: periodEntry};

    final nextMetrics = ReelMetrics(
      likes: likes,
      comments: comments,
      reposts: reposts,
      shares: shares,
      saves: saves,
    );
    final nextInsights = _advancedInsights.copyWith(
      viewers: viewers,
      averageWatchTimeSeconds: _parseOptionalInt(_avgWatchController),
      follows: follows,
      audienceBreakdown: breakdown,
    );
    final nextTitle = _titleController.text.trim().isEmpty
        ? null
        : _titleController.text.trim();
    final nextCaption = _captionController.text.trim().isEmpty
        ? null
        : _captionController.text.trim();
    final nextAudioTitle = _musicTitleController.text.trim().isEmpty
        ? null
        : _musicTitleController.text.trim();
    final nextAudioArtist = _musicArtistController.text.trim().isEmpty
        ? null
        : _musicArtistController.text.trim();

    if (existing != null) {
      return existing.copyWith(
        videoUrl: videoPath,
        thumbnailUrl: posterPath,
        viewCount: viewCount,
        title: nextTitle,
        caption: nextCaption,
        publishedAt: publishedAt,
        username: widget.username ?? existing.username,
        audioTitle: nextAudioTitle,
        audioFilePath: audioFilePath,
        audioArtist: nextAudioArtist,
        audioCoverPath: artworkPath,
        audioDurationMs: _audioDurationMs,
        audioStartPositionMs: _audioStartPositionMs,
        musicVolume: _musicVolume,
        originalVideoVolume: _originalVideoVolume,
        artworkAsset: artworkPath,
        durationSeconds: _durationSeconds,
        isDemo: false,
        metrics: nextMetrics,
        insights: nextInsights,
        periodMetrics: nextPeriodMetrics,
      );
    }

    return Reel(
      id: id,
      videoUrl: videoPath,
      thumbnailUrl: posterPath,
      viewCount: viewCount,
      title: nextTitle,
      caption: nextCaption,
      publishedAt: publishedAt,
      username: widget.username,
      audioTitle: nextAudioTitle,
      audioFilePath: audioFilePath,
      audioArtist: nextAudioArtist,
      audioCoverPath: artworkPath,
      audioDurationMs: _audioDurationMs,
      audioStartPositionMs: _audioStartPositionMs,
      musicVolume: _musicVolume,
      originalVideoVolume: _originalVideoVolume,
      artworkAsset: artworkPath,
      durationSeconds: _durationSeconds,
      isDemo: false,
      metrics: nextMetrics,
      insights: nextInsights,
      periodMetrics: nextPeriodMetrics,
    );
  }

  Future<void> _openAdvancedAnalytics() async {
    final draft = _buildDraftReel(
      widget.existingReel?.id ?? 'draft-reel',
      _draftVideoPath ?? '',
      _draftPosterPath ?? '',
      _draftMusicArtworkPath,
      _draftAudioFilePath,
    );
    final edited = await Navigator.of(context).push<Reel>(
      MaterialPageRoute<Reel>(
        builder: (_) => ReelAnalyticsEditorScreen(reel: draft),
      ),
    );
    if (!mounted || edited == null) return;
    setState(() {
      if (edited.title != null) _titleController.text = edited.title!;
      if (edited.caption != null) _captionController.text = edited.caption!;
      _viewsController.text = '${edited.viewCount}';
      _viewersController.text = edited.insights.viewers == null
          ? ''
          : '${edited.insights.viewers}';
      _avgWatchController.text = edited.insights.averageWatchTimeSeconds == null
          ? ''
          : '${edited.insights.averageWatchTimeSeconds}';
      _likesController.text = edited.metrics.likes == null
          ? ''
          : '${edited.metrics.likes}';
      _commentsController.text = edited.metrics.comments == null
          ? ''
          : '${edited.metrics.comments}';
      _repostsController.text = edited.metrics.reposts == null
          ? ''
          : '${edited.metrics.reposts}';
      _sharesController.text = edited.metrics.shares == null
          ? ''
          : '${edited.metrics.shares}';
      _savesController.text = edited.metrics.saves == null
          ? ''
          : '${edited.metrics.saves}';
      _followsController.text = edited.insights.follows == null
          ? ''
          : '${edited.insights.follows}';
      final breakdown = edited.insights.audienceBreakdown;
      _audienceFollowersController.text = breakdown == null
          ? ''
          : '${breakdown.followers}';
      _audienceNonFollowersController.text = breakdown == null
          ? ''
          : '${breakdown.nonFollowers}';
      _advancedInsights = edited.insights;
      _periodMetrics = edited.periodMetrics;
      if (edited.audioTitle != null) {
        _musicTitleController.text = edited.audioTitle!;
      }
      _durationSeconds = edited.durationSeconds;
    });
  }

  Future<void> _saveReel() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final rawVideo = _draftVideoPath;
    if (rawVideo == null || rawVideo.trim().isEmpty) {
      setState(
        () => _errorMessage = 'Please select a video from your gallery.',
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final provider = context.read<ProfileProvider>();
    String persistedVideo;
    String persistedPoster = '';
    String? persistedArtwork;
    String? persistedAudio;
    try {
      persistedVideo = await provider.persistReelVideo(rawVideo);
      final rawPoster = _draftPosterPath;
      if (rawPoster != null && rawPoster.trim().isEmpty == false) {
        persistedPoster = await provider.persistReelPoster(rawPoster);
      }
      final rawArtwork = _draftMusicArtworkPath;
      if (rawArtwork != null && rawArtwork.trim().isNotEmpty) {
        persistedArtwork = await provider.persistMusicArtwork(rawArtwork);
      }
      final rawAudio = _draftAudioFilePath;
      if (rawAudio != null && rawAudio.trim().isNotEmpty) {
        persistedAudio = await provider.persistReelAudio(rawAudio);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = 'Could not copy media: $error';
      });
      return;
    }

    final existing = widget.existingReel;
    final nextReel = _buildDraftReel(
      existing?.id ?? provider.nextReelId(),
      persistedVideo,
      persistedPoster,
      persistedArtwork,
      persistedAudio,
    );

    if (!widget.commitDirectly) {
      if (!mounted) return;
      Navigator.of(context).pop(ReelEditorOutcome.saved(nextReel));
      return;
    }

    final ok = _isEditing
        ? await provider.updateReelInProfile(widget.profileId, nextReel)
        : await provider.addReelToProfile(widget.profileId, nextReel);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(ReelEditorOutcome.saved(nextReel));
    } else {
      setState(() {
        _isSaving = false;
        _errorMessage = provider.lastError ?? 'Failed to save reel.';
      });
    }
  }

  Future<void> _confirmAndDeleteReel() async {
    final existing = widget.existingReel;
    if (existing == null || _isSaving) return;
    final label = (existing.title?.trim().isNotEmpty ?? false)
        ? existing.title!.trim()
        : existing.id;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete "$label"?'),
        content: const Text(
          'This removes the reel from this profile and its insights.',
        ),
        actions: [
          TextButton(
            key: const ValueKey('cancel-delete-reel-button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const ValueKey('confirm-delete-reel-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFB3261E),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    if (!widget.commitDirectly) {
      Navigator.of(context).pop(ReelEditorOutcome.deleted(existing.id));
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    final provider = context.read<ProfileProvider>();
    final ok = await provider.deleteReelFromProfile(
      widget.profileId,
      existing.id,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(ReelEditorOutcome.deleted(existing.id));
    } else {
      setState(() {
        _isSaving = false;
        _errorMessage = provider.lastError ?? 'Failed to delete reel.';
      });
    }
  }

  String? _validateInt(String? value, {bool required = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return required ? 'Required' : null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 0) return 'Enter >= 0';
    return null;
  }

  String? _validateDate(String? value) {
    final trimmed = value?.trim() ?? '';
    final match = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(trimmed);
    if (!match || DateTime.tryParse(trimmed) == null) {
      return 'Use YYYY-MM-DD';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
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
            _isEditing ? 'Edit reel' : 'Add reel',
            style: AppTypography.dashboardTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            Padding(
              padding: EdgeInsetsDirectional.only(end: 8.w),
              child: TextButton(
                key: const ValueKey('save-reel-button'),
                onPressed: _isSaving ? null : _saveReel,
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _isSaving
                        ? 'Saving...'
                        : (_isEditing ? 'Save' : 'Save reel'),
                    style: AppTypography.profileAction.copyWith(
                      color: _isSaving
                          ? const Color(0xFF9AA0A6)
                          : const Color(0xFF181818),
                    ),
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
              padding: EdgeInsets.fromLTRB(16.w, 8, 16.w, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorMessage != null) ...[
                    DecoratedBox(
                      key: const ValueKey('add-reel-error'),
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
                          _errorMessage!,
                          style: AppTypography.profileStatLabel.copyWith(
                            color: const Color(0xFFB3261E),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (widget.existingReel?.isDemo ?? false) ...[
                    Text(
                      'No analytics available',
                      style: AppTypography.profileDashboardSubtitle,
                    ),
                    const SizedBox(height: 12),
                  ],
                  ReelMediaUploadSection(
                    videoPath: _draftVideoPath,
                    posterPath: _draftPosterPath,
                    audioFilePath: _draftAudioFilePath,
                    audioStartPositionMs: _audioStartPositionMs,
                    musicVolume: _musicVolume,
                    originalVideoVolume: _originalVideoVolume,
                    mediaErrorText: _mediaErrorMessage,
                    onPickVideo: _pickVideo,
                    onRemoveVideo: () => setState(() {
                      _draftVideoPath = null;
                      _mediaErrorMessage = null;
                    }),
                    onPickThumbnail: _pickPoster,
                    onCropThumbnail: _cropPoster,
                    onRemoveThumbnail: () => setState(() {
                      _draftPosterPath = null;
                      _mediaErrorMessage = null;
                    }),
                  ),
                  const SizedBox(height: 12),
                  ReelMusicAudioSection(
                    audioFilePath: _draftAudioFilePath,
                    audioDurationMs: _audioDurationMs,
                    audioStartPositionMs: _audioStartPositionMs,
                    musicVolume: _musicVolume,
                    originalVideoVolume: _originalVideoVolume,
                    reelDurationSeconds: _durationSeconds,
                    titleController: _musicTitleController,
                    artistController: _musicArtistController,
                    coverPreview: _buildMusicArtworkPreview(),
                    hasCoverImage: _draftMusicArtworkPath != null,
                    onPickAudio: _pickAudio,
                    onRemoveAudio: () => setState(() {
                      _draftAudioFilePath = null;
                      _audioDurationMs = null;
                      _audioStartPositionMs = 0;
                      _audioErrorMessage = null;
                    }),
                    onStartPositionChanged: (ms) =>
                        setState(() => _audioStartPositionMs = ms),
                    onMusicVolumeChanged: (v) =>
                        setState(() => _musicVolume = v),
                    onOriginalVideoVolumeChanged: (v) =>
                        setState(() => _originalVideoVolume = v),
                    onPickCover: _pickMusicArtwork,
                    onRemoveCover: () =>
                        setState(() => _draftMusicArtworkPath = null),
                    errorText: _audioErrorMessage,
                  ),
                  const SizedBox(height: 12),
                  if (_isEditing) ...[
                    Text(
                      'Edit details',
                      style: AppTypography.dashboardSummaryHeading,
                    ),
                    const SizedBox(height: 10),
                  ],
                  TextFormField(
                    key: const ValueKey('add-reel-field-title'),
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    key: const ValueKey('add-reel-field-caption'),
                    controller: _captionController,
                    maxLines: 3,
                    minLines: 1,
                    decoration: const InputDecoration(
                      labelText: 'Caption',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    key: const ValueKey('add-reel-field-date'),
                    controller: _publishDateController,
                    decoration: const InputDecoration(
                      labelText: 'Publish date (YYYY-MM-DD)',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateDate,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Viewing & engagement',
                    style: AppTypography.dashboardSummaryHeading,
                  ),
                  const SizedBox(height: 10),
                  _numField(
                    _viewsController,
                    'Views',
                    const ValueKey('add-reel-field-views'),
                    required: true,
                  ),
                  _numField(
                    _viewersController,
                    'Unique viewers',
                    const ValueKey('add-reel-field-viewers'),
                  ),
                  _numField(
                    _avgWatchController,
                    'Average watch time (seconds)',
                    const ValueKey('add-reel-field-avg-watch'),
                  ),
                  _numField(
                    _likesController,
                    'Likes',
                    const ValueKey('add-reel-field-likes'),
                  ),
                  _numField(
                    _commentsController,
                    'Comments',
                    const ValueKey('add-reel-field-comments'),
                  ),
                  _numField(
                    _repostsController,
                    'Reposts',
                    const ValueKey('add-reel-field-reposts'),
                  ),
                  _numField(
                    _sharesController,
                    'Shares',
                    const ValueKey('add-reel-field-shares'),
                  ),
                  _numField(
                    _savesController,
                    'Saves',
                    const ValueKey('add-reel-field-saves'),
                  ),
                  _numField(
                    _followsController,
                    'Follows',
                    const ValueKey('add-reel-field-follows'),
                  ),
                  _numField(
                    _audienceFollowersController,
                    'Audience followers (views count)',
                    const ValueKey('add-reel-field-audience-followers'),
                    helperText: 'Enter view count, not percentage',
                  ),
                  _numField(
                    _audienceNonFollowersController,
                    'Audience non-followers (views count)',
                    const ValueKey('add-reel-field-audience-nonfollowers'),
                    helperText: 'Enter view count, not percentage',
                  ),
                  const SizedBox(height: 4),
                  _buildDatedViewsStatus(),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    key: const ValueKey('add-reel-advanced-analytics-button'),
                    onPressed: _openAdvancedAnalytics,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: Text(
                      _isEditing
                          ? 'Edit analytics'
                          : 'Edit charts, demographics & rate comparisons',
                    ),
                  ),
                  if (_isEditing) ...[
                    const SizedBox(height: 16),
                    OutlinedButton(
                      key: const ValueKey('delete-reel-button'),
                      onPressed: _isSaving ? null : _confirmAndDeleteReel,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: const Color(0xFFB3261E),
                        side: const BorderSide(color: Color(0xFFB3261E)),
                      ),
                      child: const Text('Delete reel'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDatedViewsStatus() {
    final history = _advancedInsights.viewHistory;
    int distinctCount(List<dynamic>? points) {
      if (points == null || points.isEmpty) return 0;
      return {
        for (final p in points)
          DateTime.utc(p.date.year, p.date.month, p.date.day),
      }.length;
    }

    final allCount = distinctCount(history?.all);
    final followerCount = distinctCount(history?.followers);
    final nonFollowerCount = distinctCount(history?.nonFollowers);

    final rawPub = _publishDateController.text.trim();
    final pubParsed = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(rawPub)
        ? DateTime.tryParse(rawPub)
        : null;
    final pubDay = pubParsed == null
        ? null
        : DateTime.utc(pubParsed.year, pubParsed.month, pubParsed.day);
    final summaryViews = _parseOptionalInt(_viewsController);

    var beforePub = 0;
    var aboveSummary = 0;
    if (history != null) {
      if (pubDay != null) {
        final seenEarlyDates = <DateTime>{};
        for (final p in [
          ...history.all,
          ...history.followers,
          ...history.nonFollowers,
        ]) {
          final day = DateTime.utc(p.date.year, p.date.month, p.date.day);
          if (day.isBefore(pubDay)) seenEarlyDates.add(day);
        }
        beforePub = seenEarlyDates.length;
      }
      if (summaryViews != null) {
        for (final p in history.all) {
          if (p.views > summaryViews) aboveSummary++;
        }
      }
    }

    final warnings = <String>[
      if (beforePub > 0)
        '$beforePub observation date(s) are before publish date.',
      if (aboveSummary > 0)
        '$aboveSummary cumulative All observation(s) exceed Summary views.',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dated views — All: $allCount, Followers: $followerCount, '
          'Non-followers: $nonFollowerCount. '
          'A trend needs at least two distinct dates.',
          key: const ValueKey('add-reel-dated-views-summary'),
          style: AppTypography.reelSummaryLabel,
        ),
        if (warnings.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            warnings.join(' '),
            key: const ValueKey('add-reel-dated-views-warning'),
            style: AppTypography.reelSummaryLabel.copyWith(
              color: const Color(0xFF7A4100),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMusicArtworkPreview() {
    final path = _draftMusicArtworkPath?.trim();
    final fallback = ColoredBox(
      color: const Color(0xFFE6E9F0),
      child: Center(
        child: Icon(
          Icons.music_note_rounded,
          color: const Color(0xFF4B5563),
          size: 20.r,
        ),
      ),
    );
    if (path == null || path.isEmpty) return fallback;
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }

  Widget _numField(
    TextEditingController controller,
    String label,
    Key key, {
    bool required = false,
    String? helperText,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      key: key,
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        border: const OutlineInputBorder(),
      ),
      validator: (v) => _validateInt(v, required: required),
    ),
  );
}
