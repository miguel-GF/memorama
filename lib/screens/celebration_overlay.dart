import 'package:flutter/material.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/card_pair.dart';

class CelebrationOverlay extends StatelessWidget {
  const CelebrationOverlay({required this.pair, super.key});

  final CardPair pair;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Material(
          color: AppColors.canvas,
          elevation: 12,
          borderRadius: BorderRadius.circular(AppRadii.panel),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.extraLarge),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: Semantics(
                      button: true,
                      label: 'Cerrar celebración',
                      child: IconButton(
                        constraints: const BoxConstraints(
                          minWidth: 56,
                          minHeight: 56,
                        ),
                        tooltip: 'Cerrar',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ),
                  const Text('✦  ⭐  ✦', style: TextStyle(fontSize: 32)),
                  const SizedBox(height: 12),
                  Text(pair.emoji, style: const TextStyle(fontSize: 96)),
                  const SizedBox(height: 16),
                  _LanguageBubble(language: 'Español', name: pair.spanishName),
                  const SizedBox(height: 12),
                  _LanguageBubble(language: 'Inglés', name: pair.englishName),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageBubble extends StatelessWidget {
  const _LanguageBubble({required this.language, required this.name});

  final String language;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$language: $name',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                language,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
