// OWNER: Syamil — Book a seat for an upcoming day (lecturer's request).
// Pops a Booking when confirmed, or null if the user goes back.
import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/study_zone.dart';

class BookingScreen extends StatefulWidget {
  final StudyZone zone;
  final List<Booking> existing; // the user's current bookings, to stop doubles

  const BookingScreen({super.key, required this.zone, this.existing = const []});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const _daysAhead = 7; // can book today up to 7 days ahead

  DateTime? _date; // null until the user picks one
  String _slot = bookingSlots.first;
  String? _error; // shown in red under the form

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day); // drop the time part
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? _today,
      firstDate: _today, // no past days
      lastDate: _today.add(const Duration(days: _daysAhead)),
      helpText: 'Pick a day to book',
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _error = null;
      });
    }
  }

  // Returns an error message, or null if the booking is OK.
  String? _validate(Booking b) {
    if (b.isPast) return 'That slot has already ended today, pick a later one';
    final clash = widget.existing.any((old) => old.clashesWith(b));
    if (clash) return 'You already booked this zone for that slot';
    return null;
  }

  void _confirm() {
    if (_date == null) {
      setState(() => _error = 'Pick a date first');
      return;
    }
    final booking = Booking(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      zoneId: widget.zone.id,
      zoneName: widget.zone.zone,
      date: _date!,
      slot: _slot,
    );
    final error = _validate(booking);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context, booking);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dateText = _date == null ? 'Choose a date' : formatDay(_date!);

    return Scaffold(
      appBar: AppBar(title: const Text('Book a seat')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.zone.zone, style: Theme.of(context).textTheme.titleLarge),
          Text('${widget.zone.type} · ${widget.zone.level}'),
          const SizedBox(height: 24),

          // Date (opens the date picker)
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date'),
              subtitle: Text(dateText),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickDate,
            ),
          ),
          const SizedBox(height: 16),

          // Time slot (one is always selected)
          Text('Time slot', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final s in bookingSlots)
                ChoiceChip(
                  label: Text(s),
                  selected: _slot == s,
                  onSelected: (_) => setState(() {
                    _slot = s;
                    _error = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(slotTimes[_slot] ?? '', style: TextStyle(color: scheme.onSurfaceVariant)),

          // Error message from validation
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(_error!, style: TextStyle(color: scheme.error)),
            ),

          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _confirm,
            icon: const Icon(Icons.event_available),
            label: const Text('Confirm booking'),
          ),
        ],
      ),
    );
  }
}