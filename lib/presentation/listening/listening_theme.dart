import 'package:flutter/material.dart';

/// Builds the Cadensprig Material theme with separate light and dark palettes.
ThemeData listeningTheme({Brightness brightness = Brightness.light}) {
  final dark = brightness == Brightness.dark;
  final paper = dark ? const Color(0xFF132624) : const Color(0xFFF6F3EB);
  final ink = dark ? const Color(0xFFE3EEE8) : const Color(0xFF152C2A);
  final teal = dark ? const Color(0xFF85D8C3) : const Color(0xFF126458);
  final scheme = ColorScheme.fromSeed(seedColor: teal, brightness: brightness)
      .copyWith(
        primary: teal,
        onPrimary: dark ? paper : Colors.white,
        primaryContainer: dark
            ? const Color(0xFF27594F)
            : const Color(0xFFD8EDE6),
        onPrimaryContainer: ink,
        surface: paper,
        onSurface: ink,
        onSurfaceVariant: dark
            ? const Color(0xFFABC5BD)
            : const Color(0xFF485C58),
        surfaceContainer: dark
            ? const Color(0xFF203630)
            : const Color(0xFFEFEBE0),
        outlineVariant: dark
            ? const Color(0xFF46635B)
            : const Color(0xFFD7D9CC),
      );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: paper,
    fontFamily: 'Urbanist',
    useMaterial3: true,
    appBarTheme: AppBarTheme(
      backgroundColor: paper,
      foregroundColor: ink,
      centerTitle: false,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: paper,
    ),
    navigationRailTheme: NavigationRailThemeData(backgroundColor: paper),
  );
}
