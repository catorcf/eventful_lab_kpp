import 'package:flutter/material.dart';

import '../../models/event.dart';
import 'stored_image.dart';

class EventCover extends StatelessWidget {
  const EventCover({super.key, required this.type, this.path});

  final EventCoverType type;
  final String? path;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, background, foreground) = switch (type) {
      EventCoverType.festival => (
        Icons.music_note_rounded,
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      EventCoverType.conference => (
        Icons.campaign_outlined,
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      EventCoverType.gala => (
        Icons.dinner_dining_outlined,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
      EventCoverType.workshop => (
        Icons.design_services_outlined,
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      EventCoverType.general => (
        Icons.event_outlined,
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
    };

    return StoredImage(
      path: path,
      fallback: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(foreground.withAlpha(32), background),
              background,
            ],
          ),
        ),
        child: Center(child: Icon(icon, size: 52, color: foreground)),
      ),
    );
  }
}
