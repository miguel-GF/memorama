import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/card_pair.dart';
import 'package:memo_granja/screens/celebration_overlay.dart';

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

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Español'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
