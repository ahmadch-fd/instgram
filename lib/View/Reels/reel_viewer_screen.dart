import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../Models/profile_record.dart';
import '../../Models/reel.dart';
import '../../Res/app_typography.dart';
import '../../Res/reel_formatters.dart';
import '../../View_Model/provider/profile_provider.dart';
import '../Profile/widgets/profile_avatar.dart';
import 'reel_insights_screen.dart';
import 'widgets/reel_asset_icon.dart';
import 'widgets/reel_video_player.dart';

class ReelViewerScreen extends StatelessWidget {
  const ReelViewerScreen({super.key, required this.reel});

  final Reel reel;

  Reel? _resolveReel(BuildContext context) {
    try {
      final provider = context.watch<ProfileProvider>();
      final profile = provider.activeProfile;
      if (profile != null) {
        for (final item in profile.reels) {
          if (item.id == reel.id) return item;
        }
      }
      for (final candidate in provider.profiles) {
        for (final item in candidate.reels) {
          if (item.id == reel.id) return item;
        }
      }
      return null;
    } on ProviderNotFoundException {
      // Standalone test without ProfileProvider.
      return reel;
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeReel = _resolveReel(context);
    if (activeReel == null) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
        ),
        child: Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Text(
                        'This reel is no longer available.',
                        textAlign: TextAlign.center,
                        style: AppTypography.reelViewerCaption,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              Expanded(child: _ReelMedia(reel: activeReel)),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.45,
                ),
                child: _ViewerFooter(
                  viewCount: activeReel.viewCount,
                  isDemo: activeReel.isDemo,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReelMedia extends StatelessWidget {
  const _ReelMedia({required this.reel});

  final Reel reel;

  @override
  Widget build(BuildContext context) {
    final metricFont = AppTypography.reelViewerMetric.fontSize!;
    final scaledMetric = MediaQuery.textScalerOf(context).scale(metricFont);

    return Stack(
      fit: StackFit.expand,
      children: [
        ReelVideoPlayer(
          key: ValueKey(reel.id),
          videoUrl: reel.videoUrl,
          posterUrl: reel.thumbnailUrl,
          audioFilePath: reel.audioFilePath,
          audioStartPositionMs: reel.audioStartPositionMs,
          musicVolume: reel.musicVolume,
          originalVideoVolume: reel.originalVideoVolume,
          posterFallback: ColoredBox(
            color: const Color(0xFF211B2D),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Text(
                  'Poster unavailable',
                  textAlign: TextAlign.center,
                  style: AppTypography.reelViewerCaption,
                ),
              ),
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xB3000000),
                Colors.transparent,
                Color(0x18000000),
                Color(0xED000000),
              ],
              stops: [0, 0.25, 0.57, 1],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                Colors.transparent,
                Color(0x70000000),
              ],
              stops: [0, 0.68, 1],
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Column(
            children: [
              const _ViewerHeader(),
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 10.w, 12),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final railWidth = math.min(
                        constraints.maxWidth * 0.34,
                        48.0 * math.max(1.0, scaledMetric / metricFont),
                      );
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.bottomStart,
                              child: SingleChildScrollView(
                                primary: false,
                                reverse: true,
                                child: _ReelMetadata(reel: reel),
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          SizedBox(
                            width: railWidth,
                            child: _ActionRail(reel: reel),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ViewerHeader extends StatelessWidget {
  const _ViewerHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 48,
            child: IconButton(
              tooltip: 'Back',
              onPressed: () => Navigator.of(context).maybePop(),
              padding: EdgeInsets.zero,
              icon: const ReelAssetIcon(ReelIcon.back),
            ),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              'Your reels',
              style: AppTypography.reelViewerTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox.square(
            dimension: 48,
            child: Center(child: ReelAssetIcon(ReelIcon.plus)),
          ),
        ],
      ),
    );
  }
}

class _ReelMetadata extends StatelessWidget {
  const _ReelMetadata({required this.reel});

  final Reel reel;

  ProfileRecord? _resolveOwnerProfile(BuildContext context) {
    try {
      final provider = context.watch<ProfileProvider>();
      final active = provider.activeProfile;
      if (active != null && active.reels.any((r) => r.id == reel.id)) {
        return active;
      }
      for (final profile in provider.profiles) {
        if (profile.reels.any((r) => r.id == reel.id)) {
          return profile;
        }
      }
      if (active != null &&
          reel.username != null &&
          active.username == reel.username) {
        return active;
      }
    } on ProviderNotFoundException {
      return null;
    }
    return null;
  }

  ImageProvider? _resolveFallbackAvatar(String? path) {
    final trimmed = path?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    if (trimmed.startsWith('assets/')) return AssetImage(trimmed);
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return NetworkImage(trimmed);
    }
    return FileImage(File(trimmed));
  }

  @override
  Widget build(BuildContext context) {
    final ownerProfile = _resolveOwnerProfile(context);
    final photo =
        ownerProfile?.resolvePhotoProvider() ??
        _resolveFallbackAvatar(reel.avatarAsset);
    final caption = reel.caption;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ProfileAvatar(size: 36.r, photo: photo),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reel.username ?? 'Creator',
                    style: AppTypography.reelViewerAuthor,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(
                        Icons.music_note_rounded,
                        color: const Color(0xFFE2DDEC),
                        size: 14.r,
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          reel.resolvedAudioLabel,
                          style: AppTypography.reelViewerSecondary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (caption != null && caption.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            caption,
            style: AppTypography.reelViewerCaption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}

class _ActionRail extends StatelessWidget {
  const _ActionRail({required this.reel});

  final Reel reel;

  @override
  Widget build(BuildContext context) {
    final metrics = reel.isDemo ? const ReelMetrics() : reel.metrics;
    final entries = [
      ('Likes', ReelIcon.heart, metrics.likes),
      ('Comments', ReelIcon.comment, metrics.comments),
      ('Reposts', ReelIcon.repost, metrics.reposts),
      ('Shares', ReelIcon.send, metrics.shares),
      ('Saves', ReelIcon.bookmark, metrics.saves),
    ];
    final metricStyle = AppTypography.reelViewerMetric;
    final tallestIcon = entries
        .map((entry) => entry.$2.heightForWidth(entry.$2.width.r))
        .reduce(math.max);
    const countGap = 4.0;
    const insightsSlot = 48.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final artworkSize = math.min(34.r, constraints.maxHeight * 0.2);
        // Use the space around the former 24 dp slot for the larger hit area.
        final artworkInset = (constraints.maxHeight * 0.055 - 12).clamp(
          0.0,
          8.0,
        );
        final painter = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.maybeLocaleOf(context),
        );
        final measuredStyle = MediaQuery.boldTextOf(context)
            ? metricStyle.copyWith(fontWeight: FontWeight.bold)
            : metricStyle;
        var countHeight = 0.0;
        for (final (_, _, rawCount) in entries) {
          final display = rawCount == null ? '—' : formatCompactCount(rawCount);
          painter.text = TextSpan(text: display, style: measuredStyle);
          painter.layout(maxWidth: constraints.maxWidth);
          countHeight = math.max(countHeight, painter.height);
        }
        painter.dispose();

        final availableRows =
            constraints.maxHeight - insightsSlot - artworkSize - artworkInset;
        // Preserve glyph sizes until the space between the rows is exhausted.
        final iconScale =
            ((availableRows / entries.length - countHeight - countGap) /
                    tallestIcon)
                .clamp(0.65, 1.0);
        final glyphLane = tallestIcon * iconScale;
        final rowHeight = glyphLane + countGap + countHeight;
        final gap =
            ((availableRows - rowHeight * entries.length) /
                    (entries.length - 1))
                .clamp(0.0, math.max(0.0, 72.0 - rowHeight))
                .toDouble();

        return Column(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    children: [
                      Column(
                        spacing: gap,
                        children: [
                          for (final (label, icon, rawCount) in entries)
                            Semantics(
                              label: '$label, ${formatReelMetric(rawCount)}',
                              excludeSemantics: true,
                              child: Padding(
                                // Center differently shaped glyphs in the
                                // same lane while keeping their label gap.
                                padding: EdgeInsets.symmetric(
                                  vertical: math.max(
                                    0.0,
                                    (glyphLane -
                                            icon.heightForWidth(
                                              icon.width.r * iconScale,
                                            )) /
                                        2,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    ReelAssetIcon(icon, scale: iconScale),
                                    const SizedBox(height: countGap),
                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minHeight: countHeight,
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          rawCount == null
                                              ? '—'
                                              : formatCompactCount(rawCount),
                                          style: metricStyle,
                                          maxLines: 1,
                                          softWrap: false,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox.square(
                        dimension: insightsSlot,
                        child: IconButton(
                          tooltip: 'Reel insights',
                          padding: EdgeInsets.zero,
                          onPressed: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => ReelInsightsScreen(
                                reel: reel,
                                reelId: reel.id,
                                entryMode: ReelInsightsEntryMode.viewer,
                              ),
                            ),
                          ),
                          icon: const ReelAssetIcon(ReelIcon.menu),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: artworkInset),
            _AudioArtwork(
              asset: reel.resolvedAudioCoverPath,
              size: artworkSize,
            ),
          ],
        );
      },
    );
  }
}

class _AudioArtwork extends StatelessWidget {
  const _AudioArtwork({required this.asset, required this.size});

  final String? asset;
  final double size;

  @override
  Widget build(BuildContext context) {
    final artwork = asset?.trim();
    final colors = Theme.of(context).colorScheme;
    final fallback = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.music_note_rounded,
          color: colors.onSurfaceVariant,
          size: 18.r,
        ),
      ),
    );
    Widget content;
    if (artwork == null || artwork.isEmpty) {
      content = fallback;
    } else if (artwork.startsWith('assets/')) {
      content = Image.asset(
        artwork,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (artwork.startsWith('http://') ||
        artwork.startsWith('https://')) {
      content = Image.network(
        artwork,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      );
    } else {
      content = Image.file(
        File(artwork),
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return Semantics(
      label: 'Audio artwork',
      child: SizedBox.square(
        dimension: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7.r),
          child: content,
        ),
      ),
    );
  }
}

class _ViewerFooter extends StatelessWidget {
  const _ViewerFooter({required this.viewCount, this.isDemo = false});

  final int viewCount;
  final bool isDemo;

  @override
  Widget build(BuildContext context) {
    final labelSize = AppTypography.reelViewerAction.fontSize!;
    final textScale =
        MediaQuery.textScalerOf(context).scale(labelSize) / labelSize;
    final enlarged = textScale > 1.5;
    return ColoredBox(
      color: const Color(0xFF0D0E10),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          primary: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final actionsWidth = math.min(
                  174.0 * math.max(1.0, textScale),
                  constraints.maxWidth * (enlarged ? 0.50 : 0.56),
                );
                return Row(
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: math.max(
                          0.0,
                          constraints.maxWidth - actionsWidth - 8.w,
                        ),
                      ),
                      child: const _EditsPill(),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: actionsWidth,
                      child: Row(
                        spacing: 10.w,
                        children: [
                          Expanded(
                            flex: enlarged ? 1 : 2,
                            child: _FooterAction(
                              icon: Icons.visibility_outlined,
                              label: isDemo
                                  ? 'No analytics available'
                                  : '${formatReelViews(viewCount)} views',
                            ),
                          ),
                          const Expanded(
                            child: _FooterAction(
                              icon: Icons.trending_up_rounded,
                              label: 'Boost',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _EditsPill extends StatelessWidget {
  const _EditsPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _EditsLogo(),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Get inspired on Edits',
              style: AppTypography.reelViewerAction.copyWith(
                color: const Color(0xFF0D0E10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditsLogo extends StatelessWidget {
  const _EditsLogo();

  @override
  Widget build(BuildContext context) {
    // The visible mark occupies 981 Ã— 803 pixels in the 1254px PNG.
    final height = 18.r;
    final scale = height / 803;
    final canvas = 1254 * scale;
    return SizedBox(
      width: 981 * scale,
      height: height,
      child: Stack(
        children: [
          Positioned(
            left: -119 * scale,
            top: -249 * scale,
            child: Image.asset(
              'assets/images/reels_screen/Gradient Bracket Logo Trio.png',
              width: canvas,
              height: canvas,
              fit: BoxFit.contain,
              cacheWidth: (canvas * MediaQuery.devicePixelRatioOf(context))
                  .ceil(),
              excludeFromSemantics: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterAction extends StatelessWidget {
  const _FooterAction({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 19.r),
          const SizedBox(height: 3),
          Text(
            label,
            style: AppTypography.reelViewerAction,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
