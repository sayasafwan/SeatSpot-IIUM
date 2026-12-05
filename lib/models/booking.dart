// OWNER: Syamil — a seat booking for an upcoming day (lecturer's request).

// The time slots a user can book, and the hour each one ends (24h clock).
const bookingSlots = ['Morning', 'Afternoon', 'Evening'];
const slotTimes = {
  'Morning': '8 am to 12 pm',
  'Afternoon': '12 pm to 5 pm',
  'Evening': '5 pm to 10 pm',
};
const slotEndHour = {'Morning': 12, 'Afternoon': 17, 'Evening': 22};

// Turns a date into short text like "Mon, 8 Dec".
String formatDay(DateTime d) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${days[d.weekday - 1]}, ${d.day} ${months[d.month - 1]}';
}

class Booking {
  final String id;
  final String zoneId;
  final String zoneName; // kept so the booking still reads well if the zone is renamed or deleted
  final DateTime date; // the day only, time is 00:00
  final String slot; // one of bookingSlots

  const Booking({
    required this.id,
    required this.zoneId,
    required this.zoneName,
    required this.date,
    required this.slot,
  });

  // Same zone, same day, same slot = the same booking.
  bool clashesWith(Booking other) =>
      zoneId == other.zoneId &&
      slot == other.slot &&
      date.year == other.date.year &&
      date.month == other.date.month &&
      date.day == other.date.day;

  // Is the slot already over? (so old bookings can be hidden)
  bool get isPast {
    final end = DateTime(date.year, date.month, date.day, slotEndHour[slot] ?? 24);
    return DateTime.now().isAfter(end);
  }

  // e.g. "Mon, 8 Dec"
  String get dateLabel => formatDay(date);

  Map<String, dynamic> toJson() => {
        'id': id,
        'zoneId': zoneId,
        'zoneName': zoneName,
        'date': date.toIso8601String(),
        'slot': slot,
      };

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'] as String,
        zoneId: j['zoneId'] as String,
        zoneName: j['zoneName'] as String? ?? '',
        date: DateTime.parse(j['date'] as String),
        slot: j['slot'] as String? ?? bookingSlots.first,
      );
}