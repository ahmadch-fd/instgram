import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'reel.dart';

/// Shared creator profile state rendered on ProfileScreen and edited in settings.
final class ProfileRecord {
  const ProfileRecord({
    this.id = defaultId,
    required this.username,
    required this.displayName,
    required this.postsCount,
    required this.followersCount,
    required this.followingCount,
    required this.bio,
    required this.hashtags,
    this.photoPath,
    this.note,
    this.viewsLast30Days,
    this.isSampleMetrics = true,
    this.reels = const [],
  });

  static const defaultId = 'default-profile';

  factory ProfileRecord.fromJson(
    Map<String, dynamic> json, {
    List<Reel>? fallbackReels,
  }) {
    final rawReels = json['reels'];
    final parsedReels = rawReels is List
        ? [
            for (final item in rawReels)
              if (item is Map<String, dynamic>) Reel.fromJson(item),
          ]
        : (fallbackReels ?? const <Reel>[]);

    return ProfileRecord(
      id: (json['id'] as String?) ?? defaultId,
      username: json['username'] as String,
      displayName: json['displayName'] as String,
      photoPath: json['photoPath'] as String?,
      postsCount: json['postsCount'] as int,
      followersCount: json['followersCount'] as int,
      followingCount: json['followingCount'] as int,
      bio: json['bio'] as String,
      hashtags: json['hashtags'] as String,
      note: json['note'] as String?,
      viewsLast30Days: json['viewsLast30Days'] as int?,
      isSampleMetrics: json['isSampleMetrics'] as bool? ?? true,
      reels: parsedReels,
    );
  }

  final String id;
  final String username;
  final String displayName;
  final String? photoPath;
  final int postsCount;
  final int followersCount;
  final int followingCount;
  final String bio;
  final String hashtags;
  final String? note;
  final int? viewsLast30Days;
  final bool isSampleMetrics;
  final List<Reel> reels;

  ImageProvider? resolvePhotoProvider() {
    final path = photoPath?.trim();
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('assets/')) return AssetImage(path);
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return NetworkImage(path);
    }
    return FileImage(File(path));
  }

  ProfileRecord copyWith({
    String? id,
    String? username,
    String? displayName,
    Object? photoPath = _unset,
    int? postsCount,
    int? followersCount,
    int? followingCount,
    String? bio,
    String? hashtags,
    Object? note = _unset,
    Object? viewsLast30Days = _unset,
    bool? isSampleMetrics,
    List<Reel>? reels,
  }) => ProfileRecord(
    id: id ?? this.id,
    username: username ?? this.username,
    displayName: displayName ?? this.displayName,
    photoPath: identical(photoPath, _unset)
        ? this.photoPath
        : photoPath as String?,
    postsCount: postsCount ?? this.postsCount,
    followersCount: followersCount ?? this.followersCount,
    followingCount: followingCount ?? this.followingCount,
    bio: bio ?? this.bio,
    hashtags: hashtags ?? this.hashtags,
    note: identical(note, _unset) ? this.note : note as String?,
    viewsLast30Days: identical(viewsLast30Days, _unset)
        ? this.viewsLast30Days
        : viewsLast30Days as int?,
    isSampleMetrics: isSampleMetrics ?? this.isSampleMetrics,
    reels: reels ?? this.reels,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'username': username,
    'displayName': displayName,
    'photoPath': photoPath,
    'postsCount': postsCount,
    'followersCount': followersCount,
    'followingCount': followingCount,
    'bio': bio,
    'hashtags': hashtags,
    'note': note,
    'viewsLast30Days': viewsLast30Days,
    'isSampleMetrics': isSampleMetrics,
    'reels': [for (final reel in reels) reel.toJson()],
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProfileRecord &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          username == other.username &&
          displayName == other.displayName &&
          photoPath == other.photoPath &&
          postsCount == other.postsCount &&
          followersCount == other.followersCount &&
          followingCount == other.followingCount &&
          bio == other.bio &&
          hashtags == other.hashtags &&
          note == other.note &&
          viewsLast30Days == other.viewsLast30Days &&
          isSampleMetrics == other.isSampleMetrics &&
          reels.length == other.reels.length &&
          reels.indexed.every((e) => e.$2 == other.reels[e.$1]);

  @override
  int get hashCode => Object.hash(
    id,
    username,
    displayName,
    photoPath,
    postsCount,
    followersCount,
    followingCount,
    bio,
    hashtags,
    note,
    viewsLast30Days,
    isSampleMetrics,
    Object.hashAll(reels),
  );
}

const _unset = Object();
