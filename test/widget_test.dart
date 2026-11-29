import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seatspot_iium/screens/zone_detail_screen.dart';
import 'package:seatspot_iium/shell_screen.dart';

void main() {
  // Pumps ShellScreen without AppTheme so google_fonts does not hit the network in tests.
  testWidgets('shell shows dummy zones, opens detail, switches to About', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ShellScreen()));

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
}
