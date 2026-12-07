// OWNER: Safwan — bottom nav shell. Holds the zone list in state for all tabs.
import 'package:flutter/material.dart';

import 'data/dummy_zones.dart';
import 'models/study_zone.dart';
import 'screens/about_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/zone_list_screen.dart';
import 'services/zone_storage.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _tab = 0;
  final _storage = ZoneStorage();
  final List<StudyZone> _zones = [];

  @override
  void initState() {
    super.initState();
    _loadZones();
  }

  // Load saved zones once; on first launch seed the dummy zones and save them.
  Future<void> _loadZones() async {
    final saved = await _storage.load();
    if (!mounted) return;
    setState(() => _zones.addAll(saved ?? dummyZones()));
    if (saved == null) await _storage.save(_zones);
  }

  // Called after every add, edit, delete, check in/out and favourite.
  // setState also redraws the Saved tab.
  Future<void> _saveZones() async {
    setState(() {});
    await _storage.save(_zones);
  }

  void _deleteZone(StudyZone zone) {
    _zones.removeWhere((z) => z.id == zone.id);
    _saveZones();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          ZoneListScreen(zones: _zones, onChanged: _saveZones),
          SavedScreen(
            zones: _zones,
            onUpdate: (_) => _saveZones(),
            onDelete: _deleteZone,
          ),
          const AboutScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.event_seat_outlined),
            selectedIcon: Icon(Icons.event_seat),
            label: 'Zones',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info),
            label: 'About',
          ),
        ],
      ),
    );
  }
}
