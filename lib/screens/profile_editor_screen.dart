import 'package:flutter/material.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/avatar_catalog.dart';
import 'package:memo_granja/models/avatar_identity.dart';
import 'package:memo_granja/models/child_profile.dart';
import 'package:memo_granja/repositories/profile_repository.dart';
import 'package:memo_granja/widgets/avatar_badge.dart';

class ProfileEditorScreen extends StatefulWidget {
  const ProfileEditorScreen({
    required this.repository,
    this.profile,
    super.key,
  });

  final ProfileRepository repository;
  final ChildProfile? profile;

  @override
  State<ProfileEditorScreen> createState() => _ProfileEditorScreenState();
}

class _ProfileEditorScreenState extends State<ProfileEditorScreen> {
  late AvatarIdentity _avatar;
  var _step = 0;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _avatar = widget.profile?.avatar ?? AvatarIdentity.defaultValue();
  }

  void _next() {
    if (_step < 2) {
      setState(() => _step++);
    } else {
      _save();
    }
  }

  void _back() {
    if (_step == 0) {
      Navigator.of(context).pop();
    } else {
      setState(() => _step--);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final saved = widget.profile == null
          ? await widget.repository.createProfile(avatar: _avatar)
          : widget.profile!.copyWith(avatar: _avatar);
      if (widget.profile != null) {
        await widget.repository.updateProfile(saved);
      }
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } on ProfileLimitReached {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ya tienes 4 perfiles locales.')),
      );
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No pudimos guardar este avatar.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.profile == null ? 'Crear avatar' : 'Editar avatar'),
        leading: BackButton(onPressed: _back),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.large),
        children: [
          Center(
            child: AvatarBadge(identity: _avatar, size: 128, showLabel: true),
          ),
          const SizedBox(height: AppSpacing.large),
          Text(
            _stepTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.medium),
          if (_step == 0)
            _AnimalChoices(onSelected: _chooseAnimal)
          else if (_step == 1)
            _ColorChoices(avatar: _avatar, onSelected: _chooseColor)
          else
            _AccessoryChoices(avatar: _avatar, onSelected: _chooseAccessory),
          const SizedBox(height: AppSpacing.large),
          SizedBox(
            height: 76,
            child: FilledButton.icon(
              onPressed: _saving ? null : _next,
              icon: Icon(_step == 2 ? Icons.check : Icons.arrow_forward),
              label: Text(
                _saving
                    ? 'GUARDANDO…'
                    : _step == 2
                        ? 'GUARDAR AVATAR'
                        : 'CONTINUAR',
                style: const TextStyle(fontSize: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _stepTitle => switch (_step) {
        0 => 'Elige un animal',
        1 => 'Elige un color',
        _ => 'Elige un accesorio',
      };

  void _chooseAnimal(String id) =>
      setState(() => _avatar = _avatar.copyWith(animalId: id));

  void _chooseColor(String id) =>
      setState(() => _avatar = _avatar.copyWith(colorId: id));

  void _chooseAccessory(String id) =>
      setState(() => _avatar = _avatar.copyWith(accessoryId: id));
}

class _AnimalChoices extends StatelessWidget {
  const _AnimalChoices({required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.15,
      ),
      itemCount: AvatarCatalog.animals.length,
      itemBuilder: (context, index) {
        final animal = AvatarCatalog.animals[index];
        return _ChoiceButton(
          label: '${animal.spanishName} / ${animal.englishName}',
          selected: false,
          onPressed: () => onSelected(animal.id),
          child: Text(animal.emoji, style: const TextStyle(fontSize: 54)),
        );
      },
    );
  }
}

class _ColorChoices extends StatelessWidget {
  const _ColorChoices({required this.avatar, required this.onSelected});

  final AvatarIdentity avatar;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: .9,
      ),
      itemCount: AvatarCatalog.colors.length,
      itemBuilder: (context, index) {
        final color = AvatarCatalog.colors[index];
        return _ChoiceButton(
          label: color.spanishName,
          selected: color.id == avatar.colorId,
          onPressed: () => onSelected(color.id),
          child: AvatarBadge(
            identity: avatar.copyWith(colorId: color.id, accessoryId: 'none'),
            size: 62,
          ),
        );
      },
    );
  }
}

class _AccessoryChoices extends StatelessWidget {
  const _AccessoryChoices({required this.avatar, required this.onSelected});

  final AvatarIdentity avatar;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.05,
      ),
      itemCount: AvatarCatalog.accessories.length,
      itemBuilder: (context, index) {
        final accessory = AvatarCatalog.accessories[index];
        return _ChoiceButton(
          label: accessory.spanishName,
          selected: accessory.id == avatar.accessoryId,
          onPressed: () => onSelected(accessory.id),
          child: accessory.symbol.isEmpty
              ? const Icon(Icons.block, size: 42)
              : Text(accessory.symbol, style: const TextStyle(fontSize: 42)),
        );
      },
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onPressed,
    required this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.all(AppSpacing.small),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.outline,
            width: selected ? 3 : 1,
          ),
          backgroundColor: selected ? AppColors.primarySoft : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            child,
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
