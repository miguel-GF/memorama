import 'dart:convert';

import 'package:memo_granja/models/avatar_catalog.dart';
import 'package:memo_granja/models/avatar_identity.dart';
import 'package:memo_granja/models/child_profile.dart';
import 'package:memo_granja/repositories/progress_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ProfileStore {
  Future<String?> read();

  Future<void> write(String value);
}

class SharedPreferencesProfileStore implements ProfileStore {
  const SharedPreferencesProfileStore();

  static const key = 'memo_granja_profiles_v1';

  @override
  Future<String?> read() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(key);
  }

  @override
  Future<void> write(String value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(key, value);
  }
}

class ProfileLimitReached implements Exception {
  const ProfileLimitReached();
}

class ProfileRepository {
  ProfileRepository({
    ProfileStore? store,
    ProgressRepository? legacyProgressRepository,
  })  : _store = store ?? const SharedPreferencesProfileStore(),
        _legacyProgressRepository = legacyProgressRepository;

  static const maxProfiles = 4;

  final ProfileStore _store;
  final ProgressRepository? _legacyProgressRepository;

  Future<ProfileCollection> load() async {
    final encoded = await _store.read();
    if (encoded == null || encoded.isEmpty) return _migrateLegacyProgress();
    try {
      final collection = ProfileCollection.fromJson(jsonDecode(encoded));
      return _normalized(collection);
    } on FormatException {
      return ProfileCollection.empty();
    }
  }

  Future<ProfileCollection> _migrateLegacyProgress() async {
    final legacyRepository = _legacyProgressRepository;
    if (legacyRepository == null) return ProfileCollection.empty();
    final legacy = await legacyRepository.load();
    if (legacy.completedLevels.isEmpty) return ProfileCollection.empty();
    final migrated = ProfileCollection(
      profiles: [
        ChildProfile(
          id: 'profile_1',
          avatar: AvatarIdentity.defaultValue(),
          progress: legacy,
        ),
      ],
      activeProfileId: 'profile_1',
      nextProfileNumber: 2,
    );
    await save(migrated);
    return migrated;
  }

  Future<void> save(ProfileCollection collection) async {
    await _store.write(jsonEncode(collection.toJson()));
  }

  Future<ChildProfile> createProfile({AvatarIdentity? avatar}) async {
    final collection = await load();
    if (collection.profiles.length >= maxProfiles) {
      throw const ProfileLimitReached();
    }
    final id = 'profile_${collection.nextProfileNumber}';
    final profile = ChildProfile(
      id: id,
      avatar: AvatarCatalog.normalize(avatar ?? AvatarIdentity.defaultValue()),
    );
    final nextProfiles = [...collection.profiles, profile];
    await save(
      ProfileCollection(
        profiles: nextProfiles,
        activeProfileId: collection.activeProfileId ?? id,
        nextProfileNumber: collection.nextProfileNumber + 1,
      ),
    );
    return profile;
  }

  Future<void> updateProfile(ChildProfile profile) async {
    final collection = await load();
    final index = collection.profiles.indexWhere(
      (item) => item.id == profile.id,
    );
    if (index < 0) throw ArgumentError.value(profile.id, 'profile.id');
    final nextProfiles = [...collection.profiles]..[index] = profile.copyWith(
        avatar: AvatarCatalog.normalize(profile.avatar),
      );
    await save(collection.copyWith(profiles: nextProfiles));
  }

  Future<void> setActiveProfile(String profileId) async {
    final collection = await load();
    if (!collection.profiles.any((profile) => profile.id == profileId)) {
      throw ArgumentError.value(profileId, 'profileId');
    }
    await save(collection.copyWith(activeProfileId: profileId));
  }

  Future<ProfileCollection> markLevelCompleted({
    required String profileId,
    required String packId,
    required int pairCount,
  }) async {
    final collection = await load();
    final index = collection.profiles.indexWhere(
      (profile) => profile.id == profileId,
    );
    if (index < 0) throw ArgumentError.value(profileId, 'profileId');
    final profile = collection.profiles[index];
    final updated = profile.copyWith(
      progress: profile.progress.markCompleted(packId, pairCount),
    );
    final profiles = [...collection.profiles]..[index] = updated;
    final next = collection.copyWith(profiles: profiles);
    await save(next);
    return next;
  }

  Future<void> deleteProfile(String profileId) async {
    final collection = await load();
    final profiles = collection.profiles
        .where((profile) => profile.id != profileId)
        .toList(growable: false);
    if (profiles.length == collection.profiles.length) return;
    final activeId = collection.activeProfileId == profileId
        ? (profiles.isEmpty ? null : profiles.first.id)
        : collection.activeProfileId;
    await save(
      ProfileCollection(
        profiles: profiles,
        activeProfileId: activeId,
        nextProfileNumber: collection.nextProfileNumber,
      ),
    );
  }

  ProfileCollection _normalized(ProfileCollection collection) {
    final profiles = collection.profiles
        .map(
          (profile) =>
              profile.copyWith(avatar: AvatarCatalog.normalize(profile.avatar)),
        )
        .toList(growable: false);
    final activeId =
        profiles.any((profile) => profile.id == collection.activeProfileId)
            ? collection.activeProfileId
            : null;
    return ProfileCollection(
      profiles: profiles,
      activeProfileId: activeId,
      nextProfileNumber: maxNextNumber(collection),
    );
  }

  int maxNextNumber(ProfileCollection collection) {
    var next = collection.nextProfileNumber;
    for (final profile in collection.profiles) {
      final number = int.tryParse(profile.id.substring('profile_'.length));
      if (number != null && number >= next) next = number + 1;
    }
    return next;
  }
}
