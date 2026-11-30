// OWNER: Zulharizi — Zone List screen (Milestone 1: cards + FreeSeatsChip).
// Milestone 2 will add: search, type filter chips, "free seats only" toggle, E8 badge.
import 'package:flutter/material.dart';

import '../models/study_zone.dart';
import '../widgets/free_seats_chip.dart';
import 'zone_detail_screen.dart';
import 'zone_form_screen.dart';

class ZoneListScreen extends StatelessWidget {
  final List<StudyZone> zones;

  const ZoneListScreen({super.key, required this.zones});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SeatSpot'),
        actions: [
          // "+ Add" opens the form in add mode (no zone passed).
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ZoneFormScreen()),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Add'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: zones.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final z = zones[i];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              // Tap a card to open that zone's detail screen.
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ZoneDetailScreen(zone: z)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            z.zone,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('${z.type} · ${z.level}', style: textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    FreeSeatsChip(zone: z),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}