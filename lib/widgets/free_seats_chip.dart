// OWNER: Zulharizi — custom widget (core item 7), reused on list tiles, detail header and Saved.
import 'package:flutter/material.dart';

import '../models/study_zone.dart';
import '../theme/app_theme.dart';

class FreeSeatsChip extends StatelessWidget {
  final StudyZone zone;

  const FreeSeatsChip({super.key, required this.zone});

  // Green = plenty, amber = under 30% free, red = full (colours from SeatColors).
  Color get _color {
    if (zone.freeSeats <= 0) return SeatColors.full;
    if (zone.freeSeats * 10 < zone.capacity * 3) return SeatColors.low;
    return SeatColors.plenty;
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        zone.freeSeats <= 0 ? 'FULL' : '${zone.freeSeats} free',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}