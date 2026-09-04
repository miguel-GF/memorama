import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/card_pair.dart';
import 'package:memo_granja/screens/farm_order_screen.dart';

const _pairs = <CardPair>[
  CardPair(id: 'cow', emoji: '1', spanishName: 'Vaca', englishName: 'Cow'),
  CardPair(id: 'dog', emoji: '2', spanishName: 'Perro', englishName: 'Dog'),
  CardPair(id: 'cat', emoji: '3', spanishName: 'Gato', englishName: 'Cat'),
  CardPair(id: 'pig', emoji: '4', spanishName: 'Cerdo', englishName: 'Pig'),
];

void main() {
  testWidgets('shows the ordering clue and completes the sequence', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const FarmOrderScreen(pairs: _pairs),
      ),
    );
    await tester.pump();

    expect(find.text('Ponlos de menos a más puntitos.'), findsOneWidget);
    expect(find.text('Tu orden'), findsOneWidget);

    for (final dots in const ['●', '●●', '●●●', '●●●●']) {
      await tester.tap(find.text(dots));
      await tester.pump();
    }

    expect(find.text('¡Orden perfecto!'), findsOneWidget);
    expect(find.text('OTRA RONDA'), findsOneWidget);
  });
}
