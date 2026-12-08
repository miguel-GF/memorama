import 'dart:async';

import 'package:flutter/material.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/card_pair.dart';
import 'package:memo_granja/models/child_profile.dart';
import 'package:memo_granja/services/audio_service.dart';
import 'package:memo_granja/widgets/avatar_badge.dart';

class CelebrationOverlay extends StatefulWidget {
  const CelebrationOverlay({
    required this.pair,
    this.audioService,
    this.profile,
    super.key,
  });

  final CardPair pair;
  final CelebrationAudioService? audioService;
  final ChildProfile? profile;

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay> {
  late final CelebrationAudioService _audioService;

  @override
  void initState() {
    super.initState();
    _audioService =
        widget.audioService ?? const UnavailableCelebrationAudioService();
    _playAudio(
      available: _audioService.supportsAnimalSound(widget.pair.id),
      cue: (audio) => audio.playAnimalSound(widget.pair.id),
    );
  }

  void _playAudio({
    required bool available,
    required Future<void> Function(CelebrationAudioService) cue,
  }) {
    if (!available) return;
    unawaited(_playAudioSafely(cue));
  }

  Future<void> _playAudioSafely(
    Future<void> Function(CelebrationAudioService) cue,
  ) async {
    try {
      await cue(_audioService);
    } on Object {
      // Audio is supplementary; visual celebration must continue if a
      // platform voice or clip is unavailable.
    }
  }

  @override
  void dispose() {
    unawaited(_stopAudioSafely());
    super.dispose();
  }

  Future<void> _stopAudioSafely() async {
    try {
      await _audioService.stop();
    } on Object {
      // Closing a celebration must not surface an audio platform error.
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Material(
          color: AppColors.canvas,
          elevation: 12,
          borderRadius: BorderRadius.circular(AppRadii.panel),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 420,
              maxHeight: MediaQuery.sizeOf(context).height * .9,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.extraLarge),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: Semantics(
                      button: true,
                      label: 'Cerrar celebración',
                      child: IconButton(
                        constraints: const BoxConstraints(
                          minWidth: 56,
                          minHeight: 56,
                        ),
                        tooltip: 'Cerrar',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ),
                  const Text('✦  ⭐  ✦', style: TextStyle(fontSize: 32)),
                  const SizedBox(height: 12),
                  if (widget.profile != null) ...[
                    AvatarBadge(identity: widget.profile!.avatar, size: 72),
                    const SizedBox(height: 12),
                  ],
                  Text(widget.pair.emoji, style: const TextStyle(fontSize: 96)),
                  const SizedBox(height: 16),
                  _LanguageBubble(
                    language: 'Español',
                    name: widget.pair.spanishName,
                  ),
                  const SizedBox(height: 12),
                  _LanguageBubble(
                    language: 'Inglés',
                    name: widget.pair.englishName,
                  ),
                  const SizedBox(height: 20),
                  _AudioControls(
                    animalAvailable: _audioService.supportsAnimalSound(
                      widget.pair.id,
                    ),
                    animalSoundVariantCount:
                        _audioService.animalSoundVariantCount,
                    speechAvailable: _audioService.supportsSpeech,
                    onAnimalSound: () => _playAudio(
                      available: _audioService.supportsAnimalSound(
                        widget.pair.id,
                      ),
                      cue: (audio) => audio.playAnimalSound(widget.pair.id),
                    ),
                    onSpanish: () => _playAudio(
                      available: _audioService.supportsSpeech,
                      cue: (audio) => audio.speakWord(
                        languageCode: 'es-ES',
                        text: widget.pair.spanishName,
                      ),
                    ),
                    onEnglish: () => _playAudio(
                      available: _audioService.supportsSpeech,
                      cue: (audio) => audio.speakWord(
                        languageCode: 'en-US',
                        text: widget.pair.englishName,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AudioControls extends StatelessWidget {
  const _AudioControls({
    required this.animalAvailable,
    required this.animalSoundVariantCount,
    required this.speechAvailable,
    required this.onAnimalSound,
    required this.onSpanish,
    required this.onEnglish,
  });

  final bool animalAvailable;
  final int animalSoundVariantCount;
  final bool speechAvailable;
  final VoidCallback onAnimalSound;
  final VoidCallback onSpanish;
  final VoidCallback onEnglish;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AudioButton(
          enabled: animalAvailable,
          label: 'Sonido del animal',
          onPressed: onAnimalSound,
        ),
        if (animalAvailable && animalSoundVariantCount > 1) ...[
          const SizedBox(height: 6),
          Text(
            'Cada toque prueba un sonido diferente '
            '($animalSoundVariantCount variantes).',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 14,
            ),
          ),
        ],
        const SizedBox(height: 10),
        _AudioButton(
          enabled: speechAvailable,
          label: 'Español',
          onPressed: onSpanish,
        ),
        const SizedBox(height: 10),
        _AudioButton(
          enabled: speechAvailable,
          label: 'Inglés',
          onPressed: onEnglish,
        ),
        if (!animalAvailable || !speechAvailable) ...[
          const SizedBox(height: 8),
          Text(
            'Audio próximamente',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 14,
            ),
          ),
        ],
      ],
    );
  }
}

class _AudioButton extends StatelessWidget {
  const _AudioButton({
    required this.enabled,
    required this.label,
    required this.onPressed,
  });

  final bool enabled;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: enabled ? 'Escuchar $label' : 'Audio pendiente: $label',
      child: FilledButton.tonalIcon(
        onPressed: enabled ? onPressed : null,
        icon: const Icon(Icons.volume_up_outlined),
        label: Text('Escuchar $label'),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      ),
    );
  }
}

class _LanguageBubble extends StatelessWidget {
  const _LanguageBubble({required this.language, required this.name});

  final String language;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$language: $name',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                language,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
