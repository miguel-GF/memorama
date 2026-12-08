import 'dart:math';

import 'package:flutter/material.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/card_pair.dart';
import 'package:memo_granja/models/child_profile.dart';
import 'package:memo_granja/models/farm_order_game.dart';
import 'package:memo_granja/widgets/avatar_badge.dart';

class FarmOrderScreen extends StatefulWidget {
  const FarmOrderScreen({
    required this.pairs,
    this.itemCount = 4,
    this.profile,
    this.random,
    super.key,
  });

  final List<CardPair> pairs;
  final int itemCount;
  final ChildProfile? profile;
  final Random? random;

  @override
  State<FarmOrderScreen> createState() => _FarmOrderScreenState();
}

class _FarmOrderScreenState extends State<FarmOrderScreen> {
  late final List<CardPair> _pairs;
  late final Map<String, CardPair> _pairsById;
  late FarmOrderGame _game;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    if (widget.pairs.length < 2 || widget.itemCount < 2) {
      throw ArgumentError('FarmOrderScreen needs at least two pairs');
    }
    _pairs =
        widget.pairs.take(min(widget.itemCount, widget.pairs.length)).toList();
    _pairsById = {for (final pair in _pairs) pair.id: pair};
    _game = _newGame();
  }

  FarmOrderGame _newGame() {
    final items = [
      for (var index = 0; index < _pairs.length; index++)
        FarmOrderItem(id: _pairs[index].id, rank: index + 1),
    ];
    return FarmOrderGame.shuffled(items: items, random: widget.random);
  }

  void _place(String itemId) {
    final result = _game.place(itemId);
    if (!mounted) return;
    setState(() {
      _feedback = switch (result) {
        FarmOrderResult.wrongPosition =>
          'Mira los puntitos: empieza por el que tiene menos.',
        FarmOrderResult.placed => '¡Bien! Sigue con el siguiente.',
        FarmOrderResult.completed => '¡Orden perfecto!',
        FarmOrderResult.ignored => null,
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
    return Scaffold(
      appBar: AppBar(
        leading: widget.profile == null
            ? null
            : Padding(
                padding: const EdgeInsets.all(6),
                child: AvatarBadge(identity: widget.profile!.avatar, size: 40),
              ),
        title: const Text('Ordena la granja'),
      ),
      body: SafeArea(
        child: _game.isComplete
            ? _CompletedOrderView(onRestart: _restart)
            : _OrderView(
                game: _game,
                pairsById: _pairsById,
                feedback: _feedback,
                onPlace: _place,
              ),
      ),
    );
  }
}

class _OrderView extends StatelessWidget {
  const _OrderView({
    required this.game,
    required this.pairsById,
    required this.feedback,
    required this.onPlace,
  });

  final FarmOrderGame game;
  final Map<String, CardPair> pairsById;
  final String? feedback;
  final ValueChanged<String> onPlace;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 4 : 2;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.large),
          children: [
            const Text(
              'Ponlos de menos a más puntitos.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.large),
            const Text(
              'Tu orden',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.small),
            _PlacedOrder(game: game, pairsById: pairsById),
            const SizedBox(height: AppSpacing.large),
            if (feedback != null) ...[
              _OrderFeedback(message: feedback!),
              const SizedBox(height: AppSpacing.medium),
            ],
            const Text(
              'Toca una tarjeta para colocarla',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: AppSpacing.medium),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.9,
              ),
              itemCount: game.availableItems.length,
              itemBuilder: (context, index) {
                final item = game.availableItems[index];
                final pair = pairsById[item.id]!;
                return _OrderOption(
                  pair: pair,
                  rank: item.rank,
                  onTap: () => onPlace(item.id),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _PlacedOrder extends StatelessWidget {
  const _PlacedOrder({required this.game, required this.pairsById});

  final FarmOrderGame game;
  final Map<String, CardPair> pairsById;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in game.placedItems)
          _PlacedItem(pair: pairsById[item.id]!, rank: item.rank),
        for (var index = game.placedCount; index < game.items.length; index++)
          const _EmptySlot(),
      ],
    );
  }
}

class _OrderOption extends StatelessWidget {
  const _OrderOption({
    required this.pair,
    required this.rank,
    required this.onTap,
  });

  final CardPair pair;
  final int rank;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${pair.spanishName}, $rank puntitos',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.small),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(pair.emoji, style: const TextStyle(fontSize: 52)),
                const SizedBox(height: 6),
                _Dots(rank: rank),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlacedItem extends StatelessWidget {
  const _PlacedItem({required this.pair, required this.rank});

  final CardPair pair;
  final int rank;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${pair.spanishName}, colocado en la posición $rank',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: AppColors.primary),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            children: [
              Text(pair.emoji, style: const TextStyle(fontSize: 32)),
              _Dots(rank: rank, small: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: AppColors.outline),
        ),
        child: const Center(
          child: Text(
            '?',
            style: TextStyle(fontSize: 28, color: AppColors.inkMuted),
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.rank, this.small = false});

  final int rank;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Text(
      '●' * rank,
      semanticsLabel: '$rank puntitos',
      style: TextStyle(
        color: AppColors.secondary,
        fontSize: small ? 14 : 20,
        letterSpacing: small ? 1 : 2,
      ),
    );
  }
}

class _OrderFeedback extends StatelessWidget {
  const _OrderFeedback({required this.message});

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

class _CompletedOrderView extends StatelessWidget {
  const _CompletedOrderView({required this.onRestart});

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
              '¡Orden perfecto!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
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
