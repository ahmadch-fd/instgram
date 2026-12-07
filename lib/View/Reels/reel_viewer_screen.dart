import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../Models/reel.dart';
import '../../Res/app_typography.dart';
import '../../Res/reel_formatters.dart';
import '../Profile/widgets/profile_avatar.dart';

class ReelViewerScreen extends StatelessWidget {
  const ReelViewerScreen({super.key, required this.reel});

  final Reel reel;

  @override
  Widget build(BuildContext context) {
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
              Expanded(child: _ReelMedia(reel: reel)),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.45,
                ),
                child: _ViewerFooter(viewCount: reel.viewCount),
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
    final metricFont = AppTypography.profileReelViewCount.fontSize!;
    final scaledMetric = MediaQuery.textScalerOf(context).scale(metricFont);

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          reel.thumbnailUrl,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => ColoredBox(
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
                        math.max(48.0, scaledMetric * 4),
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
              icon: _ViewerGlyph('01_back_arrow.png', size: 34.r),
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
          SizedBox.square(
            dimension: 48,
            child: Center(child: _ViewerGlyph('02_plus.png', size: 27.r)),
          ),
        ],
      ),
    );
  }
}

class _ReelMetadata extends StatelessWidget {
  const _ReelMetadata({required this.reel});

  final Reel reel;

  @override
  Widget build(BuildContext context) {
    final avatarAsset = reel.avatarAsset;
    final caption = reel.caption;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ProfileAvatar(
              size: 36.r,
              photo: avatarAsset == null ? null : AssetImage(avatarAsset),
            ),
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
                          reel.audioTitle ?? 'Original audio',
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
    final metrics = reel.metrics;
    final entries = [
      ('Likes', '03_heart.png', metrics.likes),
      ('Comments', '04_comment.png', metrics.comments),
      ('Reposts', '05_repost.png', metrics.reposts),
      ('Shares', '06_send.png', metrics.shares),
      ('Saves', '07_bookmark.png', metrics.saves),
    ];
    final metricStyle = AppTypography.profileReelViewCount;
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(metricStyle.fontSize!) *
        metricStyle.height!;
    const menuHeight = 24.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final artworkSize = math.min(34.r, constraints.maxHeight * 0.2);
        final artworkInset = math.min(8.0, constraints.maxHeight * 0.05);
        // Remove discretionary space before reducing glyph sizes. A very short
        // viewport can scroll the rail without obscuring the Back button.
        final fixedHeight =
            entries.length * (lineHeight + 4) +
            menuHeight +
            artworkSize +
            artworkInset;
        final iconSize =
            ((constraints.maxHeight - fixedHeight) / entries.length).clamp(
              16.r,
              28.r,
            );
        final gap =
            ((constraints.maxHeight - fixedHeight - iconSize * entries.length) /
                    (entries.length + 1))
                .clamp(0.0, 13.0);

        return Column(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    children: [
                      for (final (label, asset, count) in entries) ...[
                        Semantics(
                          label: '$label, ${formatReelMetric(count)}',
                          excludeSemantics: true,
                          child: Column(
                            children: [
                              _ViewerGlyph(asset, size: iconSize),
                              const SizedBox(height: 3),
                              Text(
                                formatReelMetric(count),
                                style: metricStyle,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: gap),
                      ],
                      SizedBox(
                        height: menuHeight,
                        child: Center(
                          child: Semantics(
                            label: 'More options',
                            child: _ViewerGlyph('08_menu.png', size: 20.r),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: gap + artworkInset),
            _AudioArtwork(asset: reel.artworkAsset, size: artworkSize),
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
    final artwork = asset;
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
    return Semantics(
      label: 'Audio artwork',
      child: SizedBox.square(
        dimension: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7.r),
          child: artwork == null
              ? fallback
              : Image.asset(
                  artwork,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}

class _ViewerFooter extends StatelessWidget {
  const _ViewerFooter({required this.viewCount});

  final int viewCount;

  @override
  Widget build(BuildContext context) {
    final scaledLabel = MediaQuery.textScalerOf(context)
        .scale(AppTypography.reelViewerAction.fontSize!);
    final stackActions = scaledLabel > 20;
    final metrics = Row(
      children: [
        Expanded(
          child: _FooterAction(
            icon: Icons.visibility_outlined,
            label: '${formatReelViews(viewCount)} views',
          ),
        ),
        SizedBox(width: 6.w),
        const Expanded(
          child: _FooterAction(icon: Icons.trending_up_rounded, label: 'Boost'),
        ),
      ],
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xFF16131C),
        border: Border(top: BorderSide(color: Color(0xFF393242))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(12.w, 9, 12.w, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  primary: false,
                  child: stackActions
                      ? Column(
                          children: [
                            const _CreatorTools(),
                            const SizedBox(height: 5),
                            metrics,
                          ],
                        )
                      : Row(
                          children: [
                            const Expanded(child: _CreatorTools()),
                            SizedBox(width: 10.w),
                            Expanded(child: metrics),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Demo data',
                textAlign: TextAlign.center,
                style: AppTypography.reelViewerSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreatorTools extends StatelessWidget {
  const _CreatorTools();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_awesome_outlined,
            color: colors.onPrimaryContainer,
            size: 17.r,
          ),
          SizedBox(width: 6.w),
          Flexible(
            child: Text(
              'Creator tools',
              textAlign: TextAlign.center,
              style: AppTypography.reelViewerAction.copyWith(
                color: colors.onPrimaryContainer,
              ),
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

class _ViewerGlyph extends StatelessWidget {
  const _ViewerGlyph(this.asset, {required this.size});

  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/reels_screen/$asset',
      width: size,
      height: size,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
      excludeFromSemantics: true,
    );
  }
}
