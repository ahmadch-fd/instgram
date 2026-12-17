import 'package:flutter/foundation.dart';

import '../../Models/profile_record.dart';
import '../../Models/reel.dart';
import '../../Repository/profile_repository.dart';

final class ProfileProvider extends ChangeNotifier {
  ProfileProvider({
    required ProfileRepository repository,
    ProfileRecord? initialProfile,
  }) : _repository = repository {
    final seed = initialProfile ?? repository.seedProfile();
    _profiles = [seed];
    _activeProfileId = seed.id;
  }

  final ProfileRepository _repository;
  late List<ProfileRecord> _profiles;
  String? _activeProfileId;
  bool _isLoaded = false;
  bool _isSaving = false;
  String? _lastError;
  int _idCounter = 0;

  List<ProfileRecord> get profiles => List.unmodifiable(_profiles);
  String? get activeProfileId => _activeProfileId;

  ProfileRecord? get activeProfile {
    if (_profiles.isEmpty) return null;
    final activeId = _activeProfileId;
    if (activeId != null) {
      for (final profile in _profiles) {
        if (profile.id == activeId) return profile;
      }
    }
    return _profiles.first;
  }

  ProfileRecord get profile => activeProfile ?? _repository.seedProfile();
  bool get hasProfiles => _profiles.isNotEmpty;
  bool get isLoaded => _isLoaded;
  bool get isSaving => _isSaving;
  String? get lastError => _lastError;

  String nextProfileId() =>
      'profile_${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}';

  String nextReelId() =>
      'reel_${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}';

  Future<void> load() async {
    try {
      final state = await _repository.loadState();
      _profiles = List<ProfileRecord>.of(state.profiles);
      _activeProfileId = state.activeProfileId;
      _lastError = null;
    } catch (error) {
      _lastError = error.toString();
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<bool> saveProfile(
    ProfileRecord updated, {
    bool makeActive = true,
  }) async {
    if (_isSaving) return false;
    _isSaving = true;
    _lastError = null;

    final nextProfiles = List<ProfileRecord>.of(_profiles);
    final existingIndex = nextProfiles.indexWhere((p) => p.id == updated.id);
    final previous = existingIndex >= 0 ? _profiles[existingIndex] : null;
    if (existingIndex >= 0) {
      nextProfiles[existingIndex] = updated;
    } else {
      nextProfiles.add(updated);
    }
    final nextActiveId = makeActive
        ? updated.id
        : (_activeProfileId ?? updated.id);
    final nextState = ProfileLibraryState(
      profiles: nextProfiles,
      activeProfileId: nextActiveId,
    );

    try {
      await _repository.saveState(nextState);
      _profiles = nextProfiles;
      _activeProfileId = nextActiveId;
      _isSaving = false;
      if (previous != null) {
        await _repository.cleanupUnusedMedia(
          _mediaPathsForProfile(previous),
          nextState,
        );
      }
      notifyListeners();
      return true;
    } catch (error) {
      _isSaving = false;
      _lastError = error.toString();
      return false;
    }
  }

  Future<bool> deleteProfile(String profileId) async {
    if (_isSaving) return false;
    _isSaving = true;
    _lastError = null;

    final deletedProfile = _profiles
        .where((p) => p.id == profileId)
        .firstOrNull;
    final nextProfiles = [
      for (final p in _profiles)
        if (p.id != profileId) p,
    ];
    final nextActiveId = _activeProfileId == profileId
        ? nextProfiles.firstOrNull?.id
        : _activeProfileId;
    final nextState = ProfileLibraryState(
      profiles: nextProfiles,
      activeProfileId: nextActiveId,
    );

    try {
      await _repository.saveState(nextState);
      _profiles = nextProfiles;
      _activeProfileId = nextActiveId;
      _isSaving = false;
      if (deletedProfile != null) {
        await _repository.cleanupUnusedMedia(
          _mediaPathsForProfile(deletedProfile),
          nextState,
        );
      }
      notifyListeners();
      return true;
    } catch (error) {
      _isSaving = false;
      _lastError = error.toString();
      return false;
    }
  }

  Future<bool> selectActiveProfile(String profileId) async {
    if (_isSaving || !_profiles.any((p) => p.id == profileId)) return false;
    _isSaving = true;
    _lastError = null;
    try {
      await _repository.saveState(
        ProfileLibraryState(profiles: _profiles, activeProfileId: profileId),
      );
      _activeProfileId = profileId;
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (error) {
      _isSaving = false;
      _lastError = error.toString();
      return false;
    }
  }

  Future<String> persistPickedPhoto(String sourcePath) =>
      _repository.persistPickedPhoto(sourcePath);

  Future<String> persistReelVideo(String sourcePath) =>
      _repository.persistReelVideo(sourcePath);

  Future<String> persistReelPoster(String sourcePath) =>
      _repository.persistReelPoster(sourcePath);

  Future<String> persistMusicArtwork(String sourcePath) =>
      _repository.persistMusicArtwork(sourcePath);

  Future<String> persistReelAudio(String sourcePath) =>
      _repository.persistReelAudio(sourcePath);

  Future<bool> addReelToProfile(String profileId, Reel reel) async {
    if (_isSaving) return false;
    final index = _profiles.indexWhere((p) => p.id == profileId);
    if (index < 0) {
      _lastError = 'Profile not found.';
      return false;
    }
    final target = _profiles[index];
    if (target.reels.any((r) => r.id == reel.id)) {
      _lastError = 'Duplicate reel ID.';
      return false;
    }

    _isSaving = true;
    _lastError = null;
    final nextProfiles = List<ProfileRecord>.of(_profiles);
    nextProfiles[index] = target.copyWith(reels: [reel, ...target.reels]);

    try {
      await _repository.saveState(
        ProfileLibraryState(
          profiles: nextProfiles,
          activeProfileId: _activeProfileId,
        ),
      );
      _profiles = nextProfiles;
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (error) {
      _isSaving = false;
      _lastError = error.toString();
      return false;
    }
  }

  /// Updates an existing reel in [profileId] by its stable [Reel.id] without
  /// creating duplicates, then cleans up any replaced app-owned media files.
  Future<bool> updateReelInProfile(String profileId, Reel updatedReel) async {
    if (_isSaving) return false;
    final profileIndex = _profiles.indexWhere((p) => p.id == profileId);
    if (profileIndex < 0) {
      _lastError = 'Profile not found.';
      return false;
    }
    final target = _profiles[profileIndex];
    final reelIndex = target.reels.indexWhere((r) => r.id == updatedReel.id);
    if (reelIndex < 0) {
      _lastError = 'Reel not found.';
      return false;
    }

    _isSaving = true;
    _lastError = null;
    final previousReel = target.reels[reelIndex];
    final nextReels = List<Reel>.of(target.reels);
    nextReels[reelIndex] = updatedReel;
    final nextProfiles = List<ProfileRecord>.of(_profiles);
    nextProfiles[profileIndex] = target.copyWith(reels: nextReels);
    final nextState = ProfileLibraryState(
      profiles: nextProfiles,
      activeProfileId: _activeProfileId,
    );

    try {
      await _repository.saveState(nextState);
      _profiles = nextProfiles;
      _isSaving = false;
      await _repository.cleanupUnusedMedia([
        previousReel.videoUrl,
        previousReel.thumbnailUrl,
        if (previousReel.artworkAsset != null) previousReel.artworkAsset!,
        if (previousReel.audioCoverPath != null) previousReel.audioCoverPath!,
        if (previousReel.audioFilePath != null) previousReel.audioFilePath!,
      ], nextState);
      notifyListeners();
      return true;
    } catch (error) {
      _isSaving = false;
      _lastError = error.toString();
      return false;
    }
  }

  /// Deletes the reel with [reelId] from [profileId] and cleans up any
  /// app-owned media files no longer referenced by any saved profile or reel.
  Future<bool> deleteReelFromProfile(String profileId, String reelId) async {
    if (_isSaving) return false;
    final profileIndex = _profiles.indexWhere((p) => p.id == profileId);
    if (profileIndex < 0) {
      _lastError = 'Profile not found.';
      return false;
    }
    final target = _profiles[profileIndex];
    final existingReel = target.reels.where((r) => r.id == reelId).firstOrNull;
    if (existingReel == null) {
      _lastError = 'Reel not found.';
      return false;
    }

    _isSaving = true;
    _lastError = null;
    final nextReels = [
      for (final r in target.reels)
        if (r.id != reelId) r,
    ];
    final nextProfiles = List<ProfileRecord>.of(_profiles);
    nextProfiles[profileIndex] = target.copyWith(reels: nextReels);
    final nextState = ProfileLibraryState(
      profiles: nextProfiles,
      activeProfileId: _activeProfileId,
    );

    try {
      await _repository.saveState(nextState);
      _profiles = nextProfiles;
      _isSaving = false;
      await _repository.cleanupUnusedMedia([
        existingReel.videoUrl,
        existingReel.thumbnailUrl,
        if (existingReel.artworkAsset != null) existingReel.artworkAsset!,
        if (existingReel.audioCoverPath != null) existingReel.audioCoverPath!,
        if (existingReel.audioFilePath != null) existingReel.audioFilePath!,
      ], nextState);
      notifyListeners();
      return true;
    } catch (error) {
      _isSaving = false;
      _lastError = error.toString();
      return false;
    }
  }

  static Iterable<String> _mediaPathsForProfile(ProfileRecord profile) sync* {
    if (profile.photoPath != null) yield profile.photoPath!;
    for (final reel in profile.reels) {
      yield reel.videoUrl;
      yield reel.thumbnailUrl;
      if (reel.artworkAsset != null) yield reel.artworkAsset!;
      if (reel.audioCoverPath != null) yield reel.audioCoverPath!;
      if (reel.audioFilePath != null) yield reel.audioFilePath!;
    }
  }
}
