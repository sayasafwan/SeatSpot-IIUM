// OWNER: Hilman — Zone Detail screen, Check in / Check out + 60-min timeout,
// Delete dialog, E1 Favourites, and Book a seat button.
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/study_zone.dart';
import '../theme/app_theme.dart';
import '../widgets/free_seats_chip.dart';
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

  void _checkIn() {
    if (_zone.isCheckedIn || _zone.inUse >= _zone.capacity) return;
    setState(() {
      _zone.inUse += 1;
      _zone.checkedInAt = DateTime.now();
    });
    widget.onUpdate?.call(_zone);
  }

  void _checkOut() {
    if (_zone.inUse <= 0) return;
    setState(() {
      _zone.inUse -= 1;
      _zone.checkedInAt = null;
    });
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
              'Booked ${_zone.zone} for ${booking.dateLabel} (${booking.slot})',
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
                  if (isCheckedIn)
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            "You're checked in since ${_formatTime(_zone.checkedInAt!)}"
                            ' · auto check-out at ${_formatTime(_zone.autoCheckOutAt!)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      isFull
                          ? 'This zone is currently full. Check out a seat when someone leaves.'
                          : 'Update live occupancy when you take or leave a seat.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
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
