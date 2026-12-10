// OWNER: Safwan — bottom nav shell. Holds the zone list in state for all tabs.
import 'dart:async';

import 'package:flutter/material.dart';

import 'data/dummy_zones.dart';
import 'models/booking.dart';
import 'models/study_zone.dart';
import 'screens/about_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/zone_list_screen.dart';
import 'services/zone_storage.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _tab = 0;
  final _storage = ZoneStorage();
  final List<StudyZone> _zones = [];
  final List<Booking> _bookings = [];
  bool _loading =
      true; // true until saved data is read, so the list never flashes empty

  Timer? _ticker;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    _loadZones();
    // Check-in timeout must run from every tab, not only when a detail screen is open:
    // on launch (in _loadZones), when the app comes back to the front, and every minute.
    _lifecycle = AppLifecycleListener(onResume: _expireCheckIns);
    _ticker = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _expireCheckIns(),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  // Load saved zones and bookings once; on first launch seed the dummy zones and save them.
  Future<void> _loadZones() async {
    final saved = await _storage.load();
    final bookings = await _storage.loadBookings();
    if (!mounted) return;
    setState(() {
      _zones.addAll(saved ?? dummyZones());
      _bookings.addAll(bookings);
      _loading = false;
    });
    if (saved == null) await _storage.save(_zones);
    _expireCheckIns();
  }

  void _addBooking(Booking booking) {
    setState(() => _bookings.add(booking));
    _storage.saveBookings(_bookings);
  }

  // Cancel now, offer Undo (same pattern as swipe-to-delete on zones).
  void _cancelBooking(Booking booking) {
    final index = _bookings.indexWhere((b) => b.id == booking.id);
    if (index < 0) return;
    setState(() => _bookings.removeAt(index));
    _storage.saveBookings(_bookings);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Cancelled ${booking.zoneName} on ${booking.dateLabel}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!mounted) return;
              setState(() => _bookings.insert(index.clamp(0, _bookings.length), booking));
              _storage.saveBookings(_bookings);
            },
          ),
        ),
      );
  }

  // Auto check out of every zone whose check-in is older than StudyZone.checkInTimeout.
  void _expireCheckIns() {
    if (!mounted) return;
    final expired = _zones.where((z) => z.expireCheckIn()).toList();
    if (expired.isEmpty) return;
    _saveZones();
    final names = expired.map((z) => z.zone).join(', ');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Checked out of $names automatically after '
            '${StudyZone.checkInTimeout.inMinutes} minutes.',
          ),
        ),
      );
  }

  // Called after every add, edit, delete, check in/out and favourite.
  // setState also redraws the Saved tab.
  Future<void> _saveZones() async {
    setState(() {});
    await _storage.save(_zones);
  }

  void _deleteZone(StudyZone zone) {
    _zones.removeWhere((z) => z.id == zone.id);
    _saveZones();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _tab,
              children: [
                ZoneListScreen(
                  zones: _zones,
                  onChanged: _saveZones,
                  bookings: _bookings,
                  onBook: _addBooking,
                ),
                SavedScreen(
                  zones: _zones,
                  onUpdate: (_) => _saveZones(),
                  onDelete: _deleteZone,
                  bookings: _bookings,
                  onBook: _addBooking,
                  onCancelBooking: _cancelBooking,
                ),
                const AboutScreen(),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.event_seat_outlined),
            selectedIcon: Icon(Icons.event_seat),
            label: 'Zones',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info),
            label: 'About',
          ),
        ],
      ),
    );
  }
}
