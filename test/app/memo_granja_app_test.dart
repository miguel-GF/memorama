import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/app/memo_granja_app.dart';
import 'package:memo_granja/repositories/profile_repository.dart';
import 'package:memo_granja/services/audio_service.dart';

void main() {
  testWidgets('starts with avatar creation and opens the selected profile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final repository = ProfileRepository(store: _MemoryProfileStore());
    await tester.pumpWidget(
      MemoGranjaApp(
        audioService: const UnavailableCelebrationAudioService(),
        profileRepository: repository,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CREAR MI AVATAR'), findsOneWidget);
    await tester.tap(find.text('CREAR MI AVATAR'));
    await tester.pumpAndSettle();
    expect(find.text('Crear avatar'), findsOneWidget);

    for (var step = 0; step < 2; step++) {
      await tester.tap(find.byType(FilledButton).last);
      await tester.pump();
    }
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    expect(find.text('Perfil 1'), findsOneWidget);

    await tester.tap(find.text('Perfil 1'));
    await tester.pumpAndSettle();
    expect(find.text('Memo Granja'), findsOneWidget);
    expect((await repository.load()).profiles, hasLength(1));
  });
}

class _MemoryProfileStore implements ProfileStore {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String next) async => value = next;
}
