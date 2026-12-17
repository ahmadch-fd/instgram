import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

enum ProfileContentTab { posts, reels, reposts, tagged }

class ProfileContentTabs extends StatelessWidget {
  const ProfileContentTabs({
    super.key,
    this.selectedTab = ProfileContentTab.reels,
    this.onTabSelected,
  });

  final ProfileContentTab selectedTab;
  final ValueChanged<ProfileContentTab>? onTabSelected;

  @override
  Widget build(BuildContext context) {
    const active = Color(0xFF040608);
    const muted = Color(0xFF686C76);
    final glyphSize = 24.r;

    return ColoredBox(
      color: Colors.white,
      child: SizedBox(
        height: 48,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _ContentTab(
                key: const ValueKey('profile-tab-posts'),
                label: 'Posts',
                selected: selectedTab == ProfileContentTab.posts,
                onTap: onTabSelected == null
                    ? null
                    : () => onTabSelected!(ProfileContentTab.posts),
                icon: _TabAsset(
                  name: 'grid.png',
                  canvas: const Size(228, 252),
                  glyph: const Rect.fromLTWH(37, 41, 145, 177),
                  visibleSize: glyphSize,
                  color: selectedTab == ProfileContentTab.posts
                      ? active
                      : muted,
                  fallback: Icons.grid_on_outlined,
                ),
              ),
            ),
            Expanded(
              child: _ContentTab(
                key: const ValueKey('profile-tab-reels'),
                label: 'Reels',
                selected: selectedTab == ProfileContentTab.reels,
                onTap: onTabSelected == null
                    ? null
                    : () => onTabSelected!(ProfileContentTab.reels),
                icon: _TabAsset(
                  name: 'play.png',
                  canvas: const Size(282, 222),
                  glyph: const Rect.fromLTWH(71, 26, 153, 184),
                  visibleSize: glyphSize,
                  color: selectedTab == ProfileContentTab.reels
                      ? active
                      : muted,
                  fallback: Icons.play_circle_fill,
                ),
              ),
            ),
            Expanded(
              child: _ContentTab(
                key: const ValueKey('profile-tab-reposts'),
                label: 'Reposts',
                selected: selectedTab == ProfileContentTab.reposts,
                onTap: onTabSelected == null
                    ? null
                    : () => onTabSelected!(ProfileContentTab.reposts),
                icon: _TabAsset(
                  name: 'repost.png',
                  canvas: const Size(216, 192),
                  glyph: const Rect.fromLTWH(42, 3, 146, 182),
                  visibleSize: glyphSize,
                  color: selectedTab == ProfileContentTab.reposts
                      ? active
                      : muted,
                  fallback: Icons.repeat_rounded,
                ),
              ),
            ),
            Expanded(
              child: _ContentTab(
                key: const ValueKey('profile-tab-tagged'),
                label: 'Tagged',
                selected: selectedTab == ProfileContentTab.tagged,
                onTap: onTabSelected == null
                    ? null
                    : () => onTabSelected!(ProfileContentTab.tagged),
                icon: Icon(
                  Icons.account_box_outlined,
                  size: 27.r,
                  color: selectedTab == ProfileContentTab.tagged
                      ? active
                      : muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContentTab extends StatelessWidget {
  const _ContentTab({
    super.key,
    required this.label,
    required this.icon,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final Widget icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      button: onTap != null,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(child: icon),
            if (selected)
              const Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  widthFactor: 0.7,
                  child: ColoredBox(
                    color: Color(0xFF040608),
                    child: SizedBox(height: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TabAsset extends StatelessWidget {
  const _TabAsset({
    required this.name,
    required this.canvas,
    required this.glyph,
    required this.visibleSize,
    required this.fallback,
    this.color,
  });

  final String name;
  final Size canvas;
  final Rect glyph;
  final double visibleSize;
  final IconData fallback;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // Scale and center the visible glyph using the PNG's alpha bounds.
    final scale = visibleSize / math.max(glyph.width, glyph.height);
    return SizedBox(
      width: glyph.width * scale,
      height: glyph.height * scale,
      child: Image.asset(
        'assets/images/profile_screen/$name',
        width: canvas.width * scale,
        height: canvas.height * scale,
        color: color,
        excludeFromSemantics: true,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) => Stack(
          children: [
            Positioned(
              left: -glyph.left * scale,
              top: -glyph.top * scale,
              child: child,
            ),
          ],
        ),
        errorBuilder: (context, error, stackTrace) => Center(
          child: Icon(
            fallback,
            size: visibleSize,
            color: color ?? const Color(0xFF040608),
          ),
        ),
      ),
    );
  }
}
