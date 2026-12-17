import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatspot_iium/models/booking.dart';
import 'package:seatspot_iium/models/study_zone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:seatspot_iium/screens/booking_screen.dart';
import 'package:seatspot_iium/screens/zone_detail_screen.dart';
import 'package:seatspot_iium/shell_screen.dart';

void main() {
  // Pumps ShellScreen without AppTheme so google_fonts does not hit the network in tests.
  testWidgets('shell shows dummy zones, opens detail, switches to About', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(
      {},
    ); // first launch: nothing saved yet
    await tester.pumpWidget(const MaterialApp(home: ShellScreen()));
    await tester.pumpAndSettle(); // wait for the async load

    expect(find.text('Library Pod 3'), findsOneWidget);
    expect(find.text('19 free'), findsOneWidget); // 60 - 41, computed

    await tester.tap(find.text('Library Pod 3'));
    await tester.pumpAndSettle();
    expect(find.byType(ZoneDetailScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
    expect(find.text('The team'), findsOneWidget);
  });

  testWidgets('shell loads saved zones instead of dummy data', (tester) async {
    final saved = StudyZone(
      id: 'z1',
      zone: 'Saved Zone',
      type: 'Silent',
      capacity: 10,
      inUse: 4,
      level: 'L2',
    );
    SharedPreferences.setMockInitialValues({
      'zones': jsonEncode([saved.toJson()]),
    });
    await tester.pumpWidget(const MaterialApp(home: ShellScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Saved Zone'), findsOneWidget);
    expect(find.text('Library Pod 3'), findsNothing);
  });

  test('check-in expires at exactly 60 minutes, frees one seat once', () {
    final start = DateTime(2026, 12, 8, 10);
    final z = StudyZone(
      id: 'z',
      zone: 'Z',
      type: 'Silent',
      capacity: 10,
      inUse: 4,
      level: 'L1',
      checkedInAt: start,
    );

    expect(z.expireCheckIn(start.add(const Duration(minutes: 59))), isFalse);
    expect(z.inUse, 4);
    expect(z.expireCheckIn(start.add(const Duration(minutes: 60))), isTrue);
    expect(z.inUse, 3);
    expect(z.isCheckedIn, isFalse);
    expect(
      z.expireCheckIn(start.add(const Duration(hours: 5))),
      isFalse,
    ); // no double free
    expect(z.inUse, 3);
  });

  test('group check-in takes N seats, partial check-out keeps the rest', () {
    final start = DateTime(2026, 12, 8, 10);
    final z = StudyZone(
      id: 'z',
      zone: 'Z',
      type: 'Silent',
      capacity: 10,
      inUse: 4,
      level: 'L1',
    );

    expect(z.checkIn(7, start), isFalse); // only 6 free
    expect(z.inUse, 4);

    expect(z.checkIn(3, start), isTrue);
    expect(z.inUse, 7);
    expect(z.checkedInSeats, 3);
    expect(z.checkIn(1, start), isFalse); // already checked in

    z.checkOut(1);
    expect(z.inUse, 6);
    expect(z.checkedInSeats, 2);
    expect(z.checkedInAt, start); // the timer is not restarted

    z.checkOut(2);
    expect(z.inUse, 4);
    expect(z.isCheckedIn, isFalse);
    expect(z.checkedInSeats, 0);
  });

  test('auto check-out frees the whole group', () {
    final start = DateTime(2026, 12, 8, 10);
    final z = StudyZone(
      id: 'z',
      zone: 'Z',
      type: 'Silent',
      capacity: 10,
      inUse: 7,
      level: 'L1',
      checkedInAt: start,
      checkedInSeats: 3,
    );

    expect(z.expireCheckIn(start.add(StudyZone.checkInTimeout)), isTrue);
    expect(z.inUse, 4);
    expect(z.checkedInSeats, 0);
  });

  test('data saved before group sizes existed reads as 1 person', () {
    final zone = StudyZone.fromJson({
      'id': 'z',
      'capacity': 10,
      'inUse': 3,
      'checkedInAt': DateTime(2026, 12, 8, 10).toIso8601String(),
    });
    expect(zone.checkedInSeats, 1);

    final old = Booking.fromJson({
      'id': 'b',
      'zoneId': 'z',
      'date': DateTime(2026, 12, 8).toIso8601String(),
    });
    expect(old.seats, 1);

    final group = Booking(
      id: 'b2',
      zoneId: 'z',
      zoneName: 'Z',
      date: DateTime(2026, 12, 8),
      slot: 'Morning',
      seats: 4,
    );
    expect(Booking.fromJson(group.toJson()).seats, 4);
  });

  testWidgets('a group checks in together and one person leaves early', (
    tester,
  ) async {
    final zone = StudyZone(
      id: 'z',
      zone: 'Z',
      type: 'Silent',
      capacity: 10,
      inUse: 4,
      level: 'L1',
    );
    await tester.pumpWidget(MaterialApp(home: ZoneDetailScreen(zone: zone)));

    await tester.tap(find.byTooltip('More people'));
    await tester.pump();
    await tester.tap(find.byTooltip('More people'));
    await tester.pump();
    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();
    expect(zone.inUse, 7);
    expect(find.textContaining('3 people'), findsOneWidget);

    await tester.tap(find.text('Check out'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Fewer people').last);
    await tester.pump();
    await tester.tap(find.byTooltip('Fewer people').last);
    await tester.pump();
    await tester.tap(find.text('Check out 1'));
    await tester.pumpAndSettle();
    expect(zone.inUse, 6);
    expect(zone.checkedInSeats, 2);
  });

  testWidgets('booking for a group saves the number of seats', (tester) async {
    final zone = StudyZone(
      id: 'z',
      zone: 'Z',
      type: 'Group room',
      capacity: 10,
      inUse: 0,
      level: 'L1',
    );
    Booking? booked;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => booked = await Navigator.push<Booking>(
              context,
              MaterialPageRoute(builder: (_) => BookingScreen(zone: zone)),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byTooltip('More people'),
      200,
      scrollable: find.byType(Scrollable).first, // the page, not the day strip
    );
    await tester.tap(find.byTooltip('More people'));
    await tester.pump();
    await tester.tap(find.byTooltip('More people'));
    await tester.pump();
    await tester.tap(find.text('Book 3 seats'));
    await tester.pumpAndSettle();
    expect(booked?.seats, 3);
  });

  testWidgets('shell auto checks out a forgotten check-in on launch', (
    tester,
  ) async {
    final forgot = StudyZone(
      id: 'z1',
      zone: 'Forgot Zone',
      type: 'Silent',
      capacity: 10,
      inUse: 4,
      level: 'L2',
      checkedInAt: DateTime.now().subtract(const Duration(minutes: 61)),
    );
    SharedPreferences.setMockInitialValues({
      'zones': jsonEncode([forgot.toJson()]),
    });
    await tester.pumpWidget(const MaterialApp(home: ShellScreen()));
    await tester.pumpAndSettle();

    expect(
      find.text('7 free'),
      findsOneWidget,
    ); // was 6 free before the timeout
    expect(
      find.textContaining('automatically after 60 minutes'),
      findsOneWidget,
    );
  });

  testWidgets('swipe deletes a zone and Undo restores it', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: ShellScreen()));
    await tester.pumpAndSettle();

    await tester.drag(find.text('Library Pod 3'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Library Pod 3'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Library Pod 3'), findsOneWidget);
  });

  testWidgets('saved bookings show on the Saved tab and cancel is saved', (
    tester,
  ) async {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final booking = Booking(
      id: 'b1',
      zoneId: 'z1',
      zoneName: 'Library Pod 3',
      date: DateTime(tomorrow.year, tomorrow.month, tomorrow.day),
      slot: 'Morning',
      seats: 3,
    );
    SharedPreferences.setMockInitialValues({
      'bookings': jsonEncode([booking.toJson()]),
    });
    await tester.pumpWidget(const MaterialApp(home: ShellScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Morning (8 am to 12 pm)'), findsOneWidget);
    expect(find.text('3 seats'), findsOneWidget);

    await tester.tap(find.byTooltip('Cancel booking'));
    await tester.pumpAndSettle();
    expect(find.text('No upcoming bookings'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(jsonDecode(prefs.getString('bookings')!), isEmpty);
  });

  testWidgets(
    'corrupt saved data falls back to sample zones instead of crashing',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'zones': 'not json',
        'bookings': '{',
      });
      await tester.pumpWidget(const MaterialApp(home: ShellScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Library Pod 3'), findsOneWidget);
    },
  );

  testWidgets('no overflow on a phone-sized screen at 2x text size', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(
      412 * 3,
      915 * 3,
    ); // typical Android phone
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const MaterialApp(home: ShellScreen()));
    await tester.pumpAndSettle();
    expect(
      tester.takeException(),
      isNull,
    ); // a RenderFlex overflow would be thrown here

    for (final tab in ['Saved', 'About', 'Zones']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$tab tab');
    }

    await tester.tap(find.text('Library Pod 3'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'detail screen');

    await tester.scrollUntilVisible(
      find.text('Book a seat'),
      200,
      scrollable: find.descendant(
        of: find.byType(ZoneDetailScreen),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(find.text('Book a seat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book a seat'));
    await tester.pumpAndSettle();
    expect(find.byType(BookingScreen), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'booking screen');
  });
}
