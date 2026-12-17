// OWNER: Syamil — Book seats for an upcoming day (lecturer's request), for one person or a group.
// Pops a Booking when confirmed, or null if the user goes back.
import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/study_zone.dart';
import '../widgets/people_stepper.dart';

class BookingScreen extends StatefulWidget {
  final StudyZone zone;
  final List<Booking> existing; // the user's current bookings, to stop doubles

  const BookingScreen({super.key, required this.zone, this.existing = const []});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const _daysAhead = 7; // can book today up to 7 days ahead
  static const _slotIcons = {
    'Morning': Icons.wb_twilight,
    'Afternoon': Icons.light_mode_outlined,
    'Evening': Icons.nights_stay_outlined,
  };

  final _today = _dayAt(0);

  // Days that still have a slot left (today drops out after the evening slot ends).
  late final List<DateTime> _days = [
    for (var i = 0; i <= _daysAhead; i++)
      if (bookingSlots.any((s) => !slotEnded(_dayAt(i), s))) _dayAt(i),
  ];
  late DateTime _date = _days.first;
  late String _slot = _firstOpenSlot(_date);
  int _people = 1;

  static DateTime _dayAt(int offset) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset); // DateTime rolls over month ends
  }

  String _firstOpenSlot(DateTime day) =>
      bookingSlots.firstWhere((s) => !slotEnded(day, s), orElse: () => bookingSlots.last);

  void _pickDay(DateTime day) => setState(() {
        _date = day;
        if (slotEnded(day, _slot)) _slot = _firstOpenSlot(day);
      });

  Booking get _draft => Booking(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        zoneId: widget.zone.id,
        zoneName: widget.zone.zone,
        date: _date,
        slot: _slot,
        seats: _people,
      );

  // Why this booking can't be made, or null if it can.
  String? _problemWith(Booking b) {
    if (b.isPast) return 'That slot has already ended. Pick a later one.';
    if (widget.existing.any(b.clashesWith)) {
      return 'You already booked this zone for that slot.';
    }
    return null;
  }

  void _confirm() {
    final booking = _draft;
    // Re-checked here: the slot can end while the screen is open.
    if (_problemWith(booking) != null) {
      setState(() {});
      return;
    }
    Navigator.pop(context, booking);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final zone = widget.zone;
    final problem = _problemWith(_draft);
    final dayText = _date == _today ? 'Today' : formatDay(_date);

    return Scaffold(
      appBar: AppBar(title: const Text('Book a seat')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            zone.zone,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            '${zone.type} · ${zone.level} · ${seatCount(zone.capacity)}',
            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),

          const _SectionTitle('Day'),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none, // tiles run to the screen edge while scrolling
            child: Row(
              children: [
                for (final day in _days)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _DayTile(
                      day: day,
                      isToday: day == _today,
                      selected: day == _date,
                      onTap: () => _pickDay(day),
                    ),
                  ),
              ],
            ),
          ),

          const _SectionTitle('Time'),
          for (final s in bookingSlots)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _SlotTile(
                slot: s,
                icon: _slotIcons[s] ?? Icons.schedule,
                selected: s == _slot,
                ended: slotEnded(_date, s),
                onTap: () => setState(() => _slot = s),
              ),
            ),

          const _SectionTitle('People'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: PeopleStepper(
                label: 'Seats needed',
                hint: 'Coming as a group? Book up to ${zone.capacity} together.',
                value: _people,
                max: zone.capacity,
                onChanged: (v) => setState(() => _people = v),
              ),
            ),
          ),

          if (problem != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline, size: 20, color: scheme.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      problem,
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),

      // Summary + confirm stay in reach of the thumb while the form scrolls.
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          border: Border(
            top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '$dayText · $_slot, ${slotTimes[_slot]}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: problem == null ? _confirm : null,
                  icon: const Icon(Icons.event_available),
                  label: Text('Book ${seatCount(_people)}'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

// One day in the horizontal strip: "Mon / 14 / Dec".
class _DayTile extends StatelessWidget {
  final DateTime day;
  final bool isToday;
  final bool selected;
  final VoidCallback onTap;

  const _DayTile({
    required this.day,
    required this.isToday,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurface;
    final sub = selected ? scheme.onPrimary : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: isToday ? 'Today, ${formatDay(day)}' : formatDay(day),
      excludeSemantics: true,
      child: Material(
        color: selected ? scheme.primary : scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isToday ? 'Today' : weekdayNames[day.weekday - 1],
                    style: text.labelMedium?.copyWith(color: sub, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${day.day}',
                    style: text.titleLarge?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(monthNames[day.month - 1], style: text.labelSmall?.copyWith(color: sub)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// One time slot row: icon, name, hours, and a check when picked. Ended slots are greyed out.
class _SlotTile extends StatelessWidget {
  final String slot;
  final IconData icon;
  final bool selected;
  final bool ended;
  final VoidCallback onTap;

  const _SlotTile({
    required this.slot,
    required this.icon,
    required this.selected,
    required this.ended,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final fg = scheme.onSurface;
    final sub = scheme.onSurfaceVariant;
    final card = scheme.surfaceContainerLowest;

    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: !ended,
      label: '$slot, ${slotTimes[slot]}${ended ? ', ended' : ''}',
      excludeSemantics: true,
      child: Opacity(
        opacity: ended ? 0.45 : 1,
        child: Material(
          // Soft tint, so the solid teal day tile stays the loudest pick on screen.
          color: selected
              ? Color.alphaBlend(scheme.primary.withValues(alpha: 0.08), card)
              : card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.5),
              width: selected ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: ended ? null : onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Icon(icon, color: selected ? scheme.primary : sub),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(slot, style: text.titleSmall?.copyWith(color: fg, fontWeight: FontWeight.w700)),
                        Text(
                          ended ? 'Ended' : slotTimes[slot] ?? '',
                          style: text.bodySmall?.copyWith(color: sub),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    selected ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: selected ? scheme.primary : scheme.outline,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
