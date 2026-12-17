import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Models/profile_record.dart';
import 'dashboard_summary_repository.dart';
import 'profile_reels_repository.dart';

abstract interface class ProfileStorage {
  Future<String?> readRaw();
  Future<void> writeRaw(String value);
}

final class SharedPreferencesProfileStorage implements ProfileStorage {
  const SharedPreferencesProfileStorage({
    this.storageKey = v2Key,
    this.legacyKey = legacyV1Key,
  });

  static const v2Key = 'saved_profiles_state_v2';
  static const legacyV1Key = 'saved_profile_record_v1';

  final String storageKey;
  final String legacyKey;

  @override
  Future<String?> readRaw() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(storageKey) ?? prefs.getString(legacyKey);
  }

  @override
  Future<void> writeRaw(String value) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(storageKey, value);
    if (!ok) {
      throw StateError('Failed to persist profile state.');
    }
    await prefs.remove(legacyKey);
  }
}

final class ProfileLibraryState {
  const ProfileLibraryState({
    required this.profiles,
    required this.activeProfileId,
  });

  final List<ProfileRecord> profiles;
  final String? activeProfileId;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'version': 2,
    'activeProfileId': activeProfileId,
    'profiles': [for (final p in profiles) p.toJson()],
  };
}

final class ProfileRepository {
  ProfileRepository({
    ProfileStorage? storage,
    DashboardSummaryRepository? summaryRepository,
    Future<Directory> Function()? appDocumentsDirectoryProvider,
  }) : _storage = storage ?? const SharedPreferencesProfileStorage(),
       _appDocumentsDirectoryProvider =
           appDocumentsDirectoryProvider ?? getApplicationDocumentsDirectory;

  final ProfileStorage _storage;
  final Future<Directory> Function() _appDocumentsDirectoryProvider;

  ProfileRecord seedProfile() => ProfileRecord(
    id: ProfileRecord.defaultId,
    username: demoProfileUsername,
    displayName: 'REGIT',
    postsCount: 4,
    followersCount: 2417,
    followingCount: 8,
    bio: '🎥 Bringing GTA 6 to Life with AI',
    hashtags: '#gtavi #ai',
    note: 'Unpopular opinion...',
    viewsLast30Days: null,
    isSampleMetrics: true,
    reels: demoProfileReels,
  );

  Future<ProfileLibraryState> loadState() async {
    final raw = await _storage.readRaw();
    if (raw == null || raw.isEmpty) {
      final seed = seedProfile();
      return ProfileLibraryState(profiles: [seed], activeProfileId: seed.id);
    }

    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      final seed = seedProfile();
      return ProfileLibraryState(profiles: [seed], activeProfileId: seed.id);
    }

    if (decoded['profiles'] is List) {
      final profiles = <ProfileRecord>[
        for (final item in decoded['profiles'] as List)
          if (item is Map<String, dynamic>) ProfileRecord.fromJson(item),
      ];
      final rawActiveId = decoded['activeProfileId'] as String?;
      final resolvedActiveId =
          rawActiveId != null && profiles.any((p) => p.id == rawActiveId)
          ? rawActiveId
          : profiles.firstOrNull?.id;
      return ProfileLibraryState(
        profiles: profiles,
        activeProfileId: resolvedActiveId,
      );
    }

    // Migrate legacy single-profile v1 JSON without losing any saved fields.
    final migrated = ProfileRecord.fromJson(
      decoded,
      fallbackReels: demoProfileReels,
    );
    final migratedState = ProfileLibraryState(
      profiles: [migrated],
      activeProfileId: migrated.id,
    );
    await saveState(migratedState);
    return migratedState;
  }

  Future<void> saveState(ProfileLibraryState state) async {
    final encoded = jsonEncode(state.toJson());
    await _storage.writeRaw(encoded);
  }

  Future<String> persistPickedPhoto(String sourcePath) => _persistMediaFile(
    sourcePath,
    subdir: 'profile_photos',
    prefix: 'photo',
    defaultExt: '.jpg',
  );

  Future<String> persistReelVideo(String sourcePath) => _persistMediaFile(
    sourcePath,
    subdir: 'reel_videos',
    prefix: 'video',
    defaultExt: '.mp4',
  );

  Future<String> persistReelPoster(String sourcePath) => _persistMediaFile(
    sourcePath,
    subdir: 'reel_posters',
    prefix: 'poster',
    defaultExt: '.jpg',
  );

  Future<String> persistMusicArtwork(String sourcePath) => _persistMediaFile(
    sourcePath,
    subdir: 'reel_music_artwork',
    prefix: 'artwork',
    defaultExt: '.jpg',
  );

  Future<String> persistReelAudio(String sourcePath) => _persistMediaFile(
    sourcePath,
    subdir: 'reel_audio',
    prefix: 'audio',
    defaultExt: '.mp3',
    streamCopy: true,
  );

  Future<String> _persistMediaFile(
    String sourcePath, {
    required String subdir,
    required String prefix,
    required String defaultExt,
    bool streamCopy = false,
  }) async {
    final trimmed = sourcePath.trim();
    if (trimmed.isEmpty ||
        trimmed.startsWith('assets/') ||
        trimmed.startsWith('http://') ||
        trimmed.startsWith('https://')) {
      return trimmed;
    }
    final appDir = await _appDocumentsDirectoryProvider();
    final targetDir = Directory(
      '${appDir.path}${Platform.pathSeparator}$subdir',
    );
    if (!targetDir.existsSync()) {
      targetDir.createSync(recursive: true);
    }
    final sourceFile = File(trimmed);
    if (!sourceFile.existsSync()) {
      throw const FileSystemException('Selected media file is unavailable.');
    }
    if (sourceFile.parent.path == targetDir.path) {
      return trimmed;
    }
    final dotIndex = trimmed.lastIndexOf('.');
    final ext = dotIndex > trimmed.lastIndexOf(Platform.pathSeparator)
        ? trimmed.substring(dotIndex)
        : defaultExt;
    final destPath =
        '${targetDir.path}${Platform.pathSeparator}${prefix}_${DateTime.now().microsecondsSinceEpoch}$ext';
    if (streamCopy) {
      final reader = sourceFile.openSync(mode: FileMode.read);
      final writer = File(destPath).openSync(mode: FileMode.write);
      try {
        final buffer = Uint8List(64 * 1024);
        while (true) {
          final bytesRead = reader.readIntoSync(buffer);
          if (bytesRead <= 0) break;
          writer.writeFromSync(buffer, 0, bytesRead);
        }
        writer.flushSync();
      } catch (e) {
        try {
          if (File(destPath).existsSync()) File(destPath).deleteSync();
        } catch (_) {}
        rethrow;
      } finally {
        reader.closeSync();
        writer.closeSync();
      }
    } else {
      sourceFile.copySync(destPath);
    }
    return destPath;
  }

  /// Deletes app-owned media files in [candidatePaths] that are no longer
  /// referenced by any saved profile or reel in [committedState].
  /// Gallery originals, bundled assets, and network URLs are never touched.
  Future<void> cleanupUnusedMedia(
    Iterable<String> candidatePaths,
    ProfileLibraryState committedState,
  ) async {
    final candidates = <String>{
      for (final path in candidatePaths)
        if (_isLocalFilePath(path)) path.trim(),
    };
    if (candidates.isEmpty) return;

    final referenced = _collectReferencedPaths(committedState);
    final unreferenced = candidates.difference(referenced);
    if (unreferenced.isEmpty) return;

    final appDir = await _appDocumentsDirectoryProvider();
    final ownedDirs = <String>{
      '${appDir.path}${Platform.pathSeparator}profile_photos',
      '${appDir.path}${Platform.pathSeparator}reel_videos',
      '${appDir.path}${Platform.pathSeparator}reel_posters',
      '${appDir.path}${Platform.pathSeparator}reel_music_artwork',
      '${appDir.path}${Platform.pathSeparator}reel_audio',
    };

    for (final path in unreferenced) {
      final file = File(path);
      if (!ownedDirs.contains(file.parent.path)) continue;
      try {
        if (file.existsSync()) {
          file.deleteSync();
        }
      } catch (_) {
        // Best-effort cleanup after state commit.
      }
    }
  }

  static bool _isLocalFilePath(String path) {
    final trimmed = path.trim();
    return trimmed.isNotEmpty &&
        !trimmed.startsWith('assets/') &&
        !trimmed.startsWith('http://') &&
        !trimmed.startsWith('https://');
  }

  static Set<String> _collectReferencedPaths(ProfileLibraryState state) {
    final refs = <String>{};
    for (final profile in state.profiles) {
      final photo = profile.photoPath?.trim();
      if (photo != null && photo.isNotEmpty) refs.add(photo);
      for (final reel in profile.reels) {
        final video = reel.videoUrl.trim();
        if (video.isNotEmpty) refs.add(video);
        final poster = reel.thumbnailUrl.trim();
        if (poster.isNotEmpty) refs.add(poster);
        final artwork = reel.artworkAsset?.trim();
        if (artwork != null && artwork.isNotEmpty) refs.add(artwork);
        final audioCover = reel.audioCoverPath?.trim();
        if (audioCover != null && audioCover.isNotEmpty) refs.add(audioCover);
        final audioPath = reel.audioFilePath?.trim();
        if (audioPath != null && audioPath.isNotEmpty) refs.add(audioPath);
      }
    }
    return refs;
  }
}
