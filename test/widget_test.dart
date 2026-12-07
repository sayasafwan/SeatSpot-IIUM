import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatspot_iium/models/study_zone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:seatspot_iium/screens/zone_detail_screen.dart';
import 'package:seatspot_iium/shell_screen.dart';

void main() {
  // Pumps ShellScreen without AppTheme so google_fonts does not hit the network in tests.
  testWidgets('shell shows dummy zones, opens detail, switches to About', (tester) async {
    SharedPreferences.setMockInitialValues({}); // first launch: nothing saved yet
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
        id: 'z1', zone: 'Saved Zone', type: 'Silent', capacity: 10, inUse: 4, level: 'L2');
    SharedPreferences.setMockInitialValues({
      'zones': jsonEncode([saved.toJson()]),
    });
    await tester.pumpWidget(const MaterialApp(home: ShellScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Saved Zone'), findsOneWidget);
    expect(find.text('Library Pod 3'), findsNothing);
  });
}
