// OWNER: Syamil — base version by Safwan for Milestone 1.
// Syamil: extend as needed (copyWith, validation helpers). toJson/fromJson come with storage in M2.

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
}
