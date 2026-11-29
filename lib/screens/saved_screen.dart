// OWNER: Hilman (E1 favourites) — Milestone 1 placeholder by Safwan.
// TODO(Hilman): list favourite zones, reuse the zone card / FreeSeatsChip.
import 'package:flutter/material.dart';

import '../models/study_zone.dart';

class SavedScreen extends StatelessWidget {
  final List<StudyZone> zones;

  const SavedScreen({super.key, required this.zones});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: const Center(child: Text('Saved zones go here')),
    );
  }
}
