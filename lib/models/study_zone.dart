// OWNER: Syamil

const zoneTypes = ['Silent', 'Discussion', 'Group room'];

class StudyZone {
  final String id;
  String zone;
  String type;
  int capacity;
  int inUse;
  String level;
  bool isFavourite;

  // Milestone 2: when THIS user checked in here (null = not checked in).
  // Hilman's timeout uses it to check the user out automatically.
  DateTime? checkedInAt;

  StudyZone({
    required this.id,
    required this.zone,
    required this.type,
    required this.capacity,
    required this.inUse,
    required this.level,
    this.isFavourite = false,
    this.checkedInAt,
  });

  // Computed, never stored (topic rule).
  int get freeSeats => capacity - inUse;

  // Is this user checked in here right now?
  bool get isCheckedIn => checkedInAt != null;

  // Users who leave without checking out are freed after this long.
  static const checkInTimeout = Duration(minutes: 60);

  DateTime? get autoCheckOutAt => checkedInAt?.add(checkInTimeout);

  // Frees the seat if the check-in is older than checkInTimeout.
  // Returns true only when it actually checked the user out (so callers save + notify once).
  bool expireCheckIn([DateTime? now]) {
    final due = autoCheckOutAt;
    if (due == null || (now ?? DateTime.now()).isBefore(due)) return false;
    if (inUse > 0) inUse -= 1;
    checkedInAt = null;
    return true;
  }

  // Used by the edit form and check in / check out.
  // clearCheckIn: true sets checkedInAt back to null
  // (needed because `checkedInAt ?? this.checkedInAt` can never give null).
  StudyZone copyWith({
    String? zone,
    String? type,
    int? capacity,
    int? inUse,
    String? level,
    bool? isFavourite,
    DateTime? checkedInAt,
    bool clearCheckIn = false,
  }) {
    return StudyZone(
      id: id, // id never changes
      zone: zone ?? this.zone,
      type: type ?? this.type,
      capacity: capacity ?? this.capacity,
      inUse: inUse ?? this.inUse,
      level: level ?? this.level,
      isFavourite: isFavourite ?? this.isFavourite,
      checkedInAt: clearCheckIn ? null : (checkedInAt ?? this.checkedInAt),
    );
  }

  // For shared_preferences (Safwan's storage service).
  // A DateTime cannot be saved directly, so it is saved as text.
  Map<String, dynamic> toJson() => {
        'id': id,
        'zone': zone,
        'type': type,
        'capacity': capacity,
        'inUse': inUse,
        'level': level,
        'isFavourite': isFavourite,
        'checkedInAt': checkedInAt?.toIso8601String(),
      };

  factory StudyZone.fromJson(Map<String, dynamic> j) => StudyZone(
        id: j['id'] as String,
        zone: j['zone'] as String? ?? '',
        type: j['type'] as String? ?? zoneTypes.first,
        capacity: (j['capacity'] as num?)?.toInt() ?? 1,
        inUse: (j['inUse'] as num?)?.toInt() ?? 0,
        level: j['level'] as String? ?? '',
        isFavourite: j['isFavourite'] as bool? ?? false,
        checkedInAt: DateTime.tryParse(j['checkedInAt'] as String? ?? ''),
      );
}
