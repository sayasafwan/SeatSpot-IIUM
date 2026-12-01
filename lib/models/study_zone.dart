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

  StudyZone({
    required this.id,
    required this.zone,
    required this.type,
    required this.capacity,
    required this.inUse,
    required this.level,
    this.isFavourite = false,
  });

  // Computed, never stored (topic rule).
  int get freeSeats => capacity - inUse;

  // Used by the edit form and check in / check out.
  StudyZone copyWith({
    String? zone,
    String? type,
    int? capacity,
    int? inUse,
    String? level,
    bool? isFavourite,
  }) {
    return StudyZone(
      id: id, // id never changes
      zone: zone ?? this.zone,
      type: type ?? this.type,
      capacity: capacity ?? this.capacity,
      inUse: inUse ?? this.inUse,
      level: level ?? this.level,
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }

  // For shared_preferences (Safwan's storage service).
  Map<String, dynamic> toJson() => {
        'id': id,
        'zone': zone,
        'type': type,
        'capacity': capacity,
        'inUse': inUse,
        'level': level,
        'isFavourite': isFavourite,
      };

  factory StudyZone.fromJson(Map<String, dynamic> j) => StudyZone(
        id: j['id'] as String,
        zone: j['zone'] as String? ?? '',
        type: j['type'] as String? ?? zoneTypes.first,
        capacity: (j['capacity'] as num?)?.toInt() ?? 1,
        inUse: (j['inUse'] as num?)?.toInt() ?? 0,
        level: j['level'] as String? ?? '',
        isFavourite: j['isFavourite'] as bool? ?? false,
      );
}