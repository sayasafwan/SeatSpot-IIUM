// OWNER: Syamil — a seat booking for an upcoming day (lecturer's request).

// The time slots a user can book, and the hour each one ends (24h clock).
const bookingSlots = ['Morning', 'Afternoon', 'Evening'];
const slotTimes = {
  'Morning': '8 am to 12 pm',
  'Afternoon': '12 pm to 5 pm',
  'Evening': '5 pm to 10 pm',
};
const slotEndHour = {'Morning': 12, 'Afternoon': 17, 'Evening': 22};

const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

// Turns a date into short text like "Mon, 8 Dec".
String formatDay(DateTime d) =>
    '${weekdayNames[d.weekday - 1]}, ${d.day} ${monthNames[d.month - 1]}';

// "1 seat" / "3 seats"
String seatCount(int n) => n == 1 ? '1 seat' : '$n seats';

// Has this slot already finished on that day?
bool slotEnded(DateTime day, String slot, [DateTime? now]) => (now ?? DateTime.now())
    .isAfter(DateTime(day.year, day.month, day.day, slotEndHour[slot] ?? 24));

class Booking {
  final String id;
  final String zoneId;
  final String zoneName; // kept so the booking still reads well if the zone is renamed or deleted
  final DateTime date; // the day only, time is 00:00
  final String slot; // one of bookingSlots
  final int seats; // group size, 1 = just me

  const Booking({
    required this.id,
    required this.zoneId,
    required this.zoneName,
    required this.date,
    required this.slot,
    this.seats = 1,
  });

  // Same zone, same day, same slot = the same booking.
  bool clashesWith(Booking other) =>
      zoneId == other.zoneId &&
      slot == other.slot &&
      date.year == other.date.year &&
      date.month == other.date.month &&
      date.day == other.date.day;

  // Is the slot already over? (so old bookings can be hidden)
  bool get isPast => slotEnded(date, slot);

  // e.g. "Mon, 8 Dec"
  String get dateLabel => formatDay(date);

  Map<String, dynamic> toJson() => {
        'id': id,
        'zoneId': zoneId,
        'zoneName': zoneName,
        'date': date.toIso8601String(),
        'slot': slot,
        'seats': seats,
      };

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'] as String,
        zoneId: j['zoneId'] as String,
        zoneName: j['zoneName'] as String? ?? '',
        date: DateTime.parse(j['date'] as String),
        slot: j['slot'] as String? ?? bookingSlots.first,
        seats: (j['seats'] as num?)?.toInt() ?? 1, // saved before group booking = 1 person
      );
}