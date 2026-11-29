import 'package:flutter/material.dart';

import 'shell_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const SeatSpotApp());

class SeatSpotApp extends StatelessWidget {
  const SeatSpotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SeatSpot IIUM',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const ShellScreen(),
    );
  }
}
