import 'dart:math';

import 'package:flutter/material.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/card_pair.dart';
import 'package:memo_granja/models/child_profile.dart';
import 'package:memo_granja/models/find_missing_game.dart';
import 'package:memo_granja/widgets/avatar_badge.dart';

class FindMissingScreen extends StatefulWidget {
  const FindMissingScreen({
    required this.pairs,
    this.roundCount = 5,
    this.visibleCount = 3,
    this.profile,
    this.random,
    super.key,
  });

  final List<CardPair> pairs;
  final int roundCount;
  final int visibleCount;
  final ChildProfile? profile;
  final Random? random;

  @override
  State<FindMissingScreen> createState() => _FindMissingScreenState();
}

class _FindMissingScreenState extends State<FindMissingScreen> {
  late final Map<String, CardPair> _pairsById;
  late FindMissingGame _game;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    _pairsById = {for (final pair in widget.pairs) pair.id: pair};
    _game = _newGame();
  }

  FindMissingGame _newGame() {
    return FindMissingGame.fromAnimalIds(
      animalIds: _pairsById.keys.toList(growable: false),
      roundCount: min(widget.roundCount, _pairsById.length),
      visibleCount: min(widget.visibleCount, _pairsById.length - 1),
      random: widget.random,
    );
  }

  void _select(String animalId) {
    final result = _game.select(animalId);
    if (!mounted) return;
    setState(() {
      _feedback = switch (result) {
        FindMissingResult.incorrect => 'Casi. Mira con calma otra vez.',
        FindMissingResult.correct => '¡Muy bien! Falta otro animal.',
        FindMissingResult.completed => '¡Encontraste todos!',
        FindMissingResult.ignored => null,
      };
    });
  }

  void _restart() {
    setState(() {
      _game = _newGame();
      _feedback = null;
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
        title: const Text('¿Cuál animal falta?'),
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
                onSelect: _select,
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
    required this.onSelect,
  });

  final FindMissingRound round;
  final Map<String, CardPair> pairsById;
  final int roundNumber;
  final int totalRounds;
  final String? feedback;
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
          'Mira los animales. ¿Cuál no está?',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.medium),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.medium,
          runSpacing: AppSpacing.small,
          children: [
            for (final id in round.visibleIds)
              _AnimalCard(pair: pairsById[id]!, highlighted: false),
          ],
        ),
        const SizedBox(height: AppSpacing.large),
        if (feedback != null) ...[
          _Feedback(message: feedback!),
          const SizedBox(height: AppSpacing.medium),
        ],
        const Text(
          'Toca el animal que falta',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20),
        ),
        const SizedBox(height: AppSpacing.medium),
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
            final id = round.options[index];
            return _AnimalCard(
              pair: pairsById[id]!,
              highlighted: true,
              onTap: () => onSelect(id),
            );
          },
        ),
      ],
    );
  }
}

class _AnimalCard extends StatelessWidget {
  const _AnimalCard({
    required this.pair,
    required this.highlighted,
    this.onTap,
  });

  final CardPair pair;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.small),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(pair.emoji, style: TextStyle(fontSize: highlighted ? 36 : 42)),
          const SizedBox(height: 4),
          Flexible(
            child: Text(
              '${pair.spanishName} / ${pair.englishName}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: highlighted ? 14 : 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (!highlighted) {
      return Card(child: SizedBox(width: 104, height: 104, child: content));
    }
    return Semantics(
      button: true,
      label: '${pair.spanishName}, ${pair.englishName}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.message});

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
            const Text('🌟', style: TextStyle(fontSize: 80)),
            const SizedBox(height: AppSpacing.medium),
            const Text(
              '¡Encontraste todos!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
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
