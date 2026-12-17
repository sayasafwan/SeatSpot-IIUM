import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'shell_screen.dart';
import 'theme/app_theme.dart';

void main() {
  // Fonts are bundled in google_fonts/, so never download them (works offline, no internet needed).
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const SeatSpotApp());
}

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
