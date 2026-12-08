import 'package:memo_granja/models/avatar_identity.dart';
import 'package:memo_granja/models/progress_snapshot.dart';

class ChildProfile {
  ChildProfile({
    required this.id,
    required this.avatar,
    ProgressSnapshot? progress,
  }) : progress = progress ?? ProgressSnapshot();

  factory ChildProfile.fromJson(Object? value) {
    if (value is! Map<Object?, Object?> || value['id'] is! String) {
      throw const FormatException('Invalid child profile');
    }
    final id = value['id']! as String;
    if (id.isEmpty || !RegExp(r'^profile_[1-9][0-9]*$').hasMatch(id)) {
      throw const FormatException('Invalid child profile ID');
    }
    return ChildProfile(
      id: id,
      avatar: AvatarIdentity.fromJson(value['avatar']),
      progress: ProgressSnapshot.fromJson(value['progress']),
    );
  }

  final String id;
  final AvatarIdentity avatar;
  final ProgressSnapshot progress;

  ChildProfile copyWith({AvatarIdentity? avatar, ProgressSnapshot? progress}) {
    return ChildProfile(
      id: id,
      avatar: avatar ?? this.avatar,
      progress: progress ?? this.progress,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'avatar': avatar.toJson(),
        'progress': progress.toJson(),
      };
}

class ProfileCollection {
  ProfileCollection({
    required List<ChildProfile> profiles,
    this.activeProfileId,
    this.nextProfileNumber = 1,
  })  : profiles = List.unmodifiable(profiles),
        assert(nextProfileNumber > 0);

  ProfileCollection.empty() : this(profiles: const []);

  factory ProfileCollection.fromJson(Object? value) {
    if (value is! Map<Object?, Object?> ||
        value['schema_version'] != 1 ||
        value['profiles'] is! List<Object?>) {
      throw const FormatException('Invalid profiles data');
    }
    final profilesJson = value['profiles']! as List<Object?>;
    final profiles = profilesJson.map(ChildProfile.fromJson).toList();
    if (profiles.length > 4 ||
        profiles.map((profile) => profile.id).toSet().length !=
            profiles.length) {
      throw const FormatException('Invalid profiles data');
    }
    final activeId = value['active_profile_id'];
    if (activeId != null &&
        (activeId is! String ||
            !profiles.any((profile) => profile.id == activeId))) {
      throw const FormatException('Invalid active profile');
    }
    final next = value['next_profile_number'];
    return ProfileCollection(
      profiles: profiles,
      activeProfileId: activeId as String?,
      nextProfileNumber: next is int && next > 0 ? next : _nextNumber(profiles),
    );
  }

  final List<ChildProfile> profiles;
  final String? activeProfileId;
  final int nextProfileNumber;

  ChildProfile? get activeProfile {
    for (final profile in profiles) {
      if (profile.id == activeProfileId) return profile;
    }
    return profiles.isEmpty ? null : profiles.first;
  }

  Map<String, Object?> toJson() => {
        'schema_version': 1,
        'active_profile_id': activeProfileId,
        'next_profile_number': nextProfileNumber,
        'profiles': profiles.map((profile) => profile.toJson()).toList(),
      };

  ProfileCollection copyWith({
    List<ChildProfile>? profiles,
    String? activeProfileId,
    bool clearActiveProfile = false,
    int? nextProfileNumber,
  }) {
    return ProfileCollection(
      profiles: profiles ?? this.profiles,
      activeProfileId:
          clearActiveProfile ? null : activeProfileId ?? this.activeProfileId,
      nextProfileNumber: nextProfileNumber ?? this.nextProfileNumber,
    );
  }

  static int _nextNumber(List<ChildProfile> profiles) {
    var next = 1;
    for (final profile in profiles) {
      final number = int.tryParse(profile.id.substring('profile_'.length));
      if (number != null && number >= next) next = number + 1;
    }
    return next;
  }
}
