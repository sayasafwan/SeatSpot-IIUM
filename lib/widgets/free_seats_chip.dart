// OWNER: Zulharizi — custom widget (core item 7), reused on list tiles, detail header and Saved.
import 'package:flutter/material.dart';

import '../models/study_zone.dart';
import '../theme/app_theme.dart';

class FreeSeatsChip extends StatelessWidget {
  final StudyZone zone;

  const FreeSeatsChip({super.key, required this.zone});

  // Green = plenty, amber = under 30% free, red = full (colours from SeatColors).
  @override
  Widget build(BuildContext context) {
    final color = SeatColors.forSeats(zone.freeSeats, zone.capacity);
    // Screen readers say "19 free seats of 60" instead of the short visual text.
    return Semantics(
      label: zone.freeSeats <= 0
          ? 'Full, no free seats'
          : '${zone.freeSeats} free seats of ${zone.capacity}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          zone.freeSeats <= 0 ? 'FULL' : '${zone.freeSeats} free',
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
