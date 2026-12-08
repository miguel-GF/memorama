import 'package:flutter/material.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/card_pack.dart';
import 'package:memo_granja/models/child_profile.dart';
import 'package:memo_granja/repositories/pack_repository.dart';
import 'package:memo_granja/repositories/profile_repository.dart';
import 'package:memo_granja/screens/farm_order_screen.dart';
import 'package:memo_granja/screens/find_missing_screen.dart';
import 'package:memo_granja/screens/game_screen.dart';
import 'package:memo_granja/screens/sound_match_screen.dart';
import 'package:memo_granja/services/audio_service.dart';
import 'package:memo_granja/widgets/avatar_badge.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({
    super.key,
    this.audioService,
    this.profile,
    this.profileRepository,
    this.repository = const PackRepository(),
  });

  final CelebrationAudioService? audioService;
  final ChildProfile? profile;
  final ProfileRepository? profileRepository;
  final PackRepository repository;

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  late Future<List<CardPack>> _packsFuture;

  @override
  void initState() {
    super.initState();
    _packsFuture = widget.repository.loadPacks();
  }

  @override
  void didUpdateWidget(covariant LevelSelectScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      setState(() {
        _packsFuture = widget.repository.loadPacks();
      });
    }
  }

  void _retry() {
    setState(() {
      _packsFuture = widget.repository.loadPacks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('¿Con cuántas cartas jugamos?')),
      body: FutureBuilder<List<CardPack>>(
        future: _packsFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _CatalogError(onRetry: _retry);
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final farmPack = _findFarmPack(snapshot.data!);
          if (farmPack == null || farmPack.pairs.length < 8) {
            return _CatalogError(onRetry: _retry);
          }
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (widget.profile != null) ...[
                Row(
                  children: [
                    AvatarBadge(identity: widget.profile!.avatar, size: 58),
                    const SizedBox(width: AppSpacing.medium),
                    Expanded(
                      child: Text(
                        '¡Listo para jugar!\n${widget.profile!.progress.completedLevels.length} niveles completados',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.large),
              ],
              for (final pairCount in const [4, 6, 8])
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: SizedBox(
                    height: 96,
                    child: FilledButton.tonal(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => GameScreen(
                              audioService: widget.audioService,
                              packId: farmPack.id,
                              pairs: farmPack.pairs.take(pairCount).toList(),
                              profile: widget.profile,
                              profileRepository: widget.profileRepository,
                            ),
                          ),
                        );
                      },
                      child: Text(
                        '${pairCount * 2} cartitas  ${'▦' * pairCount}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.small),
              const Text(
                'Otros juegos',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.medium),
              SizedBox(
                height: 80,
                child: FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SoundMatchScreen(
                          pairs: farmPack.pairs,
                          audioService: widget.audioService,
                          profile: widget.profile,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.volume_up_rounded, size: 34),
                  label: const Text(
                    '¿Quién hace ese sonido?',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
              SizedBox(
                height: 80,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FarmOrderScreen(
                          pairs: farmPack.pairs,
                          profile: widget.profile,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.format_list_numbered_rounded,
                    size: 34,
                  ),
                  label: const Text(
                    'Ordena la granja',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
              SizedBox(
                height: 80,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FindMissingScreen(
                          pairs: farmPack.pairs,
                          profile: widget.profile,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.visibility_off_outlined, size: 34),
                  label: const Text(
                    '¿Cuál animal falta?',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  CardPack? _findFarmPack(List<CardPack> packs) {
    for (final pack in packs) {
      if (pack.id == 'farm') return pack;
    }
    return null;
  }
}

class _CatalogError extends StatelessWidget {
  const _CatalogError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'No pudimos cargar las cartitas.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('REINTENTAR'),
            ),
          ],
        ),
      ),
    );
  }
}
