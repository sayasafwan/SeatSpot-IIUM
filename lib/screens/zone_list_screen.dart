// OWNER: Zulharizi — Zone List screen.
// Milestone 2: search (name or level), type filter chips, "free seats only" toggle,
// add a zone from the form, and update the list after the detail screen.
import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/study_zone.dart';
import '../theme/app_theme.dart';
import '../widgets/free_seats_chip.dart';
import 'zone_detail_screen.dart';
import 'zone_form_screen.dart';

class ZoneListScreen extends StatefulWidget {
  final List<StudyZone> zones;

  // NEW: called after this screen changes the list, so the shell can save it.
  final VoidCallback? onChanged;

  // Passed through to the detail screen so "Book a seat" is saved by the shell.
  final List<Booking> bookings;
  final ValueChanged<Booking>? onBook;

  const ZoneListScreen({
    super.key,
    required this.zones,
    this.onChanged,
    this.bookings = const [],
    this.onBook,
  });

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
      final matchesSearch =
          q.isEmpty ||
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
          existingBookings: widget.bookings,
          onBook: widget.onBook,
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

  // E4: remove now, offer Undo that puts the zone back where it was.
  void _deleteWithUndo(StudyZone zone) {
    final index = widget.zones.indexWhere((z) => z.id == zone.id);
    if (index < 0) return;
    widget.zones.removeAt(index);
    _listChanged();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${zone.zone}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!mounted) return;
              widget.zones.insert(index.clamp(0, widget.zones.length), zone);
              _listChanged();
            },
          ),
        ),
      );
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
                        // Two different empties: nothing saved at all vs filters hide everything.
                        Icon(
                          widget.zones.isEmpty
                              ? Icons.event_seat_outlined
                              : Icons.search_off,
                          size: 48,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.zones.isEmpty
                              ? 'No zones yet'
                              : 'No zones match',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.zones.isEmpty
                              ? 'Tap Add to register a study zone.'
                              : 'Try another search or clear the filters.',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final z = visible[i];
                      // E4: swipe left to delete, Undo puts it back.
                      return Dismissible(
                        key: ValueKey(z.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          decoration: BoxDecoration(
                            color: SeatColors.full,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                          ),
                        ),
                        onDismissed: (_) => _deleteWithUndo(z),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _openDetail(z),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          z.zone,
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${z.type} · ${z.level}',
                                          style: textTheme.bodyMedium,
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: [
                                            _StatusBadge(
                                              label: SeatColors.labelForSeats(
                                                z.freeSeats,
                                                z.capacity,
                                              ),
                                              color: SeatColors.forSeats(
                                                z.freeSeats,
                                                z.capacity,
                                              ),
                                            ),
                                            if (z.isCheckedIn)
                                              _StatusBadge(
                                                label: z.checkedInSeats > 1
                                                    ? "You're here · ${z.checkedInSeats}"
                                                    : "You're here",
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .primary,
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  FreeSeatsChip(zone: z),
                                ],
                              ),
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

// E8: small status badge on each list tile (Plenty / Few left / Full, or "You're here").
class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Status: $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
