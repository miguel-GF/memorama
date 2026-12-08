import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/card_pair.dart';
import 'package:memo_granja/models/child_profile.dart';
import 'package:memo_granja/models/sound_match_game.dart';
import 'package:memo_granja/services/audio_service.dart';
import 'package:memo_granja/widgets/avatar_badge.dart';

class SoundMatchScreen extends StatefulWidget {
  const SoundMatchScreen({
    required this.pairs,
    this.audioService,
    this.profile,
    this.roundCount = 5,
    this.optionsPerRound = 3,
    this.random,
    super.key,
  });

  final List<CardPair> pairs;
  final CelebrationAudioService? audioService;
  final ChildProfile? profile;
  final int roundCount;
  final int optionsPerRound;
  final Random? random;

  @override
  State<SoundMatchScreen> createState() => _SoundMatchScreenState();
}

class _SoundMatchScreenState extends State<SoundMatchScreen> {
  late final Map<String, CardPair> _pairsById;
  late final CelebrationAudioService _audioService;
  late SoundMatchGame _game;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    _pairsById = {for (final pair in widget.pairs) pair.id: pair};
    _audioService =
        widget.audioService ?? const UnavailableCelebrationAudioService();
    _game = _newGame();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_playCurrentSound());
    });
  }

  @override
  void dispose() {
    unawaited(_audioService.stop());
    super.dispose();
  }

  SoundMatchGame _newGame() {
    if (_pairsById.length < 2) {
      throw ArgumentError.value(
        widget.pairs,
        'pairs',
        'must contain two pairs',
      );
    }
    final ids = _pairsById.keys.toList(growable: false);
    final roundCount = min(widget.roundCount, ids.length);
    final optionsPerRound = min(widget.optionsPerRound, ids.length);
    return SoundMatchGame.fromAnimalIds(
      animalIds: ids,
      roundCount: roundCount,
      optionsPerRound: optionsPerRound,
      random: widget.random,
    );
  }

  Future<void> _playCurrentSound() async {
    final round = _game.currentRound;
    if (round == null || !_audioService.supportsAnimalSound(round.targetId)) {
      return;
    }
    await _audioService.playAnimalSound(round.targetId);
  }

  void _selectAnimal(String animalId) {
    final result = _game.select(animalId);
    if (!mounted) return;
    setState(() {
      _feedback = switch (result) {
        SoundMatchResult.incorrect => 'Casi. Escucha otra vez.',
        SoundMatchResult.correct => '¡Muy bien!',
        SoundMatchResult.completed => '¡Completaste todas las rondas!',
        SoundMatchResult.ignored => null,
      };
    });
    if (result == SoundMatchResult.incorrect ||
        result == SoundMatchResult.correct) {
      unawaited(_playCurrentSound());
    }
  }

  void _restart() {
    setState(() {
      _game = _newGame();
      _feedback = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_playCurrentSound());
    });
  }

  @override
  Widget build(BuildContext context) {
    final round = _game.currentRound;
    return Scaffold(
      appBar: AppBar(
        leading: widget.profile == null
            ? null
            : Padding(
                padding: const EdgeInsets.all(6),
                child: AvatarBadge(identity: widget.profile!.avatar, size: 40),
              ),
        title: const Text('¿Quién hace ese sonido?'),
      ),
      body: SafeArea(
        child: round == null
            ? _CompletedView(score: _game.score, onRestart: _restart)
            : _RoundView(
                round: round,
                pairsById: _pairsById,
                roundNumber: _game.roundNumber,
                totalRounds: _game.totalRounds,
                feedback: _feedback,
                audioAvailable: _audioService.supportsAnimalSound(
                  round.targetId,
                ),
                onSound: () => unawaited(_playCurrentSound()),
                onSelect: _selectAnimal,
              ),
      ),
    );
  }
}

class _RoundView extends StatelessWidget {
  const _RoundView({
    required this.round,
    required this.pairsById,
    required this.roundNumber,
    required this.totalRounds,
    required this.feedback,
    required this.audioAvailable,
    required this.onSound,
    required this.onSelect,
  });

  final SoundMatchRound round;
  final Map<String, CardPair> pairsById;
  final int roundNumber;
  final int totalRounds;
  final String? feedback;
  final bool audioAvailable;
  final VoidCallback onSound;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.large),
      children: [
        Text(
          'Ronda $roundNumber de $totalRounds',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.small),
        LinearProgressIndicator(value: roundNumber / totalRounds),
        const SizedBox(height: AppSpacing.large),
        const Text(
          'Escucha y toca el animal correcto.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.medium),
        SizedBox(
          height: 76,
          child: Semantics(
            button: true,
            enabled: audioAvailable,
            label: 'Escuchar el sonido del animal',
            child: FilledButton.icon(
              onPressed: audioAvailable ? onSound : null,
              icon: const Icon(Icons.volume_up_rounded, size: 34),
              label: Text(
                audioAvailable ? 'ESCUCHAR SONIDO' : 'AUDIO PRÓXIMAMENTE',
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        if (feedback != null) ...[
          _FeedbackMessage(message: feedback!),
          const SizedBox(height: AppSpacing.medium),
        ],
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.05,
          ),
          itemCount: round.options.length,
          itemBuilder: (context, index) {
            final animalId = round.options[index];
            final pair = pairsById[animalId];
            if (pair == null) return const SizedBox.shrink();
            return _AnimalOption(pair: pair, onTap: () => onSelect(animalId));
          },
        ),
      ],
    );
  }
}

class _AnimalOption extends StatelessWidget {
  const _AnimalOption({required this.pair, required this.onTap});

  final CardPair pair;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${pair.spanishName}, ${pair.englishName}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.small),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(pair.emoji, style: const TextStyle(fontSize: 54)),
                const SizedBox(height: 4),
                Text(
                  '${pair.spanishName} / ${pair.englishName}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedbackMessage extends StatelessWidget {
  const _FeedbackMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.medium),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

class _CompletedView extends StatelessWidget {
  const _CompletedView({required this.score, required this.onRestart});

  final int score;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 80)),
            const SizedBox(height: AppSpacing.medium),
            const Text(
              '¡Completaste todas las rondas!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.small),
            Text('Aciertos: $score', style: const TextStyle(fontSize: 22)),
            const SizedBox(height: AppSpacing.large),
            SizedBox(
              height: 76,
              child: FilledButton.icon(
                onPressed: onRestart,
                icon: const Icon(Icons.replay_rounded, size: 34),
                label: const Text('OTRA RONDA', style: TextStyle(fontSize: 22)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
