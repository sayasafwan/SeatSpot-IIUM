// OWNER: Safwan — saves the zone list with shared_preferences so it survives a restart.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/booking.dart';
import '../models/study_zone.dart';

class ZoneStorage {
  static const _key = 'zones';
  static const _bookingsKey = 'bookings';

  // Returns null when nothing was saved yet (first launch) or the saved text is broken,
  // so the shell seeds the sample zones instead of crashing.
  Future<List<StudyZone>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return (jsonDecode(raw) as List)
          .map((j) => StudyZone.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> save(List<StudyZone> zones) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(zones.map((z) => z.toJson()).toList()),
    );
  }

  // Same objects -> text -> sticky note routine, for Syamil's bookings.
  Future<List<Booking>> loadBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_bookingsKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((j) => Booking.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveBookings(List<Booking> bookings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _bookingsKey,
      jsonEncode(bookings.map((b) => b.toJson()).toList()),
    );
  }
}
