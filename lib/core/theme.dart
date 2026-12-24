import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);
  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    const navy = Color(0xff20316b);
    const purple = Color(0xff7038bf);
    const pink = Color(0xfff34480);
    final colors =
        ColorScheme.fromSeed(
          seedColor: dark ? navy : purple,
          brightness: brightness,
        ).copyWith(
          primary: dark ? pink : purple,
          primaryContainer: dark ? null : const Color(0xffecdeff),
          onPrimary: dark ? Colors.black : Colors.white,
          secondary: dark ? pink : const Color(0xffc4417c),
          surface: dark ? const Color(0xff121212) : Colors.white,
        );
    return ThemeData(
      colorScheme: colors,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}
