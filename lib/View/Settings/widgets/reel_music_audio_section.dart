import 'dart:async';
import 'dart:math' as math;

import 'package:audio_session/audio_session.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';

import '../../../Res/app_typography.dart';

const supportedAudioExtensions = <String>{
  'mp3',
  'wav',
  'm4a',
  'aac',
  'ogg',
  'flac',
};

String formatAudioTimestamp(Duration d) {
  final clamped = d.isNegative ? Duration.zero : d;
  final totalSeconds = clamped.inSeconds;
  final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

String audioFileBasename(String path) {
  final normalized = path.replaceAll('\\', '/');
  final idx = normalized.lastIndexOf('/');
  return idx >= 0 ? normalized.substring(idx + 1) : normalized;
}

String defaultAudioTitleFromPath(String path) {
  final name = audioFileBasename(path);
  final dot = name.lastIndexOf('.');
  final stem = dot > 0 ? name.substring(0, dot) : name;
  return stem.replaceAll(RegExp(r'[_-]+'), ' ').trim();
}

bool isSupportedAudioPath(String path) {
  final dot = path.lastIndexOf('.');
  if (dot < 0 || dot == path.length - 1) return false;
  final ext = path.substring(dot + 1).toLowerCase();
  return supportedAudioExtensions.contains(ext);
}

class ReelMusicAudioSection extends StatefulWidget {
  const ReelMusicAudioSection({
    super.key,
    required this.audioFilePath,
    required this.audioDurationMs,
    required this.audioStartPositionMs,
    required this.musicVolume,
    required this.originalVideoVolume,
    required this.reelDurationSeconds,
    required this.titleController,
    required this.artistController,
    required this.coverPreview,
    required this.hasCoverImage,
    required this.onPickAudio,
    required this.onRemoveAudio,
    required this.onStartPositionChanged,
    required this.onMusicVolumeChanged,
    required this.onOriginalVideoVolumeChanged,
    required this.onPickCover,
    required this.onRemoveCover,
    this.errorText,
  });

  final String? audioFilePath;
  final int? audioDurationMs;
  final int audioStartPositionMs;
  final double musicVolume;
  final double originalVideoVolume;
  final int? reelDurationSeconds;
  final TextEditingController titleController;
  final TextEditingController artistController;
  final Widget coverPreview;
  final bool hasCoverImage;
  final Future<void> Function() onPickAudio;
  final VoidCallback onRemoveAudio;
  final ValueChanged<int> onStartPositionChanged;
  final ValueChanged<double> onMusicVolumeChanged;
  final ValueChanged<double> onOriginalVideoVolumeChanged;
  final VoidCallback onPickCover;
  final VoidCallback onRemoveCover;
  final String? errorText;

  @override
  State<ReelMusicAudioSection> createState() => _ReelMusicAudioSectionState();
}

class _ReelMusicAudioSectionState extends State<ReelMusicAudioSection> {
  AudioPlayer? _player;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<PlayerState>? _stateSub;
  var _isPlaying = false;
  var _position = Duration.zero;
  String? _loadedPath;
  String? _previewError;

  @override
  void initState() {
    super.initState();
    _position = Duration(milliseconds: widget.audioStartPositionMs);
  }

  @override
  void didUpdateWidget(covariant ReelMusicAudioSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.audioFilePath != widget.audioFilePath) {
      _stopAndResetPreview();
      _position = Duration(milliseconds: widget.audioStartPositionMs);
    } else if (oldWidget.musicVolume != widget.musicVolume) {
      _player?.setVolume(widget.musicVolume.clamp(0.0, 1.0));
    } else if (oldWidget.audioStartPositionMs != widget.audioStartPositionMs &&
        !_isPlaying) {
      _position = Duration(milliseconds: widget.audioStartPositionMs);
    }
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _stateSub?.cancel();
    _player?.dispose();
    super.dispose();
  }

  Future<void> _stopAndResetPreview() async {
    _loadedPath = null;
    _previewError = null;
    _isPlaying = false;
    await _player?.stop();
  }

  Future<void> _togglePreview() async {
    final path = widget.audioFilePath?.trim();
    if (path == null || path.isEmpty) return;

    if (_isPlaying) {
      await _player?.pause();
      return;
    }

    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      final player = _player ??= AudioPlayer();
      if (_posSub == null) {
        _posSub = player.positionStream.listen((pos) {
          if (mounted) setState(() => _position = pos);
        });
        _stateSub = player.playerStateStream.listen((state) {
          if (!mounted) return;
          if (state.processingState == ProcessingState.completed) {
            player.seek(Duration(milliseconds: widget.audioStartPositionMs));
            player.pause();
            setState(() => _isPlaying = false);
          } else {
            setState(() => _isPlaying = state.playing);
          }
        });
      }
      if (_loadedPath != path) {
        await player.setFilePath(path);
        _loadedPath = path;
      }
      await player.setVolume(widget.musicVolume.clamp(0.0, 1.0));
      final seekTarget =
          _position < Duration(milliseconds: widget.audioStartPositionMs)
          ? Duration(milliseconds: widget.audioStartPositionMs)
          : _position;
      await player.seek(seekTarget);
      setState(() => _previewError = null);
      await player.play();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
        _previewError = 'Unable to preview audio file.';
      });
    }
  }

  Future<void> _seekPreview(double ms) async {
    final target = Duration(milliseconds: ms.round());
    setState(() => _position = target);
    if (_player != null && _loadedPath == widget.audioFilePath) {
      await _player!.seek(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasAudio =
        widget.audioFilePath != null && widget.audioFilePath!.trim().isNotEmpty;
    final totalDurationMs = math.max(
      widget.audioDurationMs ?? 0,
      widget.audioStartPositionMs,
    );
    final totalDuration = Duration(milliseconds: totalDurationMs);
    final reelDurationMs = (widget.reelDurationSeconds ?? 30) * 1000;
    final startMs = widget.audioStartPositionMs.clamp(0, totalDurationMs);
    final endMs = totalDurationMs > 0
        ? math.min(totalDurationMs, startMs + reelDurationMs)
        : startMs + reelDurationMs;

    final songTitle = widget.titleController.text.trim().isEmpty
        ? (hasAudio
              ? defaultAudioTitleFromPath(widget.audioFilePath!)
              : 'Original audio')
        : widget.titleController.text.trim();
    final artist = widget.artistController.text.trim();

    return DecoratedBox(
      key: const ValueKey('add-reel-music-section'),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FC),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.music_note_rounded,
                  size: 20.r,
                  color: const Color(0xFF181818),
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    'Music & Audio',
                    style: AppTypography.dashboardSummaryHeading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (widget.errorText != null) ...[
              DecoratedBox(
                key: const ValueKey('music-audio-error'),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCE8E6),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8),
                  child: Text(
                    widget.errorText!,
                    style: AppTypography.dashboardMetricComparison.copyWith(
                      color: const Color(0xFFB3261E),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (!hasAudio)
              OutlinedButton.icon(
                key: const ValueKey('add-music-from-device-button'),
                onPressed: widget.onPickAudio,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  backgroundColor: Colors.white,
                ),
                icon: const Icon(Icons.library_music_outlined),
                label: const Text('Add Music from Device'),
              )
            else ...[
              DecoratedBox(
                key: const ValueKey('music-audio-preview-card'),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: const Color(0xFFE7E8EA)),
                ),
                child: Padding(
                  padding: EdgeInsets.all(10.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          SizedBox.square(
                            dimension: 44.r,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(7.r),
                              child: widget.coverPreview,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  songTitle,
                                  style: AppTypography.profileDisplayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (artist.isNotEmpty)
                                  Text(
                                    artist,
                                    style:
                                        AppTypography.profileDashboardSubtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                Text(
                                  audioFileBasename(widget.audioFilePath!),
                                  key: const ValueKey('music-audio-filename'),
                                  style: AppTypography.chartAxisLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          SizedBox.square(
                            dimension: 48,
                            child: IconButton(
                              key: const ValueKey('music-preview-play-pause'),
                              tooltip: _isPlaying
                                  ? 'Pause preview'
                                  : 'Play preview',
                              onPressed: _togglePreview,
                              icon: Icon(
                                _isPlaying
                                    ? Icons.pause_circle_filled_rounded
                                    : Icons.play_circle_filled_rounded,
                                size: 30.r,
                                color: const Color(0xFF181818),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_previewError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _previewError!,
                          style: AppTypography.dashboardMetricComparison
                              .copyWith(color: const Color(0xFFB3261E)),
                        ),
                      ],
                      if (totalDurationMs > 0) ...[
                        Slider(
                          key: const ValueKey('music-preview-progress-slider'),
                          value: _position.inMilliseconds
                              .clamp(0, totalDurationMs)
                              .toDouble(),
                          min: 0,
                          max: totalDurationMs.toDouble(),
                          onChanged: _seekPreview,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              formatAudioTimestamp(_position),
                              style: AppTypography.chartAxisLabel,
                            ),
                            Text(
                              formatAudioTimestamp(totalDuration),
                              key: const ValueKey('music-audio-duration'),
                              style: AppTypography.chartAxisLabel,
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            key: const ValueKey('replace-music-button'),
                            onPressed: widget.onPickAudio,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 48),
                            ),
                            icon: const Icon(Icons.swap_horiz_rounded),
                            label: const Text('Replace Music'),
                          ),
                          TextButton.icon(
                            key: const ValueKey('remove-music-button'),
                            onPressed: () {
                              _stopAndResetPreview();
                              widget.onRemoveAudio();
                            },
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              foregroundColor: const Color(0xFFB3261E),
                            ),
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: const Text('Remove Music'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (totalDurationMs > 0) ...[
                const SizedBox(height: 12),
                Text(
                  'Music Start Position',
                  style: AppTypography.profileDisplayName,
                ),
                const SizedBox(height: 4),
                Text(
                  'Start: ${formatAudioTimestamp(Duration(milliseconds: startMs))}  ·  '
                  'Playback range: ${formatAudioTimestamp(Duration(milliseconds: startMs))}–'
                  '${formatAudioTimestamp(Duration(milliseconds: endMs))}',
                  key: const ValueKey('music-start-range-label'),
                  style: AppTypography.profileDashboardSubtitle,
                ),
                Slider(
                  key: const ValueKey('music-start-position-slider'),
                  value: startMs.toDouble(),
                  min: 0,
                  max: totalDurationMs.toDouble(),
                  onChanged: (v) => widget.onStartPositionChanged(v.round()),
                ),
              ],
            ],
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('music-title-field'),
              controller: widget.titleController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Music Title',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const ValueKey('music-artist-field'),
              controller: widget.artistController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Artist Name',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Music Cover Image (optional)',
              style: AppTypography.profileDisplayName,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                SizedBox.square(
                  key: const ValueKey('add-reel-music-artwork-preview'),
                  dimension: 40.r,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(7.r),
                    child: widget.coverPreview,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    widget.hasCoverImage
                        ? 'Custom music cover selected'
                        : 'Optional · Default music note shown',
                    style: AppTypography.profileDashboardSubtitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.w,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  key: const ValueKey('pick-music-artwork-button'),
                  onPressed: widget.onPickCover,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: Colors.white,
                  ),
                  child: Text(
                    widget.hasCoverImage ? 'Change' : 'Choose from gallery',
                  ),
                ),
                if (widget.hasCoverImage)
                  TextButton(
                    key: const ValueKey('remove-music-artwork-button'),
                    onPressed: widget.onRemoveCover,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: const Text('Remove'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Original Video Volume',
                    style: AppTypography.profileDisplayName,
                  ),
                ),
                Text(
                  '${(widget.originalVideoVolume * 100).round()}%',
                  key: const ValueKey('original-video-volume-label'),
                  style: AppTypography.profileDashboardSubtitle,
                ),
              ],
            ),
            Slider(
              key: const ValueKey('original-video-volume-slider'),
              value: widget.originalVideoVolume.clamp(0.0, 1.0),
              min: 0,
              max: 1,
              onChanged: widget.onOriginalVideoVolumeChanged,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Music Volume',
                    style: AppTypography.profileDisplayName,
                  ),
                ),
                Text(
                  '${(widget.musicVolume * 100).round()}%',
                  key: const ValueKey('music-volume-label'),
                  style: AppTypography.profileDashboardSubtitle,
                ),
              ],
            ),
            Slider(
              key: const ValueKey('music-volume-slider'),
              value: widget.musicVolume.clamp(0.0, 1.0),
              min: 0,
              max: 1,
              onChanged: widget.onMusicVolumeChanged,
            ),
          ],
        ),
      ),
    );
  }
}
