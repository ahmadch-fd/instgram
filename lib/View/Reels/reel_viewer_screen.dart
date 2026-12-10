import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../Models/reel.dart';
import '../../Res/app_typography.dart';
import '../../Res/reel_formatters.dart';
import '../Profile/widgets/profile_avatar.dart';
import 'reel_insights_screen.dart';
import 'widgets/reel_asset_icon.dart';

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
    final metricFont = AppTypography.reelViewerMetric.fontSize!;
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
      ('Likes', ReelIcon.heart, formatReelMetric(metrics.likes)),
      ('Comments', ReelIcon.comment, formatReelMetric(metrics.comments)),
      ('Reposts', ReelIcon.repost, formatReelMetric(metrics.reposts)),
      ('Shares', ReelIcon.send, formatReelMetric(metrics.shares)),
      ('Saves', ReelIcon.bookmark, formatReelMetric(metrics.saves)),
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
        for (final (_, _, count) in entries) {
          painter.text = TextSpan(text: count, style: measuredStyle);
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
                          for (final (label, icon, count) in entries)
                            Semantics(
                              label: '$label, $count',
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
                                      child: Text(
                                        count,
                                        style: metricStyle,
                                        textAlign: TextAlign.center,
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
                              label: '${formatReelViews(viewCount)} views',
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
