import 'package:flutter/material.dart';
import 'package:memo_granja/app/app_theme.dart';
import 'package:memo_granja/models/avatar_catalog.dart';
import 'package:memo_granja/models/avatar_identity.dart';

class AvatarBadge extends StatelessWidget {
  const AvatarBadge({
    required this.identity,
    this.size = 88,
    this.showLabel = false,
    super.key,
  });

  final AvatarIdentity identity;
  final double size;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final normalized = AvatarCatalog.normalize(identity);
    final animal = AvatarCatalog.animal(normalized.animalId);
    final color = _avatarColor(normalized.colorId);
    final accessory = AvatarCatalog.accessory(normalized.accessoryId);
    final label = '${animal.spanishName} ${color.$1} ${accessory.spanishName}';

    final badge = Semantics(
      image: true,
      label: label,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: color.$2,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.ink, width: 3),
              ),
              child: SizedBox.square(
                dimension: size,
                child: Center(
                  // Emoji is a documented prototype placeholder for final art.
                  child: Text(
                    animal.emoji,
                    style: TextStyle(fontSize: size * .58),
                  ),
                ),
              ),
            ),
            if (accessory.symbol.isNotEmpty)
              Positioned(
                top: -size * .08,
                right: -size * .02,
                child: Text(
                  accessory.symbol,
                  style: TextStyle(
                    fontSize: size * .27,
                    color:
                        accessory.id == 'star_pin' ? AppColors.secondary : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (!showLabel) return badge;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        badge,
        const SizedBox(height: AppSpacing.small),
        Text(label, textAlign: TextAlign.center),
      ],
    );
  }

  (String, Color) _avatarColor(String colorId) {
    return switch (colorId) {
      'berry' => ('frambuesa', const Color(0xFFC94F78)),
      'ocean' => ('océano', const Color(0xFF3478B8)),
      'amber' => ('ámbar', const Color(0xFFC47B20)),
      'violet' => ('violeta', const Color(0xFF7357A8)),
      'coral' => ('coral', const Color(0xFFC95F4A)),
      _ => ('hoja', const Color(0xFF4C8B57)),
    };
  }
}
