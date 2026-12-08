import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/repositories/profile_repository.dart';
import 'package:memo_granja/screens/profile_selection_screen.dart';

void main() {
  testWidgets('selects one of several local profiles by avatar card', (
    tester,
  ) async {
    final repository = ProfileRepository(store: _MemoryProfileStore());
    await repository.createProfile();
    await repository.createProfile();
    String? selectedId;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ProfileSelectionScreen(
          repository: repository,
          onProfileSelected: (profile) => selectedId = profile.id,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Perfil 1'), findsOneWidget);
    expect(find.text('Perfil 2'), findsOneWidget);
    await tester.tap(find.text('Perfil 2'));
    await tester.pump();

    expect(selectedId, 'profile_2');
  });
}

class _MemoryProfileStore implements ProfileStore {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String next) async => value = next;
}
