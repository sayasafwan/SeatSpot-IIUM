import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Seat status colours, shared by FreeSeatsChip and the E8 badge.
/// Used as solid fills under white text: each gives >= 4.5:1 contrast (WCAG AA)
/// in both light and dark mode.
class SeatColors {
  static const plenty = Color(0xFF15803D); // >= 30% free
  static const low = Color(0xFFB45309); // under 30% free
  static const full = Color(0xFFDC2626); // 0 free

  static Color forSeats(int free, int capacity) {
    if (free <= 0) return full;
    if (free * 10 < capacity * 3) return low;
    return plenty;
  }

  static String labelForSeats(int free, int capacity) {
    if (free <= 0) return 'Full';
    if (free * 10 < capacity * 3) return 'Few left';
    return 'Plenty';
  }
}

class AppTheme {
  static const seed = Color(0xFF0F766E); // deep IIUM-style teal

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    final base = ThemeData(colorScheme: scheme);
    final rounded12 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));

    return base.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme),
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFF6F8F8)
          : scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      chipTheme: const ChipThemeData(shape: StadiumBorder()),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(0, 48), shape: rounded12),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), shape: rounded12),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        indicatorColor: scheme.primaryContainer,
      ),
    );
  }
}
