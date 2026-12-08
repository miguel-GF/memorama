import 'package:flutter/material.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/child_profile.dart';
import 'package:memo_granja/repositories/profile_repository.dart';
import 'package:memo_granja/screens/profile_editor_screen.dart';
import 'package:memo_granja/widgets/avatar_badge.dart';

class ProfileSelectionScreen extends StatefulWidget {
  const ProfileSelectionScreen({
    required this.onProfileSelected,
    this.repository,
    super.key,
  });

  final ValueChanged<ChildProfile> onProfileSelected;
  final ProfileRepository? repository;

  @override
  State<ProfileSelectionScreen> createState() => _ProfileSelectionScreenState();
}

class _ProfileSelectionScreenState extends State<ProfileSelectionScreen> {
  late final ProfileRepository _repository;
  late Future<ProfileCollection> _profilesFuture;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProfileRepository();
    _profilesFuture = _repository.load();
  }

  void _reload() {
    setState(() {
      _profilesFuture = _repository.load();
    });
  }

  Future<void> _openEditor({ChildProfile? profile}) async {
    final saved = await Navigator.of(context).push<ChildProfile>(
      MaterialPageRoute<ChildProfile>(
        builder: (_) =>
            ProfileEditorScreen(repository: _repository, profile: profile),
      ),
    );
    if (!mounted || saved == null) return;
    _reload();
  }

  Future<void> _select(ChildProfile profile) async {
    await _repository.setActiveProfile(profile.id);
    if (!mounted) return;
    widget.onProfileSelected(profile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('¿Quién va a jugar?')),
      body: FutureBuilder<ProfileCollection>(
        future: _profilesFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('No pudimos cargar los perfiles.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final collection = snapshot.data!;
          return _ProfileList(
            profiles: collection.profiles,
            onSelect: _select,
            onEdit: (profile) => _openEditor(profile: profile),
            onCreate: () => _openEditor(),
          );
        },
      ),
    );
  }
}

class _ProfileList extends StatelessWidget {
  const _ProfileList({
    required this.profiles,
    required this.onSelect,
    required this.onEdit,
    required this.onCreate,
  });

  final List<ChildProfile> profiles;
  final ValueChanged<ChildProfile> onSelect;
  final ValueChanged<ChildProfile> onEdit;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final canCreate = profiles.length < ProfileRepository.maxProfiles;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.large),
      children: [
        const Text(
          'Elige tu avatar para ver tus propios avances.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.large),
        for (var index = 0; index < profiles.length; index++) ...[
          _ProfileTile(
            profile: profiles[index],
            label: 'Perfil ${index + 1}',
            onSelect: () => onSelect(profiles[index]),
            onEdit: () => onEdit(profiles[index]),
          ),
          const SizedBox(height: AppSpacing.medium),
        ],
        if (canCreate)
          SizedBox(
            height: 76,
            child: OutlinedButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_circle_outline, size: 32),
              label: Text(
                profiles.isEmpty ? 'CREAR MI AVATAR' : 'AGREGAR PERFIL',
                style: const TextStyle(fontSize: 22),
              ),
            ),
          )
        else
          const Text(
            'Puedes usar hasta 4 perfiles locales.',
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.profile,
    required this.label,
    required this.onSelect,
    required this.onEdit,
  });

  final ChildProfile profile;
  final String label;
  final VoidCallback onSelect;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label, toca para jugar',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onSelect,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.medium),
            child: Row(
              children: [
                AvatarBadge(identity: profile.avatar, size: 84),
                const SizedBox(width: AppSpacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${profile.progress.completedLevels.length} niveles completados',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  tooltip: 'Editar avatar',
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
