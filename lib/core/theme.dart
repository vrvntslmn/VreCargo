import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);
  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    const navy = Color(0xff20316b);
    const pink = Color(0xfff34480);
    final colors = ColorScheme.fromSeed(seedColor: navy, brightness: brightness)
        .copyWith(
          primary: dark ? pink : navy,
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
