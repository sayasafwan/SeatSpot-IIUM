// OWNER: Zulharizi — Zone List screen.
// Milestone 2: search (name or level), type filter chips, "free seats only" toggle,
// add a zone from the form, and update the list after the detail screen.
import 'package:flutter/material.dart';

import '../models/study_zone.dart';
import '../widgets/free_seats_chip.dart';
import 'zone_detail_screen.dart';
import 'zone_form_screen.dart';

class ZoneListScreen extends StatefulWidget {
  final List<StudyZone> zones;

  // NEW: called after this screen changes the list, so the shell can save it.
  final VoidCallback? onChanged;

  const ZoneListScreen({super.key, required this.zones, this.onChanged});

  @override
  State<ZoneListScreen> createState() => _ZoneListScreenState();
}

class _ZoneListScreenState extends State<ZoneListScreen> {
  // Filter state. Filtering never changes widget.zones, only what is shown.
  String _query = '';
  String _type = 'All';
  bool _onlyFree = false;

  // The zones that pass all three filters, worked out on every build.
  List<StudyZone> get _visibleZones {
    final q = _query.trim().toLowerCase();
    return widget.zones.where((z) {
      final matchesSearch = q.isEmpty ||
          z.zone.toLowerCase().contains(q) ||
          z.level.toLowerCase().contains(q);
      final matchesType = _type == 'All' || z.type == _type;
      final hasFreeSeats = !_onlyFree || z.freeSeats > 0;
      return matchesSearch && matchesType && hasFreeSeats;
    }).toList();
  }

  // NEW: redraw this screen and tell the shell to save.
  void _listChanged() {
    setState(() {});
    widget.onChanged?.call();
  }

  // NEW (step 5): open the form in add mode; if it returns a zone, add it.
  Future<void> _openAddForm() async {
    final newZone = await Navigator.push<StudyZone>(
      context,
      MaterialPageRoute(builder: (_) => const ZoneFormScreen()),
    );
    if (newZone == null) return; // user pressed back without saving
    widget.zones.add(newZone);
    _listChanged();
  }

  // NEW (step 6): open detail; handle check in/out, edit and delete from there.
  Future<void> _openDetail(StudyZone zone) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ZoneDetailScreen(
          zone: zone,
          onUpdate: (_) => _listChanged(), // check in/out, edit, favourite
          onDelete: (deleted) {
            widget.zones.removeWhere((z) => z.id == deleted.id);
            _listChanged();
          },
        ),
      ),
    );
    if (mounted) setState(() {}); // refresh chips when coming back
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final visible = _visibleZones;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SeatSpot'),
        actions: [
          TextButton.icon(
            onPressed: _openAddForm,
            icon: const Icon(Icons.add),
            label: const Text('Add'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // 1. Search bar: filters as you type.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search zone or level...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),

          // 2. Type filter chips: All / Silent / Discussion / Group room.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final type in ['All', ...zoneTypes])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(type),
                      selected: _type == type,
                      onSelected: (_) => setState(() => _type = type),
                    ),
                  ),
              ],
            ),
          ),

          // 3. "Free seats only" toggle.
          SwitchListTile(
            title: const Text('Free seats only'),
            value: _onlyFree,
            onChanged: (value) => setState(() => _onlyFree = value),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            dense: true,
          ),

          // 4. The filtered list, or a message when nothing matches.
          Expanded(
            child: visible.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off, size: 48),
                        const SizedBox(height: 8),
                        Text('No zones match', style: textTheme.titleMedium),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final z = visible[i];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _openDetail(z),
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
                                      Text(
                                        '${z.type} · ${z.level}',
                                        style: textTheme.bodyMedium,
                                      ),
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
          ),
        ],
      ),
    );
  }
}