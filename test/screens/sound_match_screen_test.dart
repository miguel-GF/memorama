import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/card_pair.dart';
import 'package:memo_granja/screens/sound_match_screen.dart';
import 'package:memo_granja/services/audio_service.dart';

const _pairs = <CardPair>[
  CardPair(id: 'cow', emoji: '🐄', spanishName: 'Vaca', englishName: 'Cow'),
  CardPair(id: 'dog', emoji: '🐕', spanishName: 'Perro', englishName: 'Dog'),
  CardPair(id: 'cat', emoji: '🐈', spanishName: 'Gato', englishName: 'Cat'),
  CardPair(id: 'pig', emoji: '🐖', spanishName: 'Cerdo', englishName: 'Pig'),
];

void main() {
  testWidgets('plays the round sound and completes after the right animal', (
    tester,
  ) async {
    final audio = _RecordingAudioService();
    await tester.pumpWidget(
      _app(
        SoundMatchScreen(
          pairs: _pairs,
          audioService: audio,
          roundCount: 1,
          optionsPerRound: 2,
          random: Random(4),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('ESCUCHAR SONIDO'), findsOneWidget);
    expect(audio.playedAnimalIds, hasLength(1));
    await tester.tap(find.text(_pairLabel(audio.playedAnimalIds.single)));
    await tester.pump();

    expect(find.text('¡Completaste todas las rondas!'), findsOneWidget);
    expect(find.text('OTRA RONDA'), findsOneWidget);
  });

  testWidgets('keeps the audio control honest when audio is unavailable', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const SoundMatchScreen(
          pairs: _pairs,
          roundCount: 1,
          optionsPerRound: 2,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('AUDIO PRÓXIMAMENTE'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton).first).onPressed,
      isNull,
    );
  });
}

Widget _app(Widget home) {
  return MaterialApp(theme: AppTheme.light, home: home);
}

String _pairLabel(String id) {
  final pair = _pairs.firstWhere((pair) => pair.id == id);
  return '${pair.spanishName} / ${pair.englishName}';
}

class _RecordingAudioService implements CelebrationAudioService {
  final playedAnimalIds = <String>[];

  @override
  bool get isAvailable => true;

  @override
  bool supportsAnimalSound(String animalId) =>
      _pairs.any((pair) => pair.id == animalId);

  @override
  int get animalSoundVariantCount => 1;

  @override
  bool get supportsSpeech => false;

  @override
  Future<void> playAnimalSound(String animalId) async {
    playedAnimalIds.add(animalId);
  }

  @override
  Future<void> speakWord({
    required String languageCode,
    required String text,
  }) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}
