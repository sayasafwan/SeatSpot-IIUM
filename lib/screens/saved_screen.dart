// OWNER: Hilman — E1 Favourites screen with filter and FreeSeatsChip reuse,
// plus Syamil's My bookings list.
import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/study_zone.dart';
import '../widgets/free_seats_chip.dart';
import '../widgets/my_bookings_list.dart';
import 'zone_detail_screen.dart';

class SavedScreen extends StatefulWidget {
  final List<StudyZone> zones;
  final ValueChanged<StudyZone>? onUpdate;
  final ValueChanged<StudyZone>? onDelete;

  // Syamil's bookings: listed at the top of this tab, saved by the shell.
  final List<Booking> bookings;
  final ValueChanged<Booking>? onBook;
  final ValueChanged<Booking>? onCancelBooking;

  const SavedScreen({
    super.key,
    required this.zones,
    this.onUpdate,
    this.onDelete,
    this.bookings = const [],
    this.onBook,
    this.onCancelBooking,
  });

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  bool _onlyFree = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favourites = widget.zones.where((z) {
      if (!z.isFavourite) return false;
      if (_onlyFree && z.freeSeats <= 0) return false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'My bookings',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          // Capped height so many bookings scroll here instead of pushing the zones off screen.
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.3,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: MyBookingsList(
                bookings: widget.bookings,
                onCancel: (b) => widget.onCancelBooking?.call(b),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Saved zones',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft, // line up with the "Saved zones" heading
              child: FilterChip(
                label: const Text('Only with free seats'),
                selected: _onlyFree,
                onSelected: (v) => setState(() => _onlyFree = v),
              ),
            ),
          ),
          Expanded(
            child: favourites.isEmpty
                ? Center(
                    // Scrolls instead of overflowing at large text sizes.
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bookmark_border,
                            size: 56,
                            color: theme.colorScheme.outline,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _onlyFree
                                ? 'No saved zones with free seats'
                                : 'No saved zones yet',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap the bookmark icon on any study zone to save it here.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: favourites.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final zone = favourites[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ZoneDetailScreen(
                                  zone: zone,
                                  onUpdate: widget.onUpdate,
                                  onDelete: widget.onDelete,
                                  existingBookings: widget.bookings,
                                  onBook: widget.onBook,
                                ),
                              ),
                            );
                            if (mounted) setState(() {});
                          },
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
                                        zone.zone,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${zone.type} · ${zone.level}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FreeSeatsChip(zone: zone),
                                IconButton(
                                  icon: Icon(
                                    Icons.bookmark,
                                    color: theme.colorScheme.primary,
                                  ),
                                  tooltip: 'Remove from Saved',
                                  onPressed: () {
                                    setState(() => zone.isFavourite = false);
                                    widget.onUpdate?.call(zone);
                                  },
                                ),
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
