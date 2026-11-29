// OWNER: Hilman — Milestone 1 placeholder by Safwan.
// TODO(Hilman): real detail UI with FreeSeatsChip header, Check in / Check out, delete confirm dialog.
import 'package:flutter/material.dart';

import '../models/study_zone.dart';
import 'zone_form_screen.dart';

class ZoneDetailScreen extends StatelessWidget {
  final StudyZone zone;

  const ZoneDetailScreen({super.key, required this.zone});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(zone.zone),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ZoneFormScreen(zone: zone)),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          ListTile(title: const Text('Type'), trailing: Text(zone.type)),
          ListTile(title: const Text('Level'), trailing: Text(zone.level)),
          ListTile(title: const Text('Capacity'), trailing: Text('${zone.capacity}')),
          ListTile(title: const Text('In use'), trailing: Text('${zone.inUse}')),
          ListTile(title: const Text('Free seats'), trailing: Text('${zone.freeSeats}')),
        ],
      ),
    );
  }
}
