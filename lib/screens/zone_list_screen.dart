// OWNER: Zulharizi — Milestone 1 placeholder by Safwan.
// TODO(Zulharizi): real list UI, FreeSeatsChip widget, search + type filter chips, E8 badge.
import 'package:flutter/material.dart';

import '../models/study_zone.dart';
import 'zone_detail_screen.dart';
import 'zone_form_screen.dart';

class ZoneListScreen extends StatelessWidget {
  final List<StudyZone> zones;

  const ZoneListScreen({super.key, required this.zones});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SeatSpot')),
      body: ListView.builder(
        itemCount: zones.length,
        itemBuilder: (context, i) {
          final z = zones[i];
          return ListTile(
            title: Text(z.zone),
            subtitle: Text('${z.type} · ${z.level}'),
            trailing: Text('${z.freeSeats} free'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ZoneDetailScreen(zone: z)),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ZoneFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
