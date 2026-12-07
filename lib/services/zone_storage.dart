// OWNER: Safwan — saves the zone list with shared_preferences so it survives a restart.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/study_zone.dart';

class ZoneStorage {
  static const _key = 'zones';

  // Returns null when nothing was saved yet (first launch), so the shell can seed dummy data.
  Future<List<StudyZone>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    return (jsonDecode(raw) as List)
        .map((j) => StudyZone.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<StudyZone> zones) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(zones.map((z) => z.toJson()).toList()));
  }
}
