import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/card_pair.dart';
import 'package:memo_granja/screens/find_missing_screen.dart';

const _pairs = <CardPair>[
  CardPair(id: 'cow', emoji: 'C', spanishName: 'Vaca', englishName: 'Cow'),
  CardPair(id: 'dog', emoji: 'D', spanishName: 'Perro', englishName: 'Dog'),
  CardPair(id: 'cat', emoji: 'T', spanishName: 'Gato', englishName: 'Cat'),
  CardPair(id: 'pig', emoji: 'P', spanishName: 'Cerdo', englishName: 'Pig'),
];

void main() {
  testWidgets('shows the fourth game and its missing-animal prompt', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const FindMissingScreen(
          pairs: _pairs,
          roundCount: 1,
          visibleCount: 2,
        ),
      ),
    );

    expect(find.text('¿Cuál animal falta?'), findsOneWidget);
    expect(find.text('Mira los animales. ¿Cuál no está?'), findsOneWidget);
    expect(find.text('Toca el animal que falta'), findsOneWidget);
  });
}
