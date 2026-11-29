// OWNER: Syamil — Milestone 1 placeholder by Safwan.
// TODO(Syamil): Form with fields + validators (capacity >= 1, 0 <= inUse <= capacity), return StudyZone on save.
import 'package:flutter/material.dart';

import '../models/study_zone.dart';

class ZoneFormScreen extends StatelessWidget {
  final StudyZone? zone; // null = add, non-null = edit

  const ZoneFormScreen({super.key, this.zone});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(zone == null ? 'Add zone' : 'Edit zone')),
      body: const Center(child: Text('Zone form goes here')),
    );
  }
}
