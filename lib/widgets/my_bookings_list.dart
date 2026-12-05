// OWNER: Syamil — the user's upcoming bookings, with a cancel button.
// Put it wherever the group agrees (e.g. on the Saved tab).
import 'package:flutter/material.dart';

import '../models/booking.dart';

class MyBookingsList extends StatelessWidget {
  final List<Booking> bookings;
  final ValueChanged<Booking> onCancel;

  const MyBookingsList({super.key, required this.bookings, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    // Only upcoming ones, soonest first.
    final upcoming = bookings.where((b) => !b.isPast).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    if (upcoming.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('No upcoming bookings'),
      );
    }

    return Column(
      children: [
        for (final b in upcoming)
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_seat),
              title: Text(b.zoneName),
              subtitle: Text('${b.dateLabel} · ${b.slot} (${slotTimes[b.slot]})'),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Cancel booking',
                onPressed: () => onCancel(b),
              ),
            ),
          ),
      ],
    );
  }
}