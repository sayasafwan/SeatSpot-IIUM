import '../models/study_zone.dart';

// Milestone 1 dummy data, from the Topic 16 sheet.
List<StudyZone> dummyZones() => [
      StudyZone(id: 'z1', zone: 'Library Pod 3', type: 'Silent', capacity: 60, inUse: 41, level: 'Level 2'),
      StudyZone(id: 'z2', zone: 'Library Pod 1', type: 'Discussion', capacity: 30, inUse: 30, level: 'Level 1'),
      StudyZone(id: 'z3', zone: 'KICT LR 4', type: 'Group room', capacity: 24, inUse: 8, level: 'Level 3'),
      StudyZone(id: 'z4', zone: 'KICT Reading Area', type: 'Silent', capacity: 45, inUse: 12, level: 'Ground'),
      StudyZone(id: 'z5', zone: 'Library Postgrad Pod', type: 'Silent', capacity: 20, inUse: 2, level: 'Level 3'),
    ];
