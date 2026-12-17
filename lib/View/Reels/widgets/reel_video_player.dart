import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'reel_poster_image.dart';

/// Plays a reel video from a local file, asset, or network URL, falling back
/// to [ReelPosterImage] while loading or when video playback is unavailable.
/// When [audioFilePath] is provided, synchronizes an accompanying audio track
/// with play/pause, seek, loop, app lifecycle, and independent volume levels.
class ReelVideoPlayer extends StatefulWidget {
  const ReelVideoPlayer({
    super.key,
    required this.videoUrl,
    required this.posterUrl,
    this.autoPlay = true,
    this.looping = true,
    this.posterFallback,
    this.audioFilePath,
    this.audioStartPositionMs = 0,
    this.musicVolume = 1.0,
    this.originalVideoVolume = 1.0,
  });

  final String videoUrl;
  final String posterUrl;
  final bool autoPlay;
  final bool looping;
  final Widget? posterFallback;
  final String? audioFilePath;
  final int audioStartPositionMs;
  final double musicVolume;
  final double originalVideoVolume;

  @override
  State<ReelVideoPlayer> createState() => _ReelVideoPlayerState();
}

class _ReelVideoPlayerState extends State<ReelVideoPlayer>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  AudioPlayer? _audioPlayer;
  Duration? _audioDuration;
  Duration _lastVideoPosition = Duration.zero;
  var _initialized = false;
  var _failed = false;
  var _wasPlayingBeforePause = false;
  var _isResyncingAudio = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initMedia();
  }

  @override
  void didUpdateWidget(covariant ReelVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl ||
        oldWidget.audioFilePath != widget.audioFilePath ||
        oldWidget.audioStartPositionMs != widget.audioStartPositionMs) {
      _disposeMedia();
      _initMedia();
    } else {
      if (oldWidget.originalVideoVolume != widget.originalVideoVolume) {
        _controller?.setVolume(widget.originalVideoVolume.clamp(0.0, 1.0));
      }
      if (oldWidget.musicVolume != widget.musicVolume) {
        _audioPlayer?.setVolume(widget.musicVolume.clamp(0.0, 1.0));
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      final controller = _controller;
      _wasPlayingBeforePause =
          controller != null && _initialized && controller.value.isPlaying;
      if (_wasPlayingBeforePause) {
        controller?.pause();
        _audioPlayer?.pause();
        if (mounted) setState(() {});
      }
    } else if (state == AppLifecycleState.resumed && _wasPlayingBeforePause) {
      _wasPlayingBeforePause = false;
      final controller = _controller;
      if (controller != null && _initialized) {
        controller.play();
        _playAudioSynced(controller.value.position);
        if (mounted) setState(() {});
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeMedia();
    super.dispose();
  }

  void _disposeMedia() {
    final controller = _controller;
    _controller = null;
    controller?.removeListener(_onVideoTick);
    controller?.dispose();
    final audio = _audioPlayer;
    _audioPlayer = null;
    _audioDuration = null;
    _lastVideoPosition = Duration.zero;
    _initialized = false;
    _failed = false;
    audio?.stop();
    audio?.dispose();
  }

  VideoPlayerController? _createController(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('assets/')) {
      return VideoPlayerController.asset(trimmed);
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return VideoPlayerController.networkUrl(Uri.parse(trimmed));
    }
    return VideoPlayerController.file(File(trimmed));
  }

  Future<void> _initMedia() async {
    final controller = _createController(widget.videoUrl);
    if (controller == null) {
      if (mounted) setState(() => _failed = true);
      return;
    }
    _controller = controller;
    try {
      await controller.initialize();
      await controller.setLooping(widget.looping);
      await controller.setVolume(widget.originalVideoVolume.clamp(0.0, 1.0));
      await _initAudioIfNeeded();
      if (!mounted || _controller != controller) return;
      controller.addListener(_onVideoTick);
      if (widget.autoPlay) {
        await controller.play();
        await _playAudioSynced(Duration.zero);
      }
      if (!mounted || _controller != controller) return;
      setState(() => _initialized = true);
    } catch (_) {
      if (!mounted || _controller != controller) return;
      setState(() => _failed = true);
    }
  }

  Future<void> _initAudioIfNeeded() async {
    final rawAudio = widget.audioFilePath?.trim();
    if (rawAudio == null || rawAudio.isEmpty) return;
    final file = File(rawAudio);
    if (!file.existsSync()) return;

    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      final player = AudioPlayer();
      final duration = await player.setFilePath(rawAudio);
      if (!mounted || _controller == null) {
        await player.dispose();
        return;
      }
      _audioPlayer = player;
      _audioDuration = duration;
      await player.setVolume(widget.musicVolume.clamp(0.0, 1.0));
      await player.seek(Duration(milliseconds: widget.audioStartPositionMs));
    } catch (_) {
      // Missing or undecodable audio should not break video playback.
    }
  }

  Duration _targetAudioOffset(Duration videoPos) {
    final start = Duration(milliseconds: widget.audioStartPositionMs);
    final target = start + videoPos;
    final dur = _audioDuration;
    if (dur != null && dur > Duration.zero && target >= dur) {
      return dur;
    }
    return target;
  }

  Future<void> _playAudioSynced(Duration videoPos) async {
    final audio = _audioPlayer;
    if (audio == null) return;
    final target = _targetAudioOffset(videoPos);
    final dur = _audioDuration;
    if (dur != null && target >= dur) {
      await audio.pause();
      return;
    }
    try {
      await audio.seek(target);
      await audio.play();
    } catch (_) {}
  }

  void _onVideoTick() {
    final controller = _controller;
    final audio = _audioPlayer;
    if (controller == null || audio == null || !_initialized) return;

    final videoPos = controller.value.position;
    final loopedBack =
        _lastVideoPosition > const Duration(milliseconds: 500) &&
        videoPos + const Duration(milliseconds: 300) < _lastVideoPosition;
    _lastVideoPosition = videoPos;

    if (!controller.value.isPlaying || _isResyncingAudio) return;

    final target = _targetAudioOffset(videoPos);
    final dur = _audioDuration;
    if (dur != null && target >= dur) {
      if (audio.playing) {
        audio.pause();
      }
      return;
    }

    final driftMs = (audio.position - target).inMilliseconds.abs();
    if (loopedBack || driftMs > 450 || !audio.playing) {
      _isResyncingAudio = true;
      unawaited(
        audio
            .seek(target)
            .then((_) {
              if (mounted &&
                  _controller == controller &&
                  controller.value.isPlaying &&
                  !audio.playing) {
                return audio.play();
              }
              return null;
            })
            .catchError((_) => null)
            .whenComplete(() => _isResyncingAudio = false),
      );
    }
  }

  void _togglePlayback() {
    final controller = _controller;
    if (controller == null || !_initialized) return;
    if (controller.value.isPlaying) {
      controller.pause();
      _audioPlayer?.pause();
    } else {
      controller.play();
      _playAudioSynced(controller.value.position);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final poster = ReelPosterImage(
      thumbnailUrl: widget.posterUrl,
      fit: BoxFit.cover,
      placeholder: widget.posterFallback,
    );

    final controller = _controller;
    if (_failed ||
        controller == null ||
        !_initialized ||
        !controller.value.isInitialized) {
      return poster;
    }

    final size = controller.value.size;
    final videoWidth = size.width > 0 ? size.width : 9.0;
    final videoHeight = size.height > 0 ? size.height : 16.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _togglePlayback,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: videoWidth,
              height: videoHeight,
              child: VideoPlayer(controller),
            ),
          ),
          if (!controller.value.isPlaying)
            const Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0x66000000),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
