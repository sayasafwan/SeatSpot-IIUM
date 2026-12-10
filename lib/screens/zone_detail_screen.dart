// OWNER: Hilman — Zone Detail screen, Check in / Check out (alone or as a group) + 60-min timeout,
// Delete dialog, E1 Favourites, and Book a seat button.
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/study_zone.dart';
import '../theme/app_theme.dart';
import '../widgets/free_seats_chip.dart';
import '../widgets/people_stepper.dart';
import 'booking_screen.dart';
import 'zone_form_screen.dart';

class ZoneDetailScreen extends StatefulWidget {
  final StudyZone zone;
  final ValueChanged<StudyZone>? onUpdate;
  final ValueChanged<StudyZone>? onDelete;
  final List<Booking> existingBookings;
  final ValueChanged<Booking>? onBook;

  const ZoneDetailScreen({
    super.key,
    required this.zone,
    this.onUpdate,
    this.onDelete,
    this.existingBookings = const [],
    this.onBook,
  });

  @override
  State<ZoneDetailScreen> createState() => _ZoneDetailScreenState();
}

class _ZoneDetailScreenState extends State<ZoneDetailScreen> {
  late StudyZone _zone;
  Timer? _ticker;
  int _people = 1; // group size picked before Check in

  @override
  void initState() {
    super.initState();
    _zone = widget.zone;
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAutoTimeout());
    // Re-check every minute while this screen stays open.
    _ticker = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _checkAutoTimeout(),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  // If the check-in is older than StudyZone.checkInTimeout, auto check out and notify.
  void _checkAutoTimeout() {
    if (!mounted) return;
    final expired = _zone.expireCheckIn();
    setState(() {}); // also redraws if the shell already checked us out
    if (!expired) return;
    widget.onUpdate?.call(_zone);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'You were checked out automatically after '
            '${StudyZone.checkInTimeout.inMinutes} minutes.',
          ),
        ),
      );
  }

  // Formats DateTime to e.g. "3:10 pm".
  String _formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour < 12 ? 'am' : 'pm';
    return '$hour12:$minute $period';
  }

  Color get _statusColor =>
      SeatColors.forSeats(_zone.freeSeats, _zone.capacity);

  // Never more than the seats free right now (they can change while the screen is open).
  int get _groupSize => _people.clamp(1, _zone.freeSeats < 1 ? 1 : _zone.freeSeats);

  void _checkIn() {
    if (!_zone.checkIn(_groupSize)) return;
    setState(() => _people = 1);
    widget.onUpdate?.call(_zone);
  }

  // A group can leave in parts: ask how many are going. One person (or no
  // check-in, i.e. someone else left) frees one seat straight away.
  Future<void> _checkOut() async {
    if (_zone.inUse <= 0) return;
    var leaving = 1;
    if (_zone.checkedInSeats > 1) {
      final picked = await showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _CheckOutSheet(
          groupSize: _zone.checkedInSeats,
          until: _formatTime(_zone.autoCheckOutAt!),
        ),
      );
      // Also stop if the timeout checked the group out while the sheet was open.
      if (picked == null || !mounted || !_zone.isCheckedIn) return;
      leaving = picked;
    }
    setState(() => _zone.checkOut(leaving));
    widget.onUpdate?.call(_zone);
  }

  Future<void> _openBooking() async {
    final booking = await Navigator.push<Booking>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            BookingScreen(zone: _zone, existing: widget.existingBookings),
      ),
    );

    if (booking != null && mounted) {
      widget.onBook?.call(booking);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Booked ${seatCount(booking.seats)} at ${_zone.zone} for '
              '${booking.dateLabel} (${booking.slot})',
            ),
          ),
        );
    }
  }

  void _toggleFavourite() {
    setState(() => _zone.isFavourite = !_zone.isFavourite);
    widget.onUpdate?.call(_zone);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _zone.isFavourite
                ? 'Added ${_zone.zone} to Saved'
                : 'Removed ${_zone.zone} from Saved',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _editZone() async {
    final updated = await Navigator.push<StudyZone>(
      context,
      MaterialPageRoute(builder: (_) => ZoneFormScreen(zone: _zone)),
    );

    if (updated != null) {
      setState(() {
        _zone.zone = updated.zone;
        _zone.type = updated.type;
        _zone.capacity = updated.capacity;
        _zone.inUse = updated.inUse;
        _zone.level = updated.level;
        _zone.isFavourite = updated.isFavourite;
      });
      widget.onUpdate?.call(_zone);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete study zone?'),
        content: Text(
          'Are you sure you want to remove "${_zone.zone}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      widget.onDelete?.call(_zone);
      Navigator.pop(context, 'delete');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFull = _zone.inUse >= _zone.capacity;
    final isEmpty = _zone.inUse <= 0;
    final isCheckedIn = _zone.isCheckedIn;
    final occupancy = _zone.capacity > 0 ? _zone.inUse / _zone.capacity : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_zone.zone),
        actions: [
          IconButton(
            icon: Icon(
              _zone.isFavourite ? Icons.bookmark : Icons.bookmark_border,
              color: _zone.isFavourite ? theme.colorScheme.primary : null,
            ),
            tooltip: _zone.isFavourite ? 'Remove from Saved' : 'Save zone',
            onPressed: _toggleFavourite,
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit zone',
            onPressed: _editZone,
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
            tooltip: 'Delete zone',
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Card with FreeSeatsChip (Core item 7)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _zone.zone,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_zone.type} · ${_zone.level}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FreeSeatsChip(zone: _zone),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: occupancy.clamp(0.0, 1.0),
                      minHeight: 10,
                      color: _statusColor,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Flexible lets this wrap at large text sizes instead of overflowing.
                      Flexible(
                        child: Text(
                          '${_zone.inUse} of ${_zone.capacity} seats in use',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        '${(occupancy * 100).round()}% occupied',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: _statusColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Check in / Check out + Timeout Status + Book a Seat
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Live Seat Tracker',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isCheckedIn
                        ? (_zone.checkedInSeats > 1
                              ? 'Check out when you leave. Your group can leave a few at a time.'
                              : 'Check out when you leave so others see the seat is free.')
                        : isFull
                        ? 'This zone is currently full. Check out a seat when someone leaves.'
                        : 'Update live occupancy when you take or leave a seat.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  // Grows/shrinks smoothly between the group picker and the checked-in banner.
                  AnimatedSize(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.only(top: isFull && !isCheckedIn ? 0 : 16),
                      child: isCheckedIn
                          ? _CheckedInBanner(
                              people: _zone.checkedInSeats,
                              since: _formatTime(_zone.checkedInAt!),
                              until: _formatTime(_zone.autoCheckOutAt!),
                            )
                          : isFull
                          ? const SizedBox(width: double.infinity)
                          : PeopleStepper(
                              label: 'People',
                              hint: _zone.freeSeats == 1
                                  ? 'Only 1 seat free right now'
                                  : 'Checking in together? Up to ${_zone.freeSeats}.',
                              value: _groupSize,
                              max: _zone.freeSeats,
                              onChanged: (v) => setState(() => _people = v),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isEmpty ? null : _checkOut,
                          icon: const Icon(Icons.logout),
                          label: const Text('Check out'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: (isFull || isCheckedIn) ? null : _checkIn,
                          icon: const Icon(Icons.login),
                          label: Text(
                            isCheckedIn
                                ? 'Checked in'
                                : (isFull ? 'Full' : 'Check in'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: _openBooking,
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: const Text('Book a seat'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Zone Information Card
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Zone type'),
                  trailing: Text(
                    _zone.type,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.layers_outlined),
                  title: const Text('Floor / Level'),
                  trailing: Text(
                    _zone.level,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.event_seat_outlined),
                  title: const Text('Total capacity'),
                  trailing: Text(
                    '${_zone.capacity} seats',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.people_outline),
                  title: const Text('Currently in use'),
                  trailing: Text(
                    '${_zone.inUse} seats',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.check_circle_outline),
                  title: const Text('Free seats'),
                  trailing: Text(
                    '${_zone.freeSeats} seats',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: _statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Tinted box shown while this user (and their group) is checked in.
class _CheckedInBanner extends StatelessWidget {
  final int people;
  final String since;
  final String until;

  const _CheckedInBanner({
    required this.people,
    required this.since,
    required this.until,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final on = theme.colorScheme.onPrimaryContainer;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(people > 1 ? Icons.groups_outlined : Icons.how_to_reg_outlined, color: on),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  people > 1 ? "You're checked in · $people people" : "You're checked in",
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: on,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Since $since · auto check-out at $until',
                  style: theme.textTheme.bodySmall?.copyWith(color: on),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Bottom sheet: how many of the group are leaving. Pops that number, or null.
class _CheckOutSheet extends StatefulWidget {
  final int groupSize;
  final String until; // e.g. "3:10 pm"

  const _CheckOutSheet({required this.groupSize, required this.until});

  @override
  State<_CheckOutSheet> createState() => _CheckOutSheetState();
}

class _CheckOutSheetState extends State<_CheckOutSheet> {
  late int _leaving = widget.groupSize; // most often the whole group leaves

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final staying = widget.groupSize - _leaving;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Who's leaving?",
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              '${widget.groupSize} people are checked in. Anyone staying keeps '
              'their seat until ${widget.until}.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            PeopleStepper(
              label: 'Leaving now',
              hint: staying == 0 ? 'Everyone is leaving' : '$staying staying',
              value: _leaving,
              max: widget.groupSize,
              onChanged: (v) => setState(() => _leaving = v),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, _leaving),
              icon: const Icon(Icons.logout),
              label: Text(staying == 0 ? 'Check out everyone' : 'Check out $_leaving'),
            ),
          ],
        ),
      ),
    );
  }
}
