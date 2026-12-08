import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/models/avatar_identity.dart';
import 'package:memo_granja/repositories/profile_repository.dart';
import 'package:memo_granja/repositories/progress_repository.dart';

void main() {
  test('keeps progress isolated between local profiles', () async {
    final store = _MemoryProfileStore();
    final repository = ProfileRepository(store: store);
    final first = await repository.createProfile();
    final second = await repository.createProfile(
      avatar: const AvatarIdentity(
        animalId: 'dog',
        colorId: 'violet',
        accessoryId: 'star_pin',
      ),
    );

    await repository.markLevelCompleted(
      profileId: second.id,
      packId: 'farm',
      pairCount: 8,
    );
    final collection = await repository.load();

    expect(collection.activeProfileId, first.id);
    expect(collection.profiles.first.progress.completedLevels, isEmpty);
    expect(
      collection.profiles
          .firstWhere((profile) => profile.id == second.id)
          .progress
          .isCompleted('farm', 8),
      isTrue,
    );
    expect(
      collection.profiles
          .firstWhere((profile) => profile.id == second.id)
          .avatar,
      const AvatarIdentity(
        animalId: 'dog',
        colorId: 'violet',
        accessoryId: 'star_pin',
      ),
    );
  });

  test('limits local profiles to four and keeps IDs stable after delete',
      () async {
    final repository = ProfileRepository(store: _MemoryProfileStore());
    final profiles = [
      for (var index = 0; index < ProfileRepository.maxProfiles; index++)
        await repository.createProfile(),
    ];

    expect(profiles.map((profile) => profile.id), [
      'profile_1',
      'profile_2',
      'profile_3',
      'profile_4',
    ]);
    expect(repository.createProfile(), throwsA(isA<ProfileLimitReached>()));

    await repository.deleteProfile(profiles[1].id);
    final replacement = await repository.createProfile();
    expect(replacement.id, 'profile_5');
  });

  test('invalid avatar IDs fall back without losing the profile', () async {
    final store = _MemoryProfileStore('''
      {"schema_version":1,"active_profile_id":"profile_1",
       "next_profile_number":2,"profiles":[{"id":"profile_1",
       "avatar":{"animal_id":"unknown","color_id":"unknown","accessory_id":"unknown"},
       "progress":{"completed_levels":["farm:4"]}}]}
    ''');
    final profile =
        (await ProfileRepository(store: store).load()).activeProfile!;

    expect(profile.avatar, AvatarIdentity.defaultValue());
    expect(profile.progress.isCompleted('farm', 4), isTrue);
  });

  test('migrates the previous single-progress store into the first profile',
      () async {
    final legacy = ProgressRepository(
      store: _MemoryProgressStore(
        '{"completed_levels":["farm:8"]}',
      ),
    );
    final repository = ProfileRepository(
      store: _MemoryProfileStore(),
      legacyProgressRepository: legacy,
    );

    final collection = await repository.load();

    expect(collection.activeProfile?.id, 'profile_1');
    expect(collection.activeProfile?.progress.isCompleted('farm', 8), isTrue);
    expect((await repository.load()).profiles, hasLength(1));
  });
}

class _MemoryProfileStore implements ProfileStore {
  _MemoryProfileStore([this.value]);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String next) async => value = next;
}

class _MemoryProgressStore implements ProgressStore {
  _MemoryProgressStore(this.value);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String next) async => value = next;
}
