import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/card_pair.dart';
import 'package:memo_granja/screens/celebration_overlay.dart';
import 'package:memo_granja/services/audio_service.dart';

void main() {
  testWidgets('shows complete language names in compact labels', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: CelebrationOverlay(
            pair: CardPair(
              id: 'cow',
              emoji: '🐄',
              spanishName: 'Vaca',
              englishName: 'Cow',
            ),
          ),
        ),
      ),
    );

    expect(find.text('Español'), findsOneWidget);
    expect(find.text('Inglés'), findsOneWidget);
    expect(find.text('ES'), findsNothing);
    expect(find.text('EN'), findsNothing);
    expect(find.byTooltip('Cerrar'), findsOneWidget);
    expect(find.text('Audio próximamente'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton).first).onPressed,
      isNull,
    );

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Español'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('repeats each audio cue through the injected service', (
    tester,
  ) async {
    final audio = _RecordingAudioService();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: CelebrationOverlay(
            pair: const CardPair(
              id: 'cow',
              emoji: '🐄',
              spanishName: 'Vaca',
              englishName: 'Cow',
            ),
            audioService: audio,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pump();

    await tester.tap(find.text('Escuchar Español'));
    await tester.pump();
    await tester.tap(find.text('Escuchar Español'));
    await tester.pump();
    await tester.tap(find.text('Escuchar Inglés'));
    await tester.pump();

    expect(audio.events, contains('animal:cow'));
    expect(
      audio.events.where((event) => event == 'word:es-ES:Vaca'),
      hasLength(2),
    );
    expect(audio.events, contains('word:en-US:Cow'));

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('partial audio keeps only the bundled animal control enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: CelebrationOverlay(
            pair: const CardPair(
              id: 'cow',
              emoji: 'cow',
              spanishName: 'Vaca',
              englishName: 'Cow',
            ),
            audioService: _AnimalOnlyAudioService(),
          ),
        ),
      ),
    );
    await tester.pump();

    final buttons = tester.widgetList<FilledButton>(find.byType(FilledButton));
    expect(buttons.elementAt(0).onPressed, isNotNull);
    expect(buttons.elementAt(1).onPressed, isNull);
    expect(buttons.elementAt(2).onPressed, isNull);
    expect(
      find.text('Cada toque prueba un sonido diferente (6 variantes).'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _RecordingAudioService implements CelebrationAudioService {
  final events = <String>[];

  @override
  bool get isAvailable => true;

  @override
  bool supportsAnimalSound(String animalId) => true;

  @override
  int get animalSoundVariantCount => 1;

  @override
  bool get supportsSpeech => true;

  @override
  Future<void> playAnimalSound(String animalId) async {
    events.add('animal:$animalId');
  }

  @override
  Future<void> speakWord({
    required String languageCode,
    required String text,
  }) async {
    events.add('word:$languageCode:$text');
  }

  @override
  Future<void> stop() async {
    events.add('stop');
  }

  @override
  Future<void> dispose() async {}
}

class _AnimalOnlyAudioService implements CelebrationAudioService {
  @override
  bool get isAvailable => true;

  @override
  bool supportsAnimalSound(String animalId) => animalId == 'cow';

  @override
  int get animalSoundVariantCount => 6;

  @override
  bool get supportsSpeech => false;

  @override
  Future<void> playAnimalSound(String animalId) async {}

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
